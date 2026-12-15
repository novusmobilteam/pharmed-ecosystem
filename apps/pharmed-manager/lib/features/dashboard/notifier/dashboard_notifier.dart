import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

// [SWREQ-MGR-DASH-004]
// Manager ana sayfa (G01) — kurumun anlık özeti.
// İstasyon filtresi "Tümü" iken istasyon bazlı uçlar (mac / stationId) her
// istasyon için çağrılıp birleştirilir; bir istasyon seçilince yalnızca o.
// Sınıf: Class B

/// Kabin listesinden türetilen istasyon (kabinler istasyona göre gruplanır).
class DashboardStation {
  const DashboardStation({required this.id, required this.name, required this.mac, required this.cabins});

  final int id;
  final String name;
  final String? mac;
  final List<Cabin> cabins;

  bool get hasMobile => cabins.any((c) => c.type?.isMobile ?? false);
  bool get hasMaster => cabins.any((c) => !(c.type?.isMobile ?? false));
  int get passiveCount => cabins.where((c) => c.status == Status.passive).length;
  bool get hasMac => mac != null && mac!.isNotEmpty;
}

/// Yaklaşan tedavi satırı (tedavi kaydının kalemlerine açılmış hali).
class UpcomingDose {
  const UpcomingDose({required this.time, required this.patient, required this.medicine, required this.stationName});

  final DateTime time;
  final String patient;
  final String medicine;
  final String stationName;
}

class DashboardNotifier extends ChangeNotifier {
  DashboardNotifier({
    required GetDashboardCabinsUseCase getCabins,
    required GetMissingStocksUseCase getMissingStocks,
    required ApproveMissingStockUseCase approveMissingStock,
    required RejectMissingStockUseCase rejectMissingStock,
    required GetDashboardUnappliedPrescriptionsUseCase getUnappliedPrescriptions,
    required GetUpcomingTreatmentsUseCase getUpcomingTreatments,
    required GetDrugActivitiesUseCase getDrugActivities,
    required GetExpiringMaterialsUseCase getExpiredStocks,
    DateTime Function()? now,
  }) : _getCabins = getCabins,
       _getMissingStocks = getMissingStocks,
       _approveMissingStock = approveMissingStock,
       _rejectMissingStock = rejectMissingStock,
       _getUnappliedPrescriptions = getUnappliedPrescriptions,
       _getUpcomingTreatments = getUpcomingTreatments,
       _getDrugActivities = getDrugActivities,
       _getExpiredStocks = getExpiredStocks,
       _now = now ?? ServerClock.now;

  final GetDashboardCabinsUseCase _getCabins;
  final GetMissingStocksUseCase _getMissingStocks;
  final ApproveMissingStockUseCase _approveMissingStock;
  final RejectMissingStockUseCase _rejectMissingStock;
  final GetDashboardUnappliedPrescriptionsUseCase _getUnappliedPrescriptions;
  final GetUpcomingTreatmentsUseCase _getUpcomingTreatments;
  final GetDrugActivitiesUseCase _getDrugActivities;
  final GetExpiringMaterialsUseCase _getExpiredStocks;
  final DateTime Function() _now;

  /// Panoların sessiz yenilenme aralığı (önceki kabin döngüsünün yerine).
  static const refreshInterval = Duration(minutes: 2);

  /// "Yaklaşan tedaviler" penceresi.
  static const upcomingWindow = Duration(hours: 4);

  bool _disposed = false;
  Timer? _refreshTimer;

  /// Her yeniden yükleme bir nesil; eski nesle ait geç yanıtlar yazılmaz
  /// (istasyon filtresi hızlı değiştirildiğinde karışmasın).
  int _generation = 0;

  // ── Kabinler / istasyonlar ──
  List<Cabin> _cabins = [];
  List<Cabin> get cabins => _cabins;

  List<DashboardStation> _stations = [];
  List<DashboardStation> get stations => _stations;

  bool _cabinsLoading = false;
  bool get cabinsLoading => _cabinsLoading;

  String? _cabinsError;
  String? get cabinsError => _cabinsError;

  DateTime? _cabinsLoadedAt;
  DateTime? get cabinsLoadedAt => _cabinsLoadedAt;

  /// Kabin listesi son denemede yenilenemedi, eski liste gösteriliyor.
  bool get cabinsStale => _cabins.isNotEmpty && _cabinsError != null;

  bool get showFullScreenError => _cabins.isEmpty && _cabinsError != null;
  bool get isInitialLoading => _cabins.isEmpty && _cabinsLoading;

