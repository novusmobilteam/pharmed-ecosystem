// [SWREQ-CLI-EXCESS-002] [IEC 62304 §5.5]
// Mobil kabin fazla stok tutarsızlıklarının client'ta çözümü (#470).
//
// Akış:
//   1. Seçim: kabine ait fazla stok kayıtları listelenir, kullanıcı seçer.
//   2. Seçilenler çekmeceye göre gruplanır; çekmeceler SIRAYLA açılır.
//   3. Her çekmece için (dolum/alım ile aynı, #420): açılış öncesi kapalı
//      tarama → çekmece açık (RFID kapalı) → kapanış sonrası tarama.
//   4. Etiketi kabinden çıkan kayıtlar `mobileExcessStock/unload` ile kapatılır
//      (çekmece bazında; yarıda kalırsa yapılanlar kaybolmaz).
//   5. Hâlâ okunan kayıt varsa kullanıcı çekmeceyi açıp tekrar dener ya da
//      o kayıtları bırakıp sıradaki çekmeceye geçer.
//   6. Kullanıcı işlemi her an sonlandırabilir ([requestEnd]). Çekmece açıksa
//      kapanınca o çekmece yine doğrulanıp kaydedilir, sonra akış biter;
//      kalan çekmeceler açılmaz.
//
// ADR 0001: ChangeNotifier + ApiRequestMixin. Çekmece/RFID orkestratörü
// provider'da kurulup verilir; notifier Ref tutmaz.
//
// Sınıf: Class B

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../core/hardware/hardware.dart';
import '../../../core/mixins/api_request_mixin.dart';
import '../../../core/providers/providers.dart';
import '../domain/excess_stock_plan.dart';

final excessStockResolveNotifierProvider = ChangeNotifierProvider.autoDispose<ExcessStockResolveNotifier>((ref) {
  return ExcessStockResolveNotifier(
    getExcessStocks: ref.read(getMobileExcessStocksUseCaseProvider),
    unloadExcessStocks: ref.read(unloadMobileExcessStocksUseCaseProvider),
    drawer: MobileDrawerOrchestrator(ref: ref),
    closeMockDrawer: () => closeMockMobileDrawer(ref),
    mockRfid: ref.read(mockRfidControllerProvider),
  );
});

/// Çözüm akışının aşaması.
enum ExcessResolvePhase {
  /// Kayıtlar listeleniyor, kullanıcı seçiyor.
  selecting,

  /// Açılış öncesi kabin taraması (çekmece kapalı).
  scanningBefore,

  /// Çekmece açılıyor / açık: kullanıcı ilacı çıkarıp çekmeceyi kapatacak.
  drawerOpen,

  /// Kapanış sonrası kabin taraması.
  verifying,

  /// Çıkan kayıtlar servise gönderiliyor.
  saving,

  /// Bazı etiketler hâlâ kabinde: tekrar aç ya da bırak.
  stillPresent,

  /// RFID taraması ya da kayıt başarısız: tekrar dene.
  error,

  /// Çekmece donanım hatası: akış sonlanır.
  fatal,

  /// Tüm çekmeceler bitti.
  done,
}

class ExcessStockResolveNotifier extends ChangeNotifier with ApiRequestMixin {
  ExcessStockResolveNotifier({
    required GetMobileExcessStocksUseCase getExcessStocks,
    required UnloadMobileExcessStocksUseCase unloadExcessStocks,
    required MobileDrawerOrchestrator drawer,
    VoidCallback? closeMockDrawer,
    MockRfidController? mockRfid,
  }) : _getExcessStocks = getExcessStocks,
       _unloadExcessStocks = unloadExcessStocks,
       _drawer = drawer,
       _closeMockDrawer = closeMockDrawer,
       _mockRfid = mockRfid {
    _drawer.init(onStageChange: _onDrawerStage, flowName: 'mobileExcessStock');
  }

  final GetMobileExcessStocksUseCase _getExcessStocks;
  final UnloadMobileExcessStocksUseCase _unloadExcessStocks;
  final MobileDrawerOrchestrator _drawer;
  final VoidCallback? _closeMockDrawer;

  /// Sahte okuyucu (yalnızca test sürümü; gerçekte `null`).
  final MockRfidController? _mockRfid;

  /// Sahte donanımda çekmecenin kapanmasını taklit eder (yalnızca test sürümü).
  void closeMockDrawer() => _closeMockDrawer?.call();

  static const _swreq = 'SWREQ-CLI-EXCESS-002';
  final OperationKey fetchOp = const OperationKey.fetch();
  final OperationKey unloadOp = const OperationKey.submit();

