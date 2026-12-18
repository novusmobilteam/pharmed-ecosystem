import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import 'mobile_refill_state.dart';

// Kabinde olan ilaçlar => Snapshottan gelir => baselineEpcs
// Dolum yapılacak ilaçlar => Kullanıcının seçiminde gelir => expectedEpcs
// Kabinden alınmaması gereken bir ilaç alındı =>

// [SWREQ-CLI-REFILL-004] [IEC 62304 §5.5]
// Mobil kabin ilaç dolum ekranı state yönetimi.
//
// Sorumluluk:
//   - CabinVisualizerData'dan slot + atama verilerini alır
//   - Göz seçimi → hasta bilgisini çözer → reçeteleri çeker
//   - Dolum başlatma → çekmece açar → baseline RFID snapshot alır
//   - Baseline sonrası reconciliation kümelerini kurar (rfid-stock-notifications §3)
//   - Canlı RFID read/lost event'leriyle kümeleri güncel tutar (bidirectional)
//   - Dolum tamamlama → KAYIT ÖNCE, ardından fire-and-forget bildirim akışı (§7)
//
// İlişkili dosyalar:
//   - mobile_refill_state.dart   → state hiyerarşisi
//   - mobile_refill_panel.dart   → sağ panel (action bar, prescription listesi)
//   - mobile_refill_view.dart    → root view (scaffold + snackbar handling)
//
// Skill referansları:
//   - rfid-stock-notifications   → bildirim akışı, reconciliation matematiği
//   - pharmed-rfid-entegrasyonu  → orchestrator + RfidScanSession API'leri
//
// Sınıf: Class B

final mobileRefillNotifierProvider = NotifierProvider<MobileRefillNotifier, MobileRefillState>(
  MobileRefillNotifier.new,
);

class MobileRefillNotifier extends Notifier<MobileRefillState> {
  late final MobileDrawerOrchestrator _drawer;

  GetBedAssignmentsUseCase get _getAssignments => ref.read(getBedAssignmentsUseCaseProvider);
  GetPatientPrescriptionHistoryUseCase get _getPrescriptionHistory =>
      ref.read(getPatientPrescriptionHistoryUseCaseProvider);

  RefillMobileCabinUseCase get _refillMobileCabin => ref.read(refillMobileCabinUseCaseProvider);
  GetCabinExpectedEpcsUseCase get _getCabinExpectedEpcs => ref.read(getCabinExpectedEpcsUseCaseProvider);

  /// Eksik Stok Bildirimi — UNPLANNED EPC'leri için backend'e bildirir.
  /// Dolum'da `CabinInventoryType.refill` ile çağrılır.
  ReportMissingStockUseCase get _reportMissingStock => ref.read(reportMissingStockUseCaseProvider);

  // ── EXPECTED_MAP (§3) ───────────────────────────────────────────────────
  // Baseline scan'in yan ürünü; reconciliation kümeleri kurulurken ve
  // bildirim üretirken (EPC → itemId/materialId çözümü) kullanılır.
  // State class'larında tutulmaz çünkü boyutu büyüyebilir ve reactive UI'a
  // ihtiyaç duyulmaz. cancel/error/success akışlarında temizlenir.
  Map<String, CabinExpectedEpc> _expectedMap = const <String, CabinExpectedEpc>{};

  /// Açılış öncesi taramada okunan ama kabine ait olmayan etiketler (kabinin
  /// yanındaki araba vb.). Kapanış taramasında da okunurlarsa "konuldu"
  /// sayılmazlar (#420).
  Set<String> _environmentEpcs = const {};

  /// Açılış öncesi taramadaki RSSI'lar ve kabin içi eşiği. Kapanış
  /// taramasında yer değiştirmeyi anlamak için kullanılır (#428).
  Map<String, int> _preRssi = const {};
  int? _insideThreshold;

  /// Engelleyen olağan dışı harekette otomatik tamamlama sayacı (#467).
  late final _autoComplete = RfidAnomalyAutoComplete(unit: LogUnit.refill);

  /// Kapanış taramasında kabine giren yabancı etiketlerin ilaca çözümü.
  /// Kayıttan sonra fazla stok bildirimi için kullanılır (#467).
  ForeignTagResolution _foreign = ForeignTagResolution.empty;