  /// Kurumda mobil kabin var mı — yoksa eksik stok paneli hiç çizilmez.
  bool get hasMobileCabins => _stations.any((s) => s.hasMobile);

  /// null = Tümü.
  int? _selectedStationId;
  int? get selectedStationId => _selectedStationId;
  DashboardStation? get selectedStation => _stations.where((s) => s.id == _selectedStationId).firstOrNull;

  List<DashboardStation> get _scope {
    final selected = selectedStation;
    return selected == null ? _stations : [selected];
  }

  // ── Bölümler ──
  DashboardSection<List<PrescriptionItem>> _shortage = const DashboardSection();
  DashboardSection<List<PrescriptionItem>> get shortage => _shortage;

  DashboardSection<List<CabinStock>> _expiredStocks = const DashboardSection();
  DashboardSection<List<CabinStock>> get expiredStocks => _expiredStocks;

  DashboardSection<List<PrescriptionItem>> _unappliedPrescriptions = const DashboardSection();
  DashboardSection<List<PrescriptionItem>> get unappliedPrescriptions => _unappliedPrescriptions;

  DashboardSection<List<UpcomingDose>> _upcoming = const DashboardSection();
  DashboardSection<List<UpcomingDose>> get upcoming => _upcoming;

  DashboardSection<List<PrescriptionItemMovement>> _drugActivities = const DashboardSection();
  DashboardSection<List<PrescriptionItemMovement>> get drugActivities => _drugActivities;

  /// Onay/ret isteği uçuşta olan eksik stok kalemleri.
  final Set<int> _processingIds = {};
  bool isProcessing(int id) => _processingIds.contains(id);

  void _safeNotify() {
    if (_disposed) return;
    notifyListeners();
  }

  Future<void> init() async {
    await fetchCabins();
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(refreshInterval, (_) => refresh(silent: true));
  }

  /// Yenile düğmesi: kabin listesi + tüm panolar.
  Future<void> refresh({bool silent = false}) async {
    await fetchCabins(silent: silent);
  }

  Future<void> fetchCabins({bool silent = false}) async {
    _cabinsLoading = true;
    if (!silent) _cabinsError = null;
    _safeNotify();

    final result = await _getCabins.call();
    if (_disposed) return;

    result.when(
      ok: (value) {
        _cabins = value;
        _stations = _groupByStation(value);
        _cabinsLoading = false;
        _cabinsError = null;
        _cabinsLoadedAt = _now();
        if (_selectedStationId != null && selectedStation == null) _selectedStationId = null;
      },
      error: (error) {
        _cabinsLoading = false;
        _cabinsError = error.message;
        MedLogger.error(
          unit: LogUnit.dashboard,
          swreq: 'SWREQ-MGR-DASH-004',
          message: 'Kabin listesi çekilemedi',
          context: {'error': error.message},
        );
      },
    );
    _safeNotify();
    if (_stations.isNotEmpty) await _loadSections(silent: silent);
  }

  /// İstasyon filtresi (null = Tümü).
  void selectStation(int? stationId) {
    if (stationId == _selectedStationId) return;
    _selectedStationId = stationId;
    _safeNotify();
    _loadSections(silent: false);
  }

  static List<DashboardStation> _groupByStation(List<Cabin> cabins) {
    final byId = <int, List<Cabin>>{};
    for (final c in cabins) {
      final id = _stationIdOf(c);
      if (id == null) continue;
      byId.putIfAbsent(id, () => []).add(c);
    }
    final stations = [
      for (final e in byId.entries)
        DashboardStation(
          id: e.key,
          name: e.value.map((c) => c.station?.name).whereType<String>().firstOrNull ?? '#${e.key}',
          mac: e.value.map((c) => c.station?.macAddress).whereType<String>().where((m) => m.isNotEmpty).firstOrNull,
          cabins: e.value,
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));
    return stations;
  }

  /// Kabinin istasyon id'si — iç içe station nesnesi yoksa üst seviye stationId (dynamic).
  static int? _stationIdOf(Cabin cabin) {
    final nested = cabin.station?.id;
    if (nested != null) return nested;
    final raw = cabin.stationId;
    if (raw is int) return raw;
    return int.tryParse(raw?.toString() ?? '');
  }

  Future<void> _loadSections({required bool silent}) async {
    final gen = ++_generation;
    await Future.wait([
      _loadUnapplied(gen, silent: silent),
      _loadShortage(gen, silent: silent),
      _loadExpired(gen, silent: silent),
      _loadUpcoming(gen, silent: silent),
      _loadActivities(gen, silent: silent),
    ]);
  }