  bool _disposed = false;

  CabinVisualizerData? _cabin;

  List<MobileExcessStock> _items = const [];
  List<MobileExcessStock> get items => _items;

  final Set<int> _selectedIds = {};
  Set<int> get selectedIds => Set.unmodifiable(_selectedIds);

  ExcessResolvePhase _phase = ExcessResolvePhase.selecting;
  ExcessResolvePhase get phase => _phase;

  /// İşlem sürüyor mu (dialog kapatılamaz).
  bool get isRunning => switch (_phase) {
    ExcessResolvePhase.selecting || ExcessResolvePhase.done || ExcessResolvePhase.fatal => false,
    _ => true,
  };

  List<ExcessDrawerJob> _jobs = const [];
  List<ExcessDrawerJob> get jobs => _jobs;

  int _jobIndex = 0;
  int get jobIndex => _jobIndex;
  ExcessDrawerJob? get currentJob => _jobIndex < _jobs.length ? _jobs[_jobIndex] : null;

  /// Çekmecesi bulunamadığı için açılamayan seçili kayıtlar.
  List<MobileExcessStock> _unlocated = const [];
  List<MobileExcessStock> get unlocated => _unlocated;

  /// Mevcut çekmecede henüz kapatılmamış kayıtlar.
  List<MobileExcessStock> _pending = const [];
  List<MobileExcessStock> get pending => _pending;

  /// Bu oturumda kapatılan kayıt kimlikleri.
  final Set<int> _resolvedIds = {};
  Set<int> get resolvedIds => Set.unmodifiable(_resolvedIds);

  /// Bırakılan (hâlâ kabinde olan) kayıt kimlikleri.
  final Set<int> _skippedIds = {};
  Set<int> get skippedIds => Set.unmodifiable(_skippedIds);

  /// Kullanıcıya gösterilecek hata (RFID / kayıt / donanım).
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Hata sonrası "Tekrar Dene" neyi yeniden yapacak.
  ExcessResolvePhase? _retryPhase;

  /// Kullanıcı işlemi sonlandırmak istedi: sürmekte olan adım (tarama /
  /// açık çekmece / kayıt) bitince akış sonlanır, sıradaki çekmece açılmaz.
  bool _endRequested = false;
  bool get endRequested => _endRequested;

  Map<String, int> _before = const {};

  // ── Seçim ──────────────────────────────────────────────────────────────

  /// Dialog açılınca çağrılır. [cabin]: mobil kabinin görsel verisi
  /// (çekmece → port çözümü için).
  Future<void> load(CabinVisualizerData? cabin) async {
    _cabin = cabin;
    await execute(
      fetchOp,
      operation: _getExcessStocks.call,
      onData: (items) {
        _items = items;
        _selectedIds.removeWhere((id) => !items.any((i) => i.inconsistencyId == id));
      },
    );
  }

  bool isSelectable(MobileExcessStock item) => isExcessVerifiable(item);

  void toggle(int inconsistencyId) {
    if (_phase != ExcessResolvePhase.selecting) return;
    if (!_selectedIds.remove(inconsistencyId)) _selectedIds.add(inconsistencyId);
    notifyListeners();
  }

  bool get allSelected {
    final selectable = _items.where(isSelectable);
    return selectable.isNotEmpty && selectable.every((i) => _selectedIds.contains(i.inconsistencyId));
  }

  void toggleAll() {
    if (_phase != ExcessResolvePhase.selecting) return;
    if (allSelected) {
      _selectedIds.clear();
    } else {
      _selectedIds.addAll(_items.where(isSelectable).map((i) => i.inconsistencyId));
    }
    notifyListeners();
  }

  // ── Çözüm ──────────────────────────────────────────────────────────────

  /// Seçilen kayıtlar için çekmeceleri sırayla açar.
  Future<void> start() async {
    final cabin = _cabin;
    if (_phase != ExcessResolvePhase.selecting || _selectedIds.isEmpty || cabin == null) return;

    final selected = _items.where((i) => _selectedIds.contains(i.inconsistencyId)).toList();
    final plan = buildExcessDrawerPlan(selected, cabin);
    _jobs = plan.jobs;
    _unlocated = plan.unlocated;
    _jobIndex = 0;
    _resolvedIds.clear();
    _skippedIds.clear();
    _endRequested = false;

    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: _swreq,
      message: 'Fazla stok tutarsızlık çözümü başladı',
      context: {
        'selected': selected.map((i) => i.inconsistencyId).toList(),
        'drawers': _jobs.length,
        'unlocated': _unlocated.map((i) => i.inconsistencyId).toList(),
      },
    );

