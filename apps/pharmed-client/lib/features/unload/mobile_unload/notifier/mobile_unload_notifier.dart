import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import '../../unload.dart';

// [SWREQ-CLI-UNLOAD-001] [IEC 62304 §5.5]
// Mobil kabin ilaç boşaltma ekranı state yönetimi.
//
// Sorumluluk:
//   - CabinVisualizerData'dan slot + atama verilerini alır
//   - Göz seçimi → hasta bilgisini çözer → reçeteleri çeker
//   - Boşaltma başlatma → check YOK — direkt çekmece açar
//   - RFID kaybı → takenEpcs günceller (alımla aynı: kayıp = boşaltıldı)
//   - EPC geri gelirse takenEpcs'ten çıkarılır
//   - Boşaltma tamamlama → çekmece kapalıyken CompleteMobileUnloadUseCase çağırır
//
// Alımdan farkı:
//   - CheckUseCase YOK — startUnload direkt _drawer.open() çağırır
//   - Use case'e sadece prescriptionDetailId listesi gönderilir (epc/dosePiece yok)
//
// Sınıf: Class B

final mobileUnloadNotifierProvider = NotifierProvider<MobileUnloadNotifier, MobileUnloadState>(
  MobileUnloadNotifier.new,
);

class MobileUnloadNotifier extends Notifier<MobileUnloadState> {
  late final MobileDrawerOrchestrator _drawer;

  GetBedAssignmentsUseCase get _getAssignments => ref.read(getBedAssignmentsUseCaseProvider);
  GetPatientPrescriptionHistoryUseCase get _getPrescriptionHistory =>
      ref.read(getPatientPrescriptionHistoryUseCaseProvider);
  GetCabinExpectedEpcsUseCase get _getCabinExpectedEpcs => ref.read(getCabinExpectedEpcsUseCaseProvider);
  CompleteMobileUnloadUseCase get _completeUnload => ref.read(completeMobileUnloadUseCaseProvider);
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
  late final _autoComplete = RfidAnomalyAutoComplete(unit: LogUnit.unload);

  /// Kapanış taramasında kabine giren yabancı etiketlerin ilaca çözümü.
  /// Kayıttan sonra fazla stok bildirimi için kullanılır (#467).
  ForeignTagResolution _foreign = ForeignTagResolution.empty;

  @override
  MobileUnloadState build() {
    _drawer = MobileDrawerOrchestrator(ref: ref)
      ..init(onStageChange: _onDrawerStageChange, flowName: 'mobileUnload');

    ref.onDispose(() {
      _autoComplete.disarm();
      _drawer.dispose();
    });

    return const MobileUnloadUninitialized();
  }

  Future<void> init(CabinVisualizerData data) async {
    final slots = data.slots.whereType<MobileSlotVisual>().toList();
    final mobileSlots = data.mobileSlots;

    state = MobileUnloadLoading(slots: slots, cabinId: data.cabinId);

    final assignmentResult = await _getAssignments.call();

    state = assignmentResult.when(
      ok: (assignments) =>
          MobileUnloadIdle(slots: slots, mobileSlots: mobileSlots, assignments: assignments, cabinId: data.cabinId),
      error: (e) => MobileUnloadError(
        message: e.message,
        previousState: MobileUnloadIdle(
          slots: slots,
          mobileSlots: mobileSlots,
          assignments: const [],
          cabinId: data.cabinId,
        ),
      ),
    );
  }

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

  void onSlotTap(MobileSlotVisual slot) {
    final current = state;
    final slots = current.slots;
    final ms = current.mobileSlots;
    final assignments = current.assignments;
    final cabinId = current.cabinId;

    if (current.selectedSlotId == slot.slotId) {
      state = MobileUnloadIdle(slots: slots, mobileSlots: ms, assignments: assignments, cabinId: cabinId);
      return;
    }

    state = MobileUnloadSlotSelected(
      slots: slots,
      mobileSlots: ms,
      selectedSlot: slot,
      assignments: assignments,
      cabinId: cabinId,
    );
  }