  /// İstasyon bazlı bir ucu kapsamdaki her istasyon için çağırıp birleştirir.
  /// Hepsi başarısızsa hata; bir kısmı başarısızsa gelen veri gösterilir ve
  /// eksik kalan istasyonlar loglanır.
  Future<({List<T>? data, String? error})> _gather<T>(
    List<DashboardStation> stations,
    Future<Result<List<T>?>> Function(DashboardStation s) call,
    String what,
  ) async {
    if (stations.isEmpty) return (data: <T>[], error: null);
    final results = await Future.wait(stations.map(call));
    final merged = <T>[];
    String? firstError;
    var failures = 0;
    for (var i = 0; i < results.length; i++) {
      results[i].when(
        ok: (list) => merged.addAll(list ?? const []),
        error: (e) {
          failures++;
          firstError ??= e.message;
          MedLogger.error(
            unit: LogUnit.dashboard,
            swreq: 'SWREQ-MGR-DASH-004',
            message: '$what istasyon için çekilemedi',
            context: {'stationId': stations[i].id, 'error': e.message},
          );
        },
      );
    }
    if (failures == results.length) return (data: null, error: firstError);
    return (data: merged, error: null);
  }

  DashboardSection<List<T>> _apply<T>(
    DashboardSection<List<T>> previous,
    ({List<T>? data, String? error}) r, {
    required bool silent,
  }) {
    if (r.data != null) return DashboardSection(data: r.data, savedAt: _now());
    // Sessiz turda eski veri korunur, panel-içi hata gösterilmez.
    if (silent) return previous.copyWith(isLoading: false);
    return DashboardSection(data: null, error: r.error);
  }

  Future<void> _loadShortage(int gen, {required bool silent}) async {
    if (!silent) _shortage = _shortage.copyWith(isLoading: true, error: null);
    final targets = _scope.where((s) => s.hasMobile && s.hasMac).toList();
    final r = await _gather<PrescriptionItem>(
      targets,
      (s) => _getMissingStocks.call(mac: s.mac!),
      'Eksik stok bildirimleri',
    );
    if (_disposed || gen != _generation) return;
    final next = _apply(_shortage, r, silent: silent);
    final data = [...?next.data]..sort((a, b) => (b.activityDate ?? DateTime(0)).compareTo(a.activityDate ?? DateTime(0)));
    _shortage = next.data == null ? next : DashboardSection(data: data, savedAt: next.savedAt);
    final liveIds = data.map((e) => e.id).whereType<int>().toSet();
    _processingIds.removeWhere((id) => !liveIds.contains(id));
    _safeNotify();
  }

  /// SKT geçmiş malzemeler — master kabinli istasyonlar (`Dashboard/miadDate?stationId=X`).
  Future<void> _loadExpired(int gen, {required bool silent}) async {
    if (!silent) _expiredStocks = _expiredStocks.copyWith(isLoading: true, error: null);
    final targets = _scope.where((s) => s.hasMaster).toList();
    final r = await _gather<CabinStock>(
      targets,
      (s) => _getExpiredStocks.call(stationId: s.id, forceRefresh: !silent),
      'SKT geçmiş malzemeler',
    );
    if (_disposed || gen != _generation) return;
    final next = _apply(_expiredStocks, r, silent: silent);
    _expiredStocks = next.data == null
        ? next
        : DashboardSection(
            data: [...next.data!]
              ..sort((a, b) => (a.miadDate ?? DateTime(9999)).compareTo(b.miadDate ?? DateTime(9999))),
            savedAt: next.savedAt,
          );
    _safeNotify();
  }

  /// Uygulanmamış reçeteler kurum geneli (istasyondan bağımsız uç).
  Future<void> _loadUnapplied(int gen, {required bool silent}) async {
    if (!silent) _unappliedPrescriptions = _unappliedPrescriptions.copyWith(isLoading: true, error: null);
    final result = await _getUnappliedPrescriptions.call();
    if (_disposed || gen != _generation) return;
    result.when(
      ok: (data) => _unappliedPrescriptions = DashboardSection(data: data, savedAt: _now()),
      error: (e) {
        MedLogger.error(
          unit: LogUnit.dashboard,
          swreq: 'SWREQ-MGR-DASH-004',
          message: 'Uygulanmamış reçeteler çekilemedi',
          context: {'error': e.message},
        );
        _unappliedPrescriptions = silent
            ? _unappliedPrescriptions.copyWith(isLoading: false)
            : DashboardSection(data: null, error: e.message);
      },
    );
    _safeNotify();
  }