  @override
  MobileRefillState build() {
    // Drawer + RFID composition. Callback'ler operasyon semantiğine göre
    // küme geçişlerini yönetir.
    _drawer = MobileDrawerOrchestrator(ref: ref)
      ..init(onStageChange: _onDrawerStageChange, flowName: 'mobileRefill');
    ref.onDispose(() {
      _autoComplete.disarm();
      _drawer.dispose();
    });

    return const MobileRefillUninitialized();
  }

  /// Ekran açıldıktan sonra view tarafından bir kez çağrılır.
  /// Cabin verisinden slot/mobileSlot listesini çıkarır ve atamaları yükler.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> init(CabinVisualizerData data) async {
    final slots = data.slots.whereType<MobileSlotVisual>().toList();
    final mobileSlots = data.mobileSlots;

    state = MobileRefillLoading(slots: slots, cabinId: data.cabinId);

    final assignmentResult = await _getAssignments.call();

    state = assignmentResult.when(
      ok: (assignments) =>
          MobileRefillIdle(slots: slots, mobileSlots: mobileSlots, assignments: assignments, cabinId: data.cabinId),
      error: (e) => MobileRefillError(
        message: e.message,
        previousState: MobileRefillIdle(
          slots: slots,
          mobileSlots: mobileSlots,
          assignments: const [],
          cabinId: data.cabinId,
        ),
      ),
    );
  }

  /// Sol panel'deki hasta listesinden bir hasta seçildiğinde çağrılır.
  /// İlgili göze otomatik gider — mevcut [onCellTap] akışını kullanır.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> selectAssignment(BedAssignment assignment) async {
    if (assignment.cellId == null) return;

    final coord = state.assignmentByCoord.entries
        .where((e) => e.value.id == assignment.id)
        .map((e) => e.key)
        .firstOrNull;
    if (coord == null) return;

    final slot = state.slots.where((s) => s.slotId == coord.$1).firstOrNull;
    if (slot == null) return;
    if (state.selectedSlotId != slot.slotId) {
      onSlotTap(slot);
    }

    await onCellTap(coord);
  }

  /// Slot tıklandığında çağrılır. Aynı slot ikinci kez tıklanırsa seçim
  /// iptal edilir (toggle).
  ///
  /// SWREQ-CLI-REFILL-001
  void onSlotTap(MobileSlotVisual slot) {
    final current = state;
    final slots = current.slots;
    final ms = current.mobileSlots;
    final assignments = current.assignments;
    final cabinId = current.cabinId;

    if (current.selectedSlotId == slot.slotId) {
      state = MobileRefillIdle(slots: slots, mobileSlots: ms, assignments: assignments, cabinId: cabinId);
      return;
    }

    state = MobileRefillSlotSelected(
      slots: slots,
      mobileSlots: ms,
      selectedSlot: slot,
      assignments: assignments,
      cabinId: cabinId,
    );
  }

  /// Göz tıklandığında çağrılır. Hasta varsa reçeteleri yükler, yoksa
  /// NoPatient'a geçer. Aynı göz ikinci kez tıklanırsa seçim iptal edilir.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> onCellTap(MobileCellCoord coord) async {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    final slots = current.slots;
    final ms = current.mobileSlots;
    final assignments = current.assignments;
    final cabinId = current.cabinId;

    if (current.selectedCell == coord) {
      state = MobileRefillSlotSelected(
        slots: slots,
        mobileSlots: ms,
        selectedSlot: selectedSlot,
        assignments: assignments,
        cabinId: cabinId,
      );
      return;
    }

    final assignment = current.assignmentByCoord[coord];

    if (assignment?.hospitalization?.patient == null) {
      state = MobileRefillNoPatient(
        slots: slots,
        mobileSlots: ms,
        selectedSlot: selectedSlot,
        selectedCell: coord,
        assignments: assignments,
        cabinId: cabinId,
      );
      return;
    }

    await _loadPrescriptions(
      slots: slots,
      mobileSlots: ms,
      selectedSlot: selectedSlot,
      selectedCell: coord,
      assignments: assignments,
      cabinId: cabinId,
      assignment: assignment!,
    );
  }

  /// Ready/NoPatient state'inden hasta listesine geri döner.
  /// Slot seçimi korunur (kullanıcı aynı çekmecedeyse devam edebilir).
  ///
  /// SWREQ-CLI-REFILL-001
  void clearPatientSelection() {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    state = MobileRefillSlotSelected(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      selectedSlot: selectedSlot,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  /// SWREQ-CLI-REFILL-001
  void onDatePresetChanged(DateRangePreset preset) {
    final current = state;
    if (current is! MobileRefillReady) return;
    state = current.copyWith(datePreset: preset);
    _reloadPrescriptions();
  }

  /// SWREQ-CLI-REFILL-001
  void onStatusFilterChanged(PrescriptionMovementType? type) {
    final current = state;
    if (current is! MobileRefillReady) return;
    state = current.copyWith(statusFilter: type, clearStatusFilter: type == null);
    _reloadPrescriptions();
  }

  /// İlaç işaretle/işareti kaldır.
  ///
  /// SWREQ-CLI-REFILL-001
  void toggleItemSelection(int itemId) {
    final current = state;
    if (current is! MobileRefillReady) return;

    final item = current.prescriptionItems.firstWhereOrNull((i) => i.id == itemId);
    if (item == null || !(item.status?.canFill ?? false)) return;

    final next = {...current.selectedItemIds};
    if (!next.add(itemId)) next.remove(itemId);
    state = current.copyWith(selectedItemIds: next);
  }

  /// Filtre değişikliklerinde reçete listesini yeniden çeker.
  /// Seçimi sıfırlar — eski seçim yeni listede olmayabilir.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> _reloadPrescriptions() async {
    final current = state;
    if (current is! MobileRefillReady) return;

    final result = await _getPrescriptionHistory.call(
      current.patient.id!,
      params: PagedQueryParamsBuilder.fromPreset(
        preset: current.datePreset,
        filters: [if (current.statusFilter != null) Filter.eq('lastMovement.detailStatusId', current.statusFilter!.id)],
      ),
    );

    result.when(
      ok: (items) => state = current.copyWith(prescriptionItems: items, selectedItemIds: {}),
      error: (e) => state = MobileRefillError(message: e.message, previousState: current),
    );
  }

  /// Yeni bir göz seçildiğinde o hastanın reçetelerini yükler.
  /// Loading sırasında sol/orta panel kaybolmasın diye [MobileRefillLoading]'e
  /// slot/mobileSlots/assignments dolu olarak geçilir.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> _loadPrescriptions({
    required List<MobileSlotVisual> slots,
    required List<MobileDrawerSlot> mobileSlots,
    required MobileSlotVisual selectedSlot,
    required MobileCellCoord selectedCell,
    required List<BedAssignment> assignments,
    required int cabinId,
    required BedAssignment assignment,
  }) async {
    final patient = assignment.hospitalization?.patient;
    if (patient?.id == null) return;

    state = MobileRefillLoading(
      slots: slots,
      cabinId: cabinId,
      selectedSlot: selectedSlot,
      mobileSlots: mobileSlots,
      assignments: assignments,
    );

    final result = await _getPrescriptionHistory.call(
      patient!.id!,
      params: PagedQueryParamsBuilder.fromPreset(
        preset: DateRangePreset.today,
        filters: [Filter.eq('lastMovement.detailStatusId', PrescriptionMovementType.filledWaiting.id)],
      ),
    );

    result.when(
      ok: (items) {
        state = MobileRefillReady(
          slots: slots,
          mobileSlots: mobileSlots,
          selectedSlot: selectedSlot,
          selectedCell: selectedCell,
          assignments: assignments,
          cabinId: cabinId,
          patient: patient,
          bed: assignment.bed,
          room: assignment.bed?.room,
          prescriptionItems: items,
          selectedItemIds: const {},
        );
      },
      error: (e) {
        state = MobileRefillError(
          message: e.message,
          previousState: MobileRefillNoPatient(
            slots: slots,
            mobileSlots: mobileSlots,
            selectedSlot: selectedSlot,
            selectedCell: selectedCell,
            assignments: assignments,
            cabinId: cabinId,
          ),
        );
      },
    );
  }

  /// Doluma başla → orchestrator'a çekmece açma komutu gönderir.
  ///
  /// Akış (#420):
  ///   1. [_scanThenOpen]: çekmece kapalıyken kabin taranır (baseline)
  ///   2. _drawer.open() çağrılır; çekmece açıkken RFID kapalıdır
  ///   3. Opened → Ready; kullanıcı ilaçları koyup çekmeceyi kapatır
  ///   4. Closed → [_scanAfterClose]: kabin yeniden taranır ve değerlendirilir
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> startRefill() async {
    final current = state;
    if (current is! MobileRefillReady) return;
    if (current.selectedItemIds.isEmpty) return;

    // Önceki işlemden (ör. dismissError sonrası) kalan RFID kümeleri temizlenir;
    // her dolum kendi baseline'ı ile başlar (#412).
    _resetExpectedMap();
    // Önce kabin taranır (çekmece kapalı), sonra çekmece açılır (#420).
    await _scanThenOpen(current.clearedRfidState);
  }

  /// Çekmece KAPALIYKEN kabini tarar, ardından çekmeceyi açar (#420).
  ///
  /// RFID anteni kabinin içinde: açık çekmecenin ucu okunamıyor, güç
  /// artırılınca etraftaki ilgisiz etiketler okunuyor. Bu yüzden RFID yalnızca
  /// çekmece kapalıyken okunur. Açılış öncesi tarama baseline'ı kurar
  /// ([partitionRfidSnapshot]); kabine ait olmayan çevre etiketleri
  /// [_environmentEpcs]'e alınır. Çekmece açıkken RFID kapalıdır.
  ///
  /// SWREQ-CLI-REFILL-009
  Future<void> _scanThenOpen(MobileRefillReady ready) async {
    state = MobileRefillDrawerOpening(ready: ready.copyWith(baselineCompleted: false));

    final expectedResult = await _getCabinExpectedEpcs.call(ready.cabinId);
    String? errorMessage;
    expectedResult.when(
      ok: (value) => _expectedMap = {for (final e in value) ?e.rfidTag: e},
      error: (e) => errorMessage = e.message,
    );
    if (errorMessage != null) {
      state = MobileRefillError(message: errorMessage!, previousState: ready);
      return;
    }

    // Sahte okuyucuda kabin ve işlem etiketleri hazırlanır (gerçekte null).
    ref
        .read(mockRfidControllerProvider)
        ?.report(
          title: 'Dolum',
          move: MockRfidMove.place,
          operationEpcs: ready.expectedEpcs,
          items: ready.prescriptionItems,
          cabinTags: _expectedMap,
        );
    final observed = await _drawer.scanClosed();
    if (state is! MobileRefillDrawerOpening) return; // tarama sırasında iptal / hata
    if (observed == null) {
      state = MobileRefillError(message: contextlessL10n().cabinOperation_error_rfidScanFailed, previousState: ready);
      return;
    }

    final pre = classifyPreOpenScan(
      observed: observed,
      cabinEpcs: _cabinEpcs,
      incomingEpcs: ready.expectedEpcs,
    );
    _environmentEpcs = pre.environmentEpcs;
    _preRssi = observed;
    _insideThreshold = pre.insideThreshold;

    MedLogger.info(
      unit: LogUnit.refill,
      swreq: 'SWREQ-CLI-REFILL-009',
      message: 'Açılış öncesi kabin taraması',
      context: {
        'observed': observed.length,
        'baseline': pre.baselineEpcs.length,
        'environment': pre.environmentEpcs.length,
        'insideThreshold': pre.insideThreshold,
      },
    );

    final scanned = ready.copyWith(
      baselineCompleted: true,
      baselineEpcs: pre.baselineEpcs,
      baselineLostEpcs: const {},
      placedEpcs: const {},
    );
    state = MobileRefillDrawerOpening(ready: scanned);
    await _drawer.open(slots: scanned.slots, slot: scanned.selectedSlot);
  }

  /// Çekmece kapandı: kabini yeniden tarar ve açılış öncesi taramayla
  /// karşılaştırır ([reconcileClosedScan]). Olağan dışı hareket yoksa
  /// kaydeder; varsa [MobileRefillAnomaly] ile kullanıcıya sorar (#420).
  ///
  /// SWREQ-CLI-REFILL-012
  Future<void> _scanAfterClose(MobileRefillReady ready) async {
    state = MobileRefillVerifying(ready: ready);
    _foreign = ForeignTagResolution.empty;

    final after = await _drawer.scanClosed();
    if (state is! MobileRefillVerifying) return;
    if (after == null) {
      state = MobileRefillError(
        message: contextlessL10n().cabinOperation_error_rfidScanFailed,
        previousState: MobileRefillVerifying(ready: ready),
      );
      return;
    }

    final result = reconcileClosedScan(
      baselineEpcs: ready.baselineEpcs,
      environmentEpcs: _environmentEpcs,
      before: _preRssi,
      after: after,
      insideThreshold: _insideThreshold,
      incomingEpcs: ready.expectedEpcs,
    );
    final scanned = ready.copyWith(
      baselineEpcs: result.baselineEpcs,
      baselineLostEpcs: result.baselineLostEpcs,
      placedEpcs: result.placedEpcs,
    );
    final anomalies = _anomaliesOf(scanned);

    MedLogger.info(
      unit: LogUnit.refill,
      swreq: 'SWREQ-CLI-REFILL-012',
      message: 'Kapanış sonrası kabin taraması',
      context: {
        'observed': after.length,
        'lost': result.baselineLostEpcs.length,
        'placed': result.placedEpcs.length,
        'insideThreshold': _insideThreshold,
        // Saha ayarı için: çıkan/giren etiketlerin önce → sonra RSSI'ları.
        'rssi': {
          for (final epc in {...result.baselineLostEpcs, ...result.placedEpcs})
            epc: '${_preRssi[epc]} → ${after[epc]}',
        },
        'anomalies': [for (final a in anomalies) '${a.kind.name}:${a.epcs.length}'],
      },
    );

    if (anomalies.isEmpty) {
      await _saveRefill(scanned);
      return;
    }
    _foreign = await _resolveForeign(scanned, anomalies);
    if (state is! MobileRefillVerifying) return; // çözüm sırasında iptal / hata
    state = MobileRefillAnomaly(
      ready: scanned,
      anomalies: anomalies,
      foreign: _foreign,
      autoCompleteAt: _autoComplete.arm(anomalies, _completeAfterTimeout),
    );
  }

  /// Kapanış taramasına göre olağan dışı hareketler (#420).
  List<RfidAnomaly> _anomaliesOf(MobileRefillReady r) => buildRfidAnomalies(
    // Konacağı taahhüt edilen ama kabinde okunmayan dolum hedefi — kayda girmez.
    notPlaced: r.expectedEpcs.difference(r.placedEpcs),
    unplannedRemoval: r.baselineLostEpcs,
    foreignTag: r.unexpectedEpcs,
  );

  /// Kabine giren yabancı etiketleri ilaca çözer: hastanın satırları,
  /// kabinin etiket listesi, ardından servis (başka hastanın ilacı) (#467).
  Future<ForeignTagResolution> _resolveForeign(MobileRefillReady ready, List<RfidAnomaly> anomalies) {
    final foreign = {
      for (final a in anomalies)
        if (a.kind == RfidAnomalyKind.foreignTag) ...a.epcs,
    };
    return resolveForeignTagsWithLookup(
      foreign: foreign,
      items: ready.prescriptionItems,
      cabinTags: _expectedMap,
      lookup: ref.read(getPrescriptionItemByRfidTagUseCaseProvider).call,
      unit: LogUnit.refill,
    );
  }

  /// Engelleyen harekette kullanıcı süre içinde düzeltmeye başlamadı
  /// (kabinden uzaklaştı): işlem bu haliyle kaydedilir, tutarsızlık
  /// bildirimleri kayıttan sonra gider (#467).
  ///
  /// SWREQ-CLI-RFID-SCAN-008
  Future<void> _completeAfterTimeout() async {
    final current = state;
    if (current is! MobileRefillAnomaly) return;
    await _saveRefill(current.ready);
  }

  /// Olağan dışı hareket → "Bu haliyle tamamla". Fiziksel duruma göre kaydeder;
  /// eksik/fazla stok bildirimleri kayıttan sonra gider (#420).
  ///
  /// SWREQ-CLI-REFILL-012
  Future<void> completeAsIs() async {
    final current = state;
    if (current is! MobileRefillAnomaly) return;
    // Engelleyen harekette kullanıcı bilinçli olarak tamamlayamaz (#467).
    if (current.blocksCompletion) return;
    await _saveRefill(current.ready);
  }

  /// Olağan dışı hareket → "Çekmeceyi açıp düzelt". Çekmece yeniden açılır
  /// (RFID kapalı); kapanınca kabin yeniden taranır. Açılış öncesi tarama
  /// (baseline) değişmez (#420).
  ///
  /// SWREQ-CLI-REFILL-012
  Future<void> openToFix() async {
    final current = state;
    if (current is! MobileRefillAnomaly) return;
    _autoComplete.disarm();
    state = MobileRefillDrawerOpening(ready: current.ready);
    await _drawer.reopen();
  }

  /// Hata → "Tekrar Dene": kapanış taramasını ya da kaydı yeniden dener.
  Future<void> retryComplete() async {
    final current = state;
    if (current is! MobileRefillError) return;
    switch (current.previousState) {
      case MobileRefillVerifying(:final ready):
        await _scanAfterClose(ready);
      case MobileRefillSaving(:final ready):
        await _saveRefill(ready);
      default:
        break;
    }
  }

  /// Sahte donanımda çekmecenin kapanmasını taklit eder (yalnızca test sürümü).
  void closeMockDrawer() => closeMockMobileDrawer(ref);

  /// Kabine konan yabancı etiketler için fazla stok bildirimi (#420).
  Future<void> _reportForeignTags(MobileRefillReady r, ForeignTagResolution foreign) => reportForeignTagsAsExcess(
    resolution: foreign,
    hospitalizationId: r.assignmentByCoord[r.selectedCell]?.hospitalization?.id,
    type: CabinInventoryType.refill,
    reportExcess: ref.read(reportExcessStockUseCaseProvider),
    unit: LogUnit.refill,
  );

  /// Backend'e göre bu kabinde olması gereken tag'ler (EXPECTED_MAP anahtarları).
  Set<String> get _cabinEpcs => _expectedMap.keys.where((e) => e.isNotEmpty).toSet();

  /// Dolum kaydı + ardından bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA —
  /// rfid-stock-notifications §7). Çekmece kapalıyken, kapanış
  /// taramasından sonra çağrılır.
  ///
  /// Payload: seçili RFID'li hedeflerden yalnızca yerleştirildiği
  /// kesinleşenler (placedEpcs) + RFID'siz seçili item'lar.
  /// UNEXPECTED_LOST için bildirim üretilmez (§5.1 Dolum matris).
  ///
  /// SWREQ-CLI-REFILL-010
  Future<void> _saveRefill(MobileRefillReady ready) async {
    state = MobileRefillSaving(ready: ready);

    final params = ready.prescriptionItems
        .where((i) {
          if (i.id == null || !ready.selectedItemIds.contains(i.id)) return false;
          final isRfid = i.medicine is Drug && (i.medicine as Drug).isRfidEnable && i.rfidTag != null;
          if (isRfid) return ready.placedEpcs.contains(i.rfidTag);
          return true;
        })
        .map((i) => RefillMobileCabinParams(prescriptionDetailId: i.id!, epc: i.rfidTag))
        .toList();

    if (params.isEmpty) {
      unawaited(_reportAfterSave(ready));
      state = MobileRefillSuccess(ready: ready);
      return;
    }

    final result = await _refillMobileCabin(params);

    result.when(
      ok: (_) {
        unawaited(_reportAfterSave(ready));
        state = MobileRefillSuccess(ready: ready);
      },
      // Kayıt başarısız → Error; "Tekrar Dene" yalnızca kaydı yeniden dener.
      error: (e) => state = MobileRefillError(message: e.message, previousState: MobileRefillSaving(ready: ready)),
    );
  }

  /// Kayıt sonrası bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA): eksik stok,
  /// ardından kabine konan yabancı etiketler için fazla stok (#420).
  Future<void> _reportAfterSave(MobileRefillReady ready) async {
    // Kayıttan hemen sonra sıfırlanabileceği için baştan alınır.
    final foreign = _foreign;
    await _reportUnplannedMovements(ready);
    await _reportForeignTags(ready, foreign);
  }

  /// Hiçbir bildirim hatası kullanıcıyı durdurmaz; sadece log atılır.
  ///
  /// Bildirim türleri (rfid-stock-notifications §6 — Dolum matris):
  ///   - UNPLANNED       → ReportMissingStockUseCase (Eksik Stok bildirimi)
  ///   - UNEXPECTED_LOST → bildirim YOK (düzeltici hareket)
  ///   - NOT_FOUND       → N/A (Dolum'da SELECTED EPC'leri yok)
  ///   - Manuel buton    → Yok (Dolum'da kullanıcı dolduran taraf, bildirmesine gerek yok)
  ///
  /// UNPLANNED EPC'lerini prescriptionItemId'ye çevirmek için
  /// [expectedSnapshot] parametresi kullanılır. Notifier-level `_expectedMap`
  /// complete sırasında reset edildiği için snapshot parametre olarak alınır
  /// (race condition guard).
  ///
  /// SWREQ-CLI-REFILL-011
  Future<void> _reportUnplannedMovements(MobileRefillReady ready) async {
    // Yalnızca kabinden çıkarılanlar. Konmayan dolum hedefleri kayda girmez,
    // eksik olarak da bildirilmez (#420, #428).
    final missing = ready.baselineLostEpcs;
    if (missing.isEmpty) return;

    for (final epc in missing) {
      // Backend kabin listesinde yoksa hastanın reçete satırlarından bulunur (#428).
      final prescriptionItemId =
          _expectedMap[epc]?.prescriptionItemId ?? prescriptionItemIdForTag(epc, ready.prescriptionItems);
      if (prescriptionItemId == null) {
        continue;
      }

      await _reportMissingStock.call(prescriptionItemId: prescriptionItemId, type: CabinInventoryType.refill);
    }
  }

  void _onDrawerStageChange(MobileDrawerStage? prev, MobileDrawerStage next) {
    // ── Çekmece açıldı → işlem ekranı. RFID kapalı (#420) ────────────────
    if (next is MobileDrawerOpened) {
      final current = state;
      if (current is MobileRefillDrawerOpening && current.ready.baselineCompleted) state = current.ready;
    }

    // ── Çekmece kapandı → kabini tara, olağan dışı hareketi değerlendir ──
    if (next is MobileDrawerClosed) {
      final current = state;
      if (current is MobileRefillReady && current.baselineCompleted) unawaited(_scanAfterClose(current));
    }

    // ── Çekmece donanım hatası → kurtarılamaz, FatalError ────────────────
    if (next is MobileDrawerFailed) {
      _resetExpectedMap();
      final current = state;
      final cleaned = switch (current) {
        MobileRefillReady r => r.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileRefillDrawerOpening(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileRefillVerifying(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileRefillAnomaly(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileRefillSaving(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        _ => current,
      };
      state = MobileRefillFatalError(
        failure: CabinDrawerFailure(failure: next.failure, detail: next.detail),
        previousState: cleaned,
      );
    }
  }

  /// Error snackbar kapatıldığında previousState'e geri döner.
  /// Complete fail durumunda previousState RFID state'li Ready'dir → kullanıcı
  /// retry edebilir.
  ///
  /// SWREQ-CLI-REFILL-001
  void dismissError() {
    final current = state;
    final previous = switch (current) {
      MobileRefillError(:final previousState) => previousState,
      MobileRefillFatalError(:final previousState) => previousState,
      _ => null,
    };
    if (previous == null) return;

    unawaited(_drawer.stop());
    _resetExpectedMap();

    // previousState'ten gerçek Ready'yi çıkar — wrapper/NoPatient olabilir.
    final ready = current.readyContext;
    state = ready ?? previous;
  }

  /// Success snackbar kapatıldığında işlem sonlanır: drawer kapatılır ve
  /// slot seçim ekranına (Idle) dönülür. Kullanıcı yeni hasta/slot seçer.
  ///
  /// SWREQ-CLI-REFILL-001
  Future<void> dismissSuccess() async {
    final current = state;
    if (current is! MobileRefillSuccess) return;

    await _drawer.stop(); // stage → Idle, ActionBar "Başlat" gösterir

    state = MobileRefillIdle(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  /// Baseline'ın yan ürünü olan EXPECTED_MAP'i boşaltır.
  /// Cancel, success, reopen, drawer failed akışlarında çağrılır.
  void _resetExpectedMap() {
    _autoComplete.disarm();
    _foreign = ForeignTagResolution.empty;
    _expectedMap = const <String, CabinExpectedEpc>{};
    _environmentEpcs = const {};
    _preRssi = const {};
    _insideThreshold = null;
  }
}