  Future<void> onCellTap(MobileCellCoord coord) async {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    final slots = current.slots;
    final ms = current.mobileSlots;
    final assignments = current.assignments;
    final cabinId = current.cabinId;

    if (current.selectedCell == coord) {
      state = MobileUnloadSlotSelected(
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
      state = MobileUnloadNoPatient(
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

  void clearPatientSelection() {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    state = MobileUnloadSlotSelected(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      selectedSlot: selectedSlot,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  void onDatePresetChanged(DateRangePreset preset) {
    final current = state;
    if (current is! MobileUnloadReady) return;
    state = current.copyWith(datePreset: preset);
    _reloadPrescriptions();
  }

  void onStatusFilterChanged(PrescriptionMovementType? type) {
    final current = state;
    if (current is! MobileUnloadReady) return;
    state = current.copyWith(statusFilter: type, clearStatusFilter: type == null);
    _reloadPrescriptions();
  }

  void toggleItemSelection(int itemId) {
    final current = state;
    if (current is! MobileUnloadReady) return;

    final item = current.prescriptionItems.firstWhereOrNull((i) => i.id == itemId);
    if (item == null || !(item.status?.canUnload ?? false)) return;

    final next = {...current.selectedItemIds};
    if (!next.add(itemId)) next.remove(itemId);
    state = current.copyWith(selectedItemIds: next);
  }

  Future<void> _reloadPrescriptions() async {
    final current = state;
    if (current is! MobileUnloadReady) return;

    final result = await _getPrescriptionHistory.call(
      current.patient.id!,
      params: PagedQueryParamsBuilder.fromPreset(
        preset: current.datePreset,
        filters: [if (current.statusFilter != null) Filter.eq('lastMovement.detailStatusId', current.statusFilter!.id)],
      ),
    );

    result.when(
      ok: (items) => state = current.copyWith(
        prescriptionItems: items,
        selectedItemIds: {}, // filtre değişince seçimi sıfırla
      ),
      error: (e) => state = MobileUnloadError(message: e.message, previousState: current),
    );
  }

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

    state = MobileUnloadLoading(
      slots: slots,
      cabinId: cabinId,
      selectedSlot: selectedSlot,
      mobileSlots: mobileSlots,
      assignments: assignments,
    );

    final result = await _getPrescriptionHistory(
      patient!.id!,
      params: PagedQueryParamsBuilder.fromPreset(
        preset: DateRangePreset.today,
        filters: [Filter.eq('lastMovement.detailStatusId', PrescriptionMovementType.purchasePending.id)],
      ),
    );

    result.when(
      ok: (items) {
        state = MobileUnloadReady(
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
        state = MobileUnloadError(
          message: e.message,
          previousState: MobileUnloadNoPatient(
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

  /// Boşaltmaya başla — check YOK, direkt çekmece aç.
  ///
  /// SWREQ-CLI-UNLOAD-002
  Future<void> startUnload() async {
    final current = state;
    if (current is! MobileUnloadReady) return;

    // Önceki işlemden kalan RFID kümeleri temizlenir; her işlem kendi
    // baseline'ı ile başlar (#412).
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
  /// SWREQ-CLI-UNLOAD-009
  Future<void> _scanThenOpen(MobileUnloadReady ready) async {
    state = MobileUnloadDrawerOpening(ready: ready.copyWith(baselineCompleted: false));

    final expectedResult = await _getCabinExpectedEpcs.call(ready.cabinId);
    String? errorMessage;
    expectedResult.when(
      ok: (value) => _expectedMap = {for (final e in value) ?e.rfidTag: e},
      error: (e) => errorMessage = e.message,
    );
    if (errorMessage != null) {
      state = MobileUnloadError(message: errorMessage!, previousState: ready);
      return;
    }

    // Sahte okuyucuda kabin ve işlem etiketleri hazırlanır (gerçekte null).
    ref
        .read(mockRfidControllerProvider)
        ?.report(
          title: 'Boşaltma',
          move: MockRfidMove.remove,
          operationEpcs: ready.expectedEpcs,
          items: ready.prescriptionItems,
          cabinTags: _expectedMap,
        );
    final observed = await _drawer.scanClosed();
    if (state is! MobileUnloadDrawerOpening) return; // tarama sırasında iptal / hata
    if (observed == null) {
      state = MobileUnloadError(message: contextlessL10n().cabinOperation_error_rfidScanFailed, previousState: ready);
      return;
    }

    final pre = classifyPreOpenScan(observed: observed, cabinEpcs: _cabinEpcs, trackedEpcs: ready.expectedEpcs);
    _environmentEpcs = pre.environmentEpcs;
    _preRssi = observed;
    _insideThreshold = pre.insideThreshold;

    MedLogger.info(
      unit: LogUnit.unload,
      swreq: 'SWREQ-CLI-UNLOAD-009',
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
    state = MobileUnloadDrawerOpening(ready: scanned);
    await _drawer.open(slots: scanned.slots, slot: scanned.selectedSlot);
  }

  /// Çekmece kapandı: kabini yeniden tarar ve açılış öncesi taramayla
  /// karşılaştırır ([reconcileClosedScan]). Olağan dışı hareket yoksa
  /// kaydeder; varsa [MobileUnloadAnomaly] ile kullanıcıya sorar (#420).
  ///
  /// SWREQ-CLI-UNLOAD-012
  Future<void> _scanAfterClose(MobileUnloadReady ready) async {
    state = MobileUnloadVerifying(ready: ready);
    _foreign = ForeignTagResolution.empty;

    final after = await _drawer.scanClosed();
    if (state is! MobileUnloadVerifying) return;
    if (after == null) {
      state = MobileUnloadError(
        message: contextlessL10n().cabinOperation_error_rfidScanFailed,
        previousState: MobileUnloadVerifying(ready: ready),
      );
      return;
    }

    final result = reconcileClosedScan(
      baselineEpcs: ready.baselineEpcs,
      environmentEpcs: _environmentEpcs,
      before: _preRssi,
      after: after,
      insideThreshold: _insideThreshold,
    );
    final scanned = ready.copyWith(
      baselineEpcs: result.baselineEpcs,
      baselineLostEpcs: result.baselineLostEpcs,
      placedEpcs: result.placedEpcs,
    );
    final anomalies = _anomaliesOf(scanned);

    MedLogger.info(
      unit: LogUnit.unload,
      swreq: 'SWREQ-CLI-UNLOAD-012',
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
      await _saveUnload(scanned);
      return;
    }
    _foreign = await _resolveForeign(scanned, anomalies);
    if (state is! MobileUnloadVerifying) return; // çözüm sırasında iptal / hata
    state = MobileUnloadAnomaly(
      ready: scanned,
      anomalies: anomalies,
      foreign: _foreign,
      autoCompleteAt: _autoComplete.arm(anomalies, _completeAfterTimeout),
    );
  }

  /// Kapanış taramasına göre olağan dışı hareketler (#420).
  List<RfidAnomaly> _anomaliesOf(MobileUnloadReady r) => buildRfidAnomalies(
    // Boşaltmada hastanın ilaçlarından hangilerinin çıkarılacağı kullanıcıya
    // bağlıdır; çıkarılmayan ilaç olağan dışı değildir.
    unplannedRemoval: r.unplannedMovements,
    foreignTag: r.placedEpcs,
  );

  /// Kabine giren yabancı etiketleri ilaca çözer: hastanın satırları,
  /// kabinin etiket listesi, ardından servis (başka hastanın ilacı) (#467).
  Future<ForeignTagResolution> _resolveForeign(MobileUnloadReady ready, List<RfidAnomaly> anomalies) {
    final foreign = {
      for (final a in anomalies)
        if (a.kind == RfidAnomalyKind.foreignTag) ...a.epcs,
    };
    return resolveForeignTagsWithLookup(
      foreign: foreign,
      items: ready.prescriptionItems,
      cabinTags: _expectedMap,
      lookup: ref.read(getPrescriptionItemByRfidTagUseCaseProvider).call,
      unit: LogUnit.unload,
    );
  }

  /// Engelleyen harekette kullanıcı süre içinde düzeltmeye başlamadı
  /// (kabinden uzaklaştı): işlem bu haliyle kaydedilir, tutarsızlık
  /// bildirimleri kayıttan sonra gider (#467).
  ///
  /// SWREQ-CLI-RFID-SCAN-008
  Future<void> _completeAfterTimeout() async {
    final current = state;
    if (current is! MobileUnloadAnomaly) return;
    await _saveUnload(current.ready);
  }

  /// Olağan dışı hareket → "Bu haliyle tamamla". Fiziksel duruma göre kaydeder;
  /// eksik/fazla stok bildirimleri kayıttan sonra gider (#420).
  ///
  /// SWREQ-CLI-UNLOAD-012
  Future<void> completeAsIs() async {
    final current = state;
    if (current is! MobileUnloadAnomaly) return;
    // Engelleyen harekette kullanıcı bilinçli olarak tamamlayamaz (#467).
    if (current.blocksCompletion) return;
    await _saveUnload(current.ready);
  }

  /// Olağan dışı hareket → "Çekmeceyi açıp düzelt". Çekmece yeniden açılır
  /// (RFID kapalı); kapanınca kabin yeniden taranır. Açılış öncesi tarama
  /// (baseline) değişmez (#420).
  ///
  /// SWREQ-CLI-UNLOAD-012
  Future<void> openToFix() async {
    final current = state;
    if (current is! MobileUnloadAnomaly) return;
    _autoComplete.disarm();
    state = MobileUnloadDrawerOpening(ready: current.ready);
    await _drawer.reopen();
  }

  /// Hata → "Tekrar Dene": kapanış taramasını ya da kaydı yeniden dener.
  Future<void> retryComplete() async {
    final current = state;
    if (current is! MobileUnloadError) return;
    switch (current.previousState) {
      case MobileUnloadVerifying(:final ready):
        await _scanAfterClose(ready);
      case MobileUnloadSaving(:final ready):
        await _saveUnload(ready);
      default:
        break;
    }
  }

  /// Sahte donanımda çekmecenin kapanmasını taklit eder (yalnızca test sürümü).
  void closeMockDrawer() => closeMockMobileDrawer(ref);

  /// Kabine konan yabancı etiketler için fazla stok bildirimi (#420).
  Future<void> _reportForeignTags(MobileUnloadReady r, ForeignTagResolution foreign) => reportForeignTagsAsExcess(
    resolution: foreign,
    hospitalizationId: r.assignmentByCoord[r.selectedCell]?.hospitalization?.id,
    type: CabinInventoryType.unload,
    reportExcess: ref.read(reportExcessStockUseCaseProvider),
    unit: LogUnit.unload,
  );

  /// Backend'e göre bu kabinde olması gereken tag'ler (EXPECTED_MAP anahtarları).
  Set<String> get _cabinEpcs => _expectedMap.keys.where((e) => e.isNotEmpty).toSet();

  /// Checkbox — RFID'siz item'ı boşaltmaya dahil et / çıkar.
  /// Default dahildir; kapatılınca hariç tutulur. Dahil edilince eksik işareti kalkar.
  /// SWREQ-CLI-UNLOAD-007
  void toggleUnloadInclude(int itemId) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;

    final excluded = ready.unloadExcludedItemIds;
    final wasExcluded = excluded.contains(itemId);
    // wasExcluded ise şimdi dahil ediyoruz (setten çıkar), değilse hariç tut (sete ekle).
    final nextExcluded = wasExcluded ? (Set<int>.from(excluded)..remove(itemId)) : {...excluded, itemId};

    // Boşaltmaya dahil edildiyse (wasExcluded==true) eksik işaretini kaldır.
    final nextMissing = wasExcluded
        ? (Set<int>.from(ready.markedMissingItemIds)..remove(itemId))
        : ready.markedMissingItemIds;

    state = _withReady(current, ready.copyWith(unloadExcludedItemIds: nextExcluded, markedMissingItemIds: nextMissing));
  }

  /// Toggle — RFID'siz item'ı eksik işaretle / kaldır.
  /// Eksik işaretlenince boşaltmadan çıkar (ikisi bir arada olamaz).
  /// SWREQ-CLI-UNLOAD-007
  void toggleMarkMissing(int itemId) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;

    final marked = ready.markedMissingItemIds;
    final wasMarked = marked.contains(itemId);
    final nextMissing = wasMarked ? (Set<int>.from(marked)..remove(itemId)) : {...marked, itemId};

    // Eksik işaretlendiyse (yeni marked) boşaltmadan çıkar → hariç tut.
    final nextExcluded = wasMarked ? ready.unloadExcludedItemIds : {...ready.unloadExcludedItemIds, itemId};

    state = _withReady(current, ready.copyWith(unloadExcludedItemIds: nextExcluded, markedMissingItemIds: nextMissing));
  }

  /// Boşaltma kaydı + ardından bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA).
  /// Çekmece kapalıyken, kapanış taramasından sonra çağrılır (#420).
  ///
  /// Boşaltılan = (RFID'li, kapanış taramasında kabinden çıkmış: takenEpcs)
  /// + (RFID'siz, eksik İŞARETLENMEYEN). notFound ve manuel eksikler dışlanır.
  ///
  /// SWREQ-CLI-UNLOAD-003
  Future<void> _saveUnload(MobileUnloadReady ready) async {
    state = MobileUnloadSaving(ready: ready);

    final params = ready.prescriptionItems
        .where((i) => i.id != null && i.status == PrescriptionMovementType.purchasePending)
        .where((i) {
          final epc = i.rfidTag;
          if (epc != null) return ready.takenEpcs.contains(epc);
          return ready.isUnloadIncluded(i.id!);
        })
        .map((i) => MobileUnloadParams(prescriptionDetailId: i.id!))
        .toList();

    final result = await _completeUnload(params);

    result.when(
      ok: (_) {
        final expectedSnapshot = Map<String, CabinExpectedEpc>.of(_expectedMap);
        unawaited(_reportAfterSave(ready, expectedSnapshot));
        unawaited(_drawer.stop());
        state = MobileUnloadSuccess(
          slots: ready.slots,
          mobileSlots: ready.mobileSlots,
          selectedSlot: ready.selectedSlot,
          assignments: ready.assignments,
          cabinId: ready.cabinId,
          message: '',
          ready: ready.clearedRfidState,
        );
        _resetExpectedMap();
      },
      // Kayıt başarısız → Error; "Tekrar Dene" yalnızca kaydı yeniden dener.
      error: (e) => state = MobileUnloadError(message: e.message, previousState: MobileUnloadSaving(ready: ready)),
    );
  }

  /// Kayıt sonrası bildirimler: eksik, ardından kabine konan yabancı etiketler
  /// için fazla stok (#420).
  Future<void> _reportAfterSave(MobileUnloadReady ready, Map<String, CabinExpectedEpc> expectedMap) async {
    // Kayıttan hemen sonra sıfırlanabileceği için baştan alınır.
    final foreign = _foreign;
    await _reportUnplannedMovements(ready, expectedMap);
    await _reportForeignTags(ready, foreign);
  }

  /// Plan-dışı hareketleri bildirir (fire-and-forget, complete sonrası).
  /// Her UNPLANNED EPC için EXPECTED_MAP'ten materialId/itemId çözülür.
  /// Hata kullanıcıyı durdurmaz — kayıt zaten başarılı (skill §7).
  ///
  /// SWREQ-CLI-UNLOAD-008
  Future<void> _reportUnplannedMovements(MobileUnloadReady ready, Map<String, CabinExpectedEpc> expectedMap) async {
    // a) Otomatik eksik — missingEpcs → prescriptionItemId (EXPECTED_MAP'ten)
    // Kabinde bulunamayan (notFound) ve işlem dışı çıkarılan (unplanned)
    // etiketler eksiktir. Boşaltılan (taken) ilaçlar eksik DEĞİLDİR (#420).
    for (final epc in {...ready.notFoundEpcs, ...ready.unplannedMovements}) {
      // Backend kabin listesinde yoksa hastanın reçete satırlarından bulunur (#428).
      final itemId = expectedMap[epc]?.prescriptionItem?.id ?? prescriptionItemIdForTag(epc, ready.prescriptionItems);
      if (itemId == null) continue;
      final r = await _reportMissingStock(prescriptionItemId: itemId, type: CabinInventoryType.unload);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.unload,
          swreq: 'SWREQ-CLI-UNLOAD-008',
          message: 'otomatik eksik bildirimi başarısız (retry yok)',
          context: {'itemId': itemId, 'epc': epc, 'error': r.error.message},
        );
      }
    }

    // b) Manuel eksik — markedMissingItemIds (RFID'siz item'lar)
    for (final itemId in ready.markedMissingItemIds) {
      final r = await _reportMissingStock(prescriptionItemId: itemId, type: CabinInventoryType.unload);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.unload,
          swreq: 'SWREQ-CLI-UNLOAD-008',
          message: 'manuel eksik bildirimi başarısız (retry yok)',
          context: {'itemId': itemId, 'error': r.error.message},
        );
      }
    }

  }

  void _onDrawerStageChange(MobileDrawerStage? prev, MobileDrawerStage next) {
    // ── Çekmece açıldı → işlem ekranı. RFID kapalı (#420) ────────────────
    if (next is MobileDrawerOpened) {
      final current = state;
      if (current is MobileUnloadDrawerOpening && current.ready.baselineCompleted) state = current.ready;
    }

    // ── Çekmece kapandı → kabini tara, olağan dışı hareketi değerlendir ──
    if (next is MobileDrawerClosed) {
      final current = state;
      if (current is MobileUnloadReady && current.baselineCompleted) unawaited(_scanAfterClose(current));
    }

    // ── Çekmece donanım hatası → kurtarılamaz, FatalError ────────────────
    if (next is MobileDrawerFailed) {
      _resetExpectedMap();
      final current = state;
      final cleaned = switch (current) {
        MobileUnloadReady r => r.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileUnloadDrawerOpening(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileUnloadSaving(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileUnloadVerifying(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileUnloadAnomaly(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        _ => current,
      };
      state = MobileUnloadFatalError(
        failure: CabinDrawerFailure(failure: next.failure, detail: next.detail),
        previousState: cleaned,
      );
    }
  }

  void dismissError() {
    final current = state;
    final previous = switch (current) {
      MobileUnloadError(:final previousState) => previousState,
      MobileUnloadFatalError(:final previousState) => previousState,
      _ => null,
    };
    if (previous == null) return;

    unawaited(_drawer.stop());
    _resetExpectedMap();

    // previousState'ten gerçek Ready'yi çıkar — wrapper/NoPatient olabilir.
    final ready = current.readyContext;
    state = ready ?? previous;
  }

  void dismissSuccess() {
    final current = state;
    if (current is! MobileUnloadSuccess) return;
    state = MobileUnloadIdle(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  /// Baseline'ın yan ürünü olan EXPECTED_MAP'i boşaltır.
  void _resetExpectedMap() {
    _autoComplete.disarm();
    _foreign = ForeignTagResolution.empty;
    _expectedMap = const <String, CabinExpectedEpc>{};
    _environmentEpcs = const {};
    _preRssi = const {};
    _insideThreshold = null;
  }

  /// Sarmalayıcı state'in [ready] alanını günceller (ör. RFID'siz ilaç için
  /// manuel işaretleme); sarmalanmamış Ready'i doğrudan döner. Diğer
  /// state'ler değişmeden döner.
  MobileUnloadState _withReady(MobileUnloadState s, MobileUnloadReady ready) => switch (s) {
    MobileUnloadReady _ => ready,
    MobileUnloadDrawerOpening _ => MobileUnloadDrawerOpening(ready: ready),
    MobileUnloadSaving _ => MobileUnloadSaving(ready: ready),
    MobileUnloadVerifying _ => MobileUnloadVerifying(ready: ready),
    MobileUnloadAnomaly a => a.withReady(ready),
    _ => s,
  };
}