  Future<void> _loadUpcoming(int gen, {required bool silent}) async {
    if (!silent) _upcoming = _upcoming.copyWith(isLoading: true, error: null);
    final targets = _scope.where((s) => s.hasMac).toList();
    final r = await _gather<UpcomingDose>(
      targets,
      (s) async => (await _getUpcomingTreatments.call(mac: s.mac!)).when(
        ok: (list) => Result<List<UpcomingDose>?>.ok(expandUpcoming(list, s.name)),
        error: (e) => Result<List<UpcomingDose>?>.error(e),
      ),
      'Yaklaşan tedaviler',
    );
    if (_disposed || gen != _generation) return;
    final next = _apply(_upcoming, r, silent: silent);
    if (next.data != null) {
      final now = _now();
      final until = now.add(upcomingWindow);
      final rows = next.data!.where((d) => !d.time.isBefore(now) && !d.time.isAfter(until)).toList()
        ..sort((a, b) => a.time.compareTo(b.time));
      _upcoming = DashboardSection(data: rows, savedAt: next.savedAt);
    } else {
      _upcoming = next;
    }
    _safeNotify();
  }

  /// Tedavi kayıtlarını uygulama saati satırlarına açar.
  @visibleForTesting
  static List<UpcomingDose> expandUpcoming(List<UpcomingTreatment> list, String stationName) => [
    for (final t in list)
      for (final d in t.details ?? const <TreatmentDetail>[])
        if (d.time != null)
          UpcomingDose(
            time: d.time!,
            patient: t.patientFullName ?? [t.patientName, t.patientSurname].whereType<String>().join(' '),
            medicine: d.medicine?.name ?? d.materialName ?? '-',
            stationName: stationName,
          ),
  ];

  Future<void> _loadActivities(int gen, {required bool silent}) async {
    if (!silent) _drugActivities = _drugActivities.copyWith(isLoading: true, error: null);
    final targets = _scope.where((s) => s.hasMac).toList();
    final r = await _gather<PrescriptionItemMovement>(
      targets,
      (s) => _getDrugActivities.call(mac: s.mac!),
      'İlaç hareketleri',
    );
    if (_disposed || gen != _generation) return;
    final next = _apply(_drugActivities, r, silent: silent);
    _drugActivities = next.data == null
        ? next
        : DashboardSection(
            data: [...next.data!]
              ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))),
            savedAt: next.savedAt,
          );
    _safeNotify();
  }

  // ── Panel-içi yeniden dene ──
  Future<void> retryShortage() => _loadShortage(_generation, silent: false);
  Future<void> retryUnapplied() => _loadUnapplied(_generation, silent: false);
  Future<void> retryExpiredStocks() => _loadExpired(_generation, silent: false);
  Future<void> retryUpcoming() => _loadUpcoming(_generation, silent: false);
  Future<void> retryDrugActivities() => _loadActivities(_generation, silent: false);

  // ── Eksik stok onay / ret ──
  Future<void> approveMissingStock(int id) => _runMovementAction(id, _approveMissingStock.call, 'onaylandı');

  Future<void> rejectMissingStock(int id) => _runMovementAction(id, _rejectMissingStock.call, 'reddedildi');

  Future<void> _runMovementAction(int itemId, Future<Result<void>> Function(int id) action, String actionLabel) async {
    if (_processingIds.contains(itemId)) return;

    _processingIds.add(itemId);
    _safeNotify();

    final result = await action(itemId);
    if (_disposed) return;

    await result.when(
      ok: (_) async {
        MedLogger.info(
          unit: LogUnit.dashboard,
          swreq: 'SWREQ-MGR-DASH-005',
          message: 'Eksik stok bildirimi $actionLabel',
          context: {'prescriptionDetailId': itemId},
        );
        _processingIds.remove(itemId);
        await _loadShortage(_generation, silent: false);
      },
      error: (e) {
        _processingIds.remove(itemId);
        _shortage = _shortage.copyWith(error: e.message);
        _safeNotify();
        MedLogger.error(
          unit: LogUnit.dashboard,
          swreq: 'SWREQ-MGR-DASH-005',
          message: 'Eksik stok bildirimi işlemi başarısız',
          context: {'prescriptionDetailId': itemId, 'error': e.message},
        );
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _refreshTimer?.cancel();
    super.dispose();
  }
}