    if (_jobs.isEmpty) {
      _finish();
      return;
    }
    await _startJob();
  }

  Future<void> _startJob() async {
    final job = currentJob;
    if (job == null) {
      _finish();
      return;
    }
    _pending = List.of(job.items);
    _setPhase(ExcessResolvePhase.scanningBefore);

    _mockRfid?.report(
      title: 'Tutarsızlık çözümü',
      move: MockRfidMove.remove,
      operationEpcs: job.tags,
      labels: {for (final i in job.items) if (i.rfidTag != null && i.materialName != null) i.rfidTag!: i.materialName!},
    );
    final before = await _drawer.scanClosed();
    if (_disposed || _phase != ExcessResolvePhase.scanningBefore) return;
    if (before == null) {
      _fail(contextlessL10n().cabinOperation_error_rfidScanFailed, retry: ExcessResolvePhase.scanningBefore);
      return;
    }
    _before = before;
    if (_endRequested) {
      _endNow();
      return;
    }

    _setPhase(ExcessResolvePhase.drawerOpen);
    final slots = _cabin!.slots.whereType<MobileSlotVisual>().toList();
    await _drawer.open(slots: slots, slot: job.slot);
  }

  void _onDrawerStage(MobileDrawerStage? prev, MobileDrawerStage next) {
    if (_disposed) return;
    if (next is MobileDrawerClosed && _phase == ExcessResolvePhase.drawerOpen) {
      unawaited(_verify());
    }
    if (next is MobileDrawerFailed && isRunning) {
      _drawerFailure = CabinDrawerFailure(failure: next.failure, detail: next.detail);
      MedLogger.error(
        unit: LogUnit.cabin,
        swreq: _swreq,
        message: 'Fazla stok çözümünde çekmece hatası',
        context: {'failure': next.failure.name, 'detail': next.detail, 'slotId': next.slotId},
      );
      _setPhase(ExcessResolvePhase.fatal);
    }
  }

  /// Çekmece donanım hatası (UI mesajı için).
  CabinOperationFailure? _drawerFailure;
  CabinOperationFailure? get drawerFailure => _drawerFailure;

  Future<void> _verify() async {
    _setPhase(ExcessResolvePhase.verifying);
    final after = await _drawer.scanClosed();
    if (_disposed || _phase != ExcessResolvePhase.verifying) return;
    if (after == null) {
      _fail(contextlessL10n().cabinOperation_error_rfidScanFailed, retry: ExcessResolvePhase.verifying);
      return;
    }

    final check = checkExcessRemoved(items: _pending, before: _before, after: after);
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: _swreq,
      message: 'Fazla stok çözümü kapanış taraması',
      context: {
        'slotId': currentJob?.slot.slotId,
        'removed': check.removed.map((i) => i.inconsistencyId).toList(),
        'stillPresent': check.stillPresent.map((i) => i.inconsistencyId).toList(),
        'rssi': {for (final i in _pending) ?i.rfidTag: '${_before[i.rfidTag]} → ${after[i.rfidTag]}'},
      },
    );

    _pending = check.stillPresent;
    _toSave = check.removed;
    await _save();
  }

  /// Kapanış taramasında çıktığı doğrulanan, servise gönderilecek kayıtlar.
  List<MobileExcessStock> _toSave = const [];

  Future<void> _save() async {
    if (_toSave.isEmpty) {
      _afterSave();
      return;
    }
    _setPhase(ExcessResolvePhase.saving);
    final ids = _toSave.map((i) => i.inconsistencyId).toList();
    var ok = false;
    await executeVoid(
      unloadOp,
      operation: () => _unloadExcessStocks(ids),
      swreq: _swreq,
      onSuccess: () => ok = true,
    );
    if (_disposed) return;
    if (!ok) {
      _fail(message(unloadOp) ?? contextlessL10n().cabinOperation_hint_error, retry: ExcessResolvePhase.saving);
      return;
    }
    _resolvedIds.addAll(ids);
    _toSave = const [];
    _afterSave();
  }

  void _afterSave() {
    if (_endRequested) {
      _endNow();
      return;
    }
    if (_pending.isNotEmpty) {
      _setPhase(ExcessResolvePhase.stillPresent);
      return;
    }
    unawaited(_nextJob());
  }

  Future<void> _nextJob() async {
    await _drawer.stop();
    if (_disposed) return;
    _jobIndex++;
    await _startJob();
  }

  /// Hâlâ kabinde okunan etiketler için çekmeceyi yeniden açar. Açılış öncesi
  /// tarama değişmez; kapanınca kalan kayıtlar yeniden doğrulanır.
  Future<void> reopenToFix() async {
    if (_phase != ExcessResolvePhase.stillPresent) return;
    _setPhase(ExcessResolvePhase.drawerOpen);
    await _drawer.reopen();
  }

  /// İşlemi sonlandırır (SWREQ-CLI-EXCESS-003).
  ///
  /// - Hata / etiket hâlâ kabinde: hemen biter; kapatılmamış kayıtlar bırakılır.
  /// - Tarama / açık çekmece / kayıt sürüyorsa: o adım bitince biter. Açık
  ///   çekmece kapanınca o çekmece yine doğrulanıp kaydedilir (yapılan iş
  ///   kaybolmaz); kalan çekmeceler açılmaz.
  Future<void> requestEnd() async {
    if (!isRunning || _endRequested) return;
    _endRequested = true;
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CLI-EXCESS-003',
      message: 'Fazla stok tutarsızlık çözümü kullanıcı tarafından sonlandırıldı',
      context: {'phase': _phase.name, 'jobIndex': _jobIndex, 'jobs': _jobs.length},
    );
    switch (_phase) {
      case ExcessResolvePhase.error || ExcessResolvePhase.stillPresent:
        _endNow();
      default:
        notifyListeners(); // adım bitince _endNow
    }
  }

  /// Bekleyen kayıtları bırakılmış sayar ve akışı bitirir. Açılmamış
  /// çekmecelerin kayıtları da bırakılmış sayılır.
  void _endNow() {
    _skippedIds.addAll([..._pending, ..._toSave].map((i) => i.inconsistencyId));
    for (final job in _jobs.skip(_jobIndex + 1)) {
      _skippedIds.addAll(job.items.map((i) => i.inconsistencyId));
    }
    _pending = const [];
    _toSave = const [];
    _errorMessage = null;
    _finish();
  }

  /// Hâlâ kabinde okunan kayıtları bırakıp sıradaki çekmeceye geçer.
  Future<void> skipRemaining() async {
    if (_phase != ExcessResolvePhase.stillPresent) return;
    _skippedIds.addAll(_pending.map((i) => i.inconsistencyId));
    MedLogger.warn(
      unit: LogUnit.cabin,
      swreq: _swreq,
      message: 'Fazla stok kayıtları kabinde kaldığı için bırakıldı',
      context: {'ids': _pending.map((i) => i.inconsistencyId).toList()},
    );
    _pending = const [];
    await _nextJob();
  }

  /// RFID taraması ya da kayıt hatasından sonra aynı adımı yeniden dener.
  Future<void> retry() async {
    if (_phase != ExcessResolvePhase.error) return;
    final retryPhase = _retryPhase;
    _errorMessage = null;
    switch (retryPhase) {
      case ExcessResolvePhase.scanningBefore:
        await _startJob();
      case ExcessResolvePhase.verifying:
        await _verify();
      case ExcessResolvePhase.saving:
        await _save();
      default:
        break;
    }
  }

  /// Bitti / donanım hatası → seçim ekranına döner, liste yenilenir.
  Future<void> backToSelection() async {
    if (isRunning) return;
    await _drawer.stop();
    _jobs = const [];
    _pending = const [];
    _unlocated = const [];
    _drawerFailure = null;
    _errorMessage = null;
    _endRequested = false;
    _selectedIds.clear();
    _setPhase(ExcessResolvePhase.selecting);
    await load(_cabin);
  }

  void _finish() {
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: _swreq,
      message: 'Fazla stok tutarsızlık çözümü bitti',
      context: {
        'resolved': _resolvedIds.toList(),
        'skipped': _skippedIds.toList(),
        'unlocated': _unlocated.map((i) => i.inconsistencyId).toList(),
      },
    );
    unawaited(_drawer.stop());
    _setPhase(ExcessResolvePhase.done);
  }

  void _fail(String message, {required ExcessResolvePhase retry}) {
    // Sonlandırma isteği hatayla kesildi: kullanıcı hatayı görür, tekrar
    // dener ya da yeniden "Sonlandır"a basar.
    _endRequested = false;
    _errorMessage = message;
    _retryPhase = retry;
    _setPhase(ExcessResolvePhase.error);
  }

  void _setPhase(ExcessResolvePhase phase) {
    if (_disposed) return;
    _phase = phase;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_drawer.dispose());
    super.dispose();
  }
}
