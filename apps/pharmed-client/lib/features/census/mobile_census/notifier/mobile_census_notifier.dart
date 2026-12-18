import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import '../../census.dart';

// [SWREQ-CLI-CENSUS-001] [IEC 62304 §5.5]
// Mobil kabin ilaç sayım ekranı state yönetimi.
//
// Sorumluluk:
//   - CabinVisualizerData'dan slot + atama verilerini alır
//   - Göz seçimi → hasta bilgisini çözer → reçeteleri çeker
//   - Sayım başlatma → check YOK — direkt çekmece açar
//   - RFID okundu → rfidReadEpcs'e ekle (ilaç kabinde mevcut)
//   - RFID kayboldu → rfidReadEpcs'ten çıkar (ilaç kabinden çıkarıldı)
//   - canComplete: seçili RFID'li item'ların EPC'si rfidReadEpcs'te mi?
//   - Sayım tamamlama → çekmece kapalıyken CompleteMobileCensusUseCase çağırır
//
// Alımdan farkı:
//   - CheckUseCase YOK — startCensus direkt _drawer.open() çağırır
//   - takenEpcs YOK — sadece rfidReadEpcs takip edilir (dolumla aynı mantık)
//   - canComplete: EPC'nin kaybolması değil, okunuyor olması beklenir
//
// Sınıf: Class B

final mobileCensusNotifierProvider = NotifierProvider<MobileCensusNotifier, MobileCensusState>(
  MobileCensusNotifier.new,
);

class MobileCensusNotifier extends Notifier<MobileCensusState> {
  late final MobileDrawerOrchestrator _drawer;

  GetBedAssignmentsUseCase get _getAssignments => ref.read(getBedAssignmentsUseCaseProvider);
  GetPatientPrescriptionHistoryUseCase get _getPrescriptionHistory =>
      ref.read(getPatientPrescriptionHistoryUseCaseProvider);
  GetCabinExpectedEpcsUseCase get _getCabinExpectedEpcs => ref.read(getCabinExpectedEpcsUseCaseProvider);
  CompleteMobileCensusUseCase get _completeCensus => ref.read(completeMobileCensusUseCaseProvider);
  ReportMissingStockUseCase get _reportMissingStock => ref.read(reportMissingStockUseCaseProvider);
  ReportExcessStockUseCase get _reportExcessStock => ref.read(reportExcessStockUseCaseProvider);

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
  late final _autoComplete = RfidAnomalyAutoComplete(unit: LogUnit.census);

  /// Kapanış taramasında kabine giren yabancı etiketlerin ilaca çözümü.
  /// Kayıttan sonra fazla stok bildirimi için kullanılır (#467).
  ForeignTagResolution _foreign = ForeignTagResolution.empty;

  @override
  MobileCensusState build() {
    _drawer = MobileDrawerOrchestrator(ref: ref)
      ..init(onStageChange: _onDrawerStageChange, flowName: 'mobileCensus');

    ref.onDispose(() {
      _autoComplete.disarm();
      _drawer.dispose();
    });

    return const MobileCensusUninitialized();
  }

  Future<void> init(CabinVisualizerData data) async {
    final slots = data.slots.whereType<MobileSlotVisual>().toList();
    final mobileSlots = data.mobileSlots;

    state = MobileCensusLoading(slots: slots, cabinId: data.cabinId);

    final assignmentResult = await _getAssignments.call();

    state = assignmentResult.when(
      ok: (assignments) =>
          MobileCensusIdle(slots: slots, mobileSlots: mobileSlots, assignments: assignments, cabinId: data.cabinId),
      error: (e) => MobileCensusError(
        message: e.message,
        previousState: MobileCensusIdle(
          slots: slots,
          mobileSlots: mobileSlots,
          assignments: const [],
          cabinId: data.cabinId,
        ),
      ),
    );
  }

  /// Panel'deki hasta listesinden bir hasta seçildiğinde çağrılır.
  /// İlgili göze otomatik gider — mevcut [onCellTap] akışını kullanır.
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
      state = MobileCensusIdle(slots: slots, mobileSlots: ms, assignments: assignments, cabinId: cabinId);
      return;
    }

    state = MobileCensusSlotSelected(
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
      state = MobileCensusSlotSelected(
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
      state = MobileCensusNoPatient(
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

  /// Ready state'inden hasta listesine geri döner.
  /// Slot seçimi korunur.
  void clearPatientSelection() {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    state = MobileCensusSlotSelected(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      selectedSlot: selectedSlot,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  void onDatePresetChanged(DateRangePreset preset) {
    final current = state;
    if (current is! MobileCensusReady) return;
    state = current.copyWith(datePreset: preset);
    _reloadPrescriptions();
  }

  void onStatusFilterChanged(PrescriptionMovementType? type) {
    final current = state;
    if (current is! MobileCensusReady) return;
    state = current.copyWith(statusFilter: type, clearStatusFilter: type == null);
    _reloadPrescriptions();
  }

  /// İlaç işaretle / işareti kaldır.
  void toggleItemSelection(int itemId) {
    final current = state;
    if (current is! MobileCensusReady) return;

    // RFID'li item'lar sadece okuyucu tarafından seçilir/kaldırılır.
    final item = current.prescriptionItems.firstWhereOrNull((i) => i.id == itemId);
    if (item?.rfidTag != null) {
      MedLogger.warn(
        unit: LogUnit.census,
        swreq: 'SWREQ-CLI-CENSUS-006',
        message: 'RFID etiketli ilaç için manuel seçim engellendi',
        context: {'itemId': itemId},
      );
      return;
    }

    if (item?.status != PrescriptionMovementType.purchasePending) {
      return;
    }

    final next = {...current.selectedItemIds};
    if (!next.add(itemId)) next.remove(itemId);
    state = current.copyWith(selectedItemIds: next);
  }

  Future<void> _reloadPrescriptions() async {
    final current = state;
    if (current is! MobileCensusReady) return;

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
      error: (e) => state = MobileCensusError(message: e.message, previousState: current),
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

    state = MobileCensusLoading(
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
        filters: [Filter.eq('lastMovement.detailStatusId', PrescriptionMovementType.purchasePending.id)],
      ),
    );

    result.when(
      ok: (items) {
        state = MobileCensusReady(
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
        state = MobileCensusError(
          message: e.message,
          previousState: MobileCensusNoPatient(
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

  /// Sayıma başla — check YOK, direkt çekmece aç.
  ///
  /// Önce çekmece kapalıyken kabin taranır, sonra çekmece açılır (#420).
  ///
  /// SWREQ-CLI-CENSUS-002
  Future<void> startCensus() async {
    final current = state;
    if (current is! MobileCensusReady) return;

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
  /// SWREQ-CLI-CENSUS-009
  Future<void> _scanThenOpen(MobileCensusReady ready) async {
    state = MobileCensusDrawerOpening(ready: ready.copyWith(baselineCompleted: false));

    final expectedResult = await _getCabinExpectedEpcs.call(ready.cabinId);
    String? errorMessage;
    expectedResult.when(
      ok: (value) => _expectedMap = {for (final e in value) ?e.rfidTag: e},
      error: (e) => errorMessage = e.message,
    );
    if (errorMessage != null) {
      state = MobileCensusError(message: errorMessage!, previousState: ready);
      return;
    }

    // Sahte okuyucuda kabin ve işlem etiketleri hazırlanır (gerçekte null).
    ref
        .read(mockRfidControllerProvider)
        ?.report(
          title: 'Sayım',
          move: MockRfidMove.keep,
          operationEpcs: ready.expectedEpcs,
          items: ready.prescriptionItems,
          cabinTags: _expectedMap,
        );
    final observed = await _drawer.scanClosed();
    if (state is! MobileCensusDrawerOpening) return; // tarama sırasında iptal / hata
    if (observed == null) {
      state = MobileCensusError(message: contextlessL10n().cabinOperation_error_rfidScanFailed, previousState: ready);
      return;
    }

    final pre = classifyPreOpenScan(observed: observed, cabinEpcs: _cabinEpcs, trackedEpcs: ready.expectedEpcs);
    _environmentEpcs = pre.environmentEpcs;
    _preRssi = observed;
    _insideThreshold = pre.insideThreshold;

    MedLogger.info(
      unit: LogUnit.census,
      swreq: 'SWREQ-CLI-CENSUS-009',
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
    state = MobileCensusDrawerOpening(ready: scanned);
    await _drawer.open(slots: scanned.slots, slot: scanned.selectedSlot);
  }

  /// Çekmece kapandı: kabini yeniden tarar ve açılış öncesi taramayla
  /// karşılaştırır ([reconcileClosedScan]). Olağan dışı hareket yoksa
  /// kaydeder; varsa [MobileCensusAnomaly] ile kullanıcıya sorar (#420).
  ///
  /// SWREQ-CLI-CENSUS-012
  Future<void> _scanAfterClose(MobileCensusReady ready) async {
    state = MobileCensusVerifying(ready: ready);
    _foreign = ForeignTagResolution.empty;

    final after = await _drawer.scanClosed();
    if (state is! MobileCensusVerifying) return;
    if (after == null) {
      state = MobileCensusError(
        message: contextlessL10n().cabinOperation_error_rfidScanFailed,
        previousState: MobileCensusVerifying(ready: ready),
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
      unit: LogUnit.census,
      swreq: 'SWREQ-CLI-CENSUS-012',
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
      await _saveCensus(scanned);
      return;
    }
    _foreign = await _resolveForeign(scanned, anomalies);
    if (state is! MobileCensusVerifying) return; // çözüm sırasında iptal / hata
    state = MobileCensusAnomaly(
      ready: scanned,
      anomalies: anomalies,
      foreign: _foreign,
      autoCompleteAt: _autoComplete.arm(anomalies, _completeAfterTimeout),
    );
  }

  /// Kapanış taramasına göre olağan dışı hareketler (#420).
  List<RfidAnomaly> _anomaliesOf(MobileCensusReady r) => buildRfidAnomalies(
    // Sayımda hareket beklenmez: çıkan her etiket eksik, giren her etiket fazla.
    unplannedRemoval: r.baselineLostEpcs,
    foreignTag: r.placedEpcs,
  );

  /// Kabine giren yabancı etiketleri ilaca çözer: hastanın satırları,
  /// kabinin etiket listesi, ardından servis (başka hastanın ilacı) (#467).
  Future<ForeignTagResolution> _resolveForeign(MobileCensusReady ready, List<RfidAnomaly> anomalies) {
    final foreign = {
      for (final a in anomalies)
        if (a.kind == RfidAnomalyKind.foreignTag) ...a.epcs,
    };
    return resolveForeignTagsWithLookup(
      foreign: foreign,
      items: ready.prescriptionItems,
      cabinTags: _expectedMap,
      lookup: ref.read(getPrescriptionItemByRfidTagUseCaseProvider).call,
      unit: LogUnit.census,
    );
  }

  /// Engelleyen harekette kullanıcı süre içinde düzeltmeye başlamadı
  /// (kabinden uzaklaştı): işlem bu haliyle kaydedilir, tutarsızlık
  /// bildirimleri kayıttan sonra gider (#467).
  ///
  /// SWREQ-CLI-RFID-SCAN-008
  Future<void> _completeAfterTimeout() async {
    final current = state;
    if (current is! MobileCensusAnomaly) return;
    await _saveCensus(current.ready);
  }

  /// Olağan dışı hareket → "Bu haliyle tamamla". Fiziksel duruma göre kaydeder;
  /// eksik/fazla stok bildirimleri kayıttan sonra gider (#420).
  ///
  /// SWREQ-CLI-CENSUS-012
  Future<void> completeAsIs() async {
    final current = state;
    if (current is! MobileCensusAnomaly) return;
    // Engelleyen harekette kullanıcı bilinçli olarak tamamlayamaz (#467).
    if (current.blocksCompletion) return;
    await _saveCensus(current.ready);
  }

  /// Olağan dışı hareket → "Çekmeceyi açıp düzelt". Çekmece yeniden açılır
  /// (RFID kapalı); kapanınca kabin yeniden taranır. Açılış öncesi tarama
  /// (baseline) değişmez (#420).
  ///
  /// SWREQ-CLI-CENSUS-012
  Future<void> openToFix() async {
    final current = state;
    if (current is! MobileCensusAnomaly) return;
    _autoComplete.disarm();
    state = MobileCensusDrawerOpening(ready: current.ready);
    await _drawer.reopen();
  }

  /// Hata → "Tekrar Dene": kapanış taramasını ya da kaydı yeniden dener.
  Future<void> retryComplete() async {
    final current = state;
    if (current is! MobileCensusError) return;
    switch (current.previousState) {
      case MobileCensusVerifying(:final ready):
        await _scanAfterClose(ready);
      case MobileCensusSaving(:final ready):
        await _saveCensus(ready);
      default:
        break;
    }
  }

  /// Sahte donanımda çekmecenin kapanmasını taklit eder (yalnızca test sürümü).
  void closeMockDrawer() => closeMockMobileDrawer(ref);

  /// Kabine konan yabancı etiketler için fazla stok bildirimi (#420).
  Future<void> _reportForeignTags(MobileCensusReady r, ForeignTagResolution foreign) => reportForeignTagsAsExcess(
    resolution: foreign,
    hospitalizationId: r.assignmentByCoord[r.selectedCell]?.hospitalization?.id,
    type: CabinInventoryType.census,
    reportExcess: ref.read(reportExcessStockUseCaseProvider),
    unit: LogUnit.census,
  );

  /// Backend'e göre bu kabinde olması gereken tag'ler (EXPECTED_MAP anahtarları).
  Set<String> get _cabinEpcs => _expectedMap.keys.where((e) => e.isNotEmpty).toSet();

  void addExtraStock({required Medicine medicine, required double quantity}) {
    final current = state;
    if (current is! MobileCensusReady) return;
    if (quantity <= 0) return;

    final existing = current.extraStocks.firstWhereOrNull((e) => e.medicine.id == medicine.id);
    if (existing != null) {
      // aynı ilaç → miktarı güncelle
      state = current.copyWith(
        extraStocks: current.extraStocks
            .map((e) => e.medicine.id == medicine.id ? e.copyWith(quantity: e.quantity + quantity) : e)
            .toList(),
      );
      return;
    }

    final entry = CensusExtraStock(
      localId: DateTime.now().microsecondsSinceEpoch.toString(),
      medicine: medicine,
      quantity: quantity,
    );

    state = current.copyWith(extraStocks: [...current.extraStocks, entry]);
  }

  void removeExtraStock(String localId) {
    final current = state;
    if (current is! MobileCensusReady) return;
    state = current.copyWith(extraStocks: current.extraStocks.where((e) => e.localId != localId).toList());
  }

  /// RFID'siz bir item'ı "eksik" olarak işaretler / işareti kaldırır.
  /// Servise GİTMEZ — complete anında toplu gönderilir (skill §2).
  ///
  /// SWREQ-CLI-CENSUS-007
  void toggleMissingMark(int prescriptionItemId) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;

    final marked = ready.markedMissingItemIds;
    final next = marked.contains(prescriptionItemId)
        ? (Set<int>.from(marked)..remove(prescriptionItemId))
        : {...marked, prescriptionItemId};

    state = _withReady(current, ready.copyWith(markedMissingItemIds: next));
  }

  /// Sayım kaydı + ardından bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA).
  /// Çekmece kapalıyken, kapanış taramasından sonra çağrılır (#420).
  ///
  /// Kayıt: "alım bekliyor" tüm item'lar. RFID'li item kapanış taramasında
  /// kabinde okunduysa (rfidReadEpcs) sayıldı → epc + dosePiece, okunmadıysa
  /// (eksik) sayılamadı → dosePiece 0.
  ///
  /// SWREQ-CLI-CENSUS-003
  Future<void> _saveCensus(MobileCensusReady ready) async {
    state = MobileCensusSaving(ready: ready);

    final params = ready.prescriptionItems
        .where((i) => i.id != null && i.status == PrescriptionMovementType.purchasePending)
        .map((i) {
          final epc = i.rfidTag;
          final counted = epc != null && ready.rfidReadEpcs.contains(epc);
          return MobileCensusParams(
            prescriptionDetailId: i.id!,
            dosePiece: counted ? i.dosePiece?.toDouble() : 0,
            epc: counted ? epc : null,
          );
        })
        .toList();

    final result = await _completeCensus(params);

    result.when(
      ok: (_) {
        final expectedSnapshot = Map<String, CabinExpectedEpc>.of(_expectedMap);
        unawaited(_reportAfterSave(ready, expectedSnapshot));
        unawaited(_drawer.stop());
        state = MobileCensusSuccess(ready: ready.clearedRfidState);
        _resetExpectedMap();
      },
      // Kayıt başarısız → Error; "Tekrar Dene" yalnızca kaydı yeniden dener.
      error: (e) => state = MobileCensusError(message: e.message, previousState: MobileCensusSaving(ready: ready)),
    );
  }

  /// Kayıt sonrası bildirimler: eksik/manuel fazla, ardından kabine konan
  /// yabancı etiketler için fazla stok (#420).
  Future<void> _reportAfterSave(MobileCensusReady ready, Map<String, CabinExpectedEpc> expectedMap) async {
    // Kayıttan hemen sonra sıfırlanabileceği için baştan alınır.
    final foreign = _foreign;
    await _reportUnplannedMovements(ready, expectedMap);
    await _reportForeignTags(ready, foreign);
  }

  Future<void> _reportUnplannedMovements(MobileCensusReady ready, Map<String, CabinExpectedEpc> expectedMap) async {
    // a) Otomatik eksik — missingEpcs → prescriptionItemId (EXPECTED_MAP'ten)
    // Kapanış taramasında kabinden çıkan, sayım dışı etiketler de eksiktir (#420).
    for (final epc in {...ready.missingEpcs, ...ready.unplannedMovements}) {
      // Backend kabin listesinde yoksa hastanın reçete satırlarından bulunur (#428).
      final itemId = expectedMap[epc]?.prescriptionItem?.id ?? prescriptionItemIdForTag(epc, ready.prescriptionItems);
      if (itemId == null) continue;
      final r = await _reportMissingStock(prescriptionItemId: itemId, type: CabinInventoryType.census);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.census,
          swreq: 'SWREQ-CLI-CENSUS-008',
          message: 'otomatik eksik bildirimi başarısız (retry yok)',
          context: {'itemId': itemId, 'epc': epc, 'error': r.error.message},
        );
      }
    }

    // b) Manuel eksik — markedMissingItemIds (RFID'siz item'lar)
    for (final itemId in ready.markedMissingItemIds) {
      final r = await _reportMissingStock(prescriptionItemId: itemId, type: CabinInventoryType.census);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.census,
          swreq: 'SWREQ-CLI-CENSUS-008',
          message: 'manuel eksik bildirimi başarısız (retry yok)',
          context: {'itemId': itemId, 'error': r.error.message},
        );
      }
    }

    // c) Manuel fazla — extraStocks (hospitalizationId + medicineId + quantity)
    //    Kabine konan yabancı etiketler için otomatik fazla bildirimi
    //    [_reportForeignTags] ile ayrıca gönderilir (#420).
    final hospitalizationId = _resolveHospitalizationId(ready);
    for (final extra in ready.extraStocks) {
      final r = await _reportExcessStock(
        params: ReportExcessStockParams(
          hospitalizationId: hospitalizationId,
          medicineId: extra.medicine.id,
          quantity: extra.quantity,
        ),
        type: CabinInventoryType.census,
      );
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.census,
          swreq: 'SWREQ-CLI-CENSUS-008',
          message: 'manuel fazla bildirimi başarısız (retry yok)',
          context: {'medicineId': extra.medicine.id, 'qty': extra.quantity, 'error': r.error.message},
        );
      }
    }
  }

  void _onDrawerStageChange(MobileDrawerStage? prev, MobileDrawerStage next) {
    // ── Çekmece açıldı → işlem ekranı. RFID kapalı (#420) ────────────────
    if (next is MobileDrawerOpened) {
      final current = state;
      if (current is MobileCensusDrawerOpening && current.ready.baselineCompleted) state = current.ready;
    }

    // ── Çekmece kapandı → kabini tara, olağan dışı hareketi değerlendir ──
    if (next is MobileDrawerClosed) {
      final current = state;
      if (current is MobileCensusReady && current.baselineCompleted) unawaited(_scanAfterClose(current));
    }

    // ── Çekmece donanım hatası → kurtarılamaz, FatalError ────────────────
    if (next is MobileDrawerFailed) {
      _resetExpectedMap();
      final current = state;
      final cleaned = switch (current) {
        MobileCensusReady r => r.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileCensusDrawerOpening(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileCensusSaving(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileCensusVerifying(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileCensusAnomaly(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        _ => current,
      };
      state = MobileCensusFatalError(
        failure: CabinDrawerFailure(failure: next.failure, detail: next.detail),
        previousState: cleaned,
      );
    }
  }

  void dismissError() {
    final current = state;
    final previous = switch (current) {
      MobileCensusError(:final previousState) => previousState,
      MobileCensusFatalError(:final previousState) => previousState,
      _ => null,
    };
    if (previous == null) return;

    unawaited(_drawer.stop());
    _resetExpectedMap();

    // previousState'ten gerçek Ready'yi çıkar — wrapper/NoPatient olabilir.
    final ready = previous.readyContext;
    state = ready ?? previous;
  }

  void dismissSuccess() {
    final current = state;
    if (current is! MobileCensusSuccess) return;
    state = MobileCensusIdle(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  /// Seçili gözün (hastanın) hospitalization id'si — manuel fazla stok bildirimi
  /// bu hasta bağlamında gönderilir.
  int? _resolveHospitalizationId(MobileCensusReady ready) {
    final assignment = ready.assignmentByCoord[ready.selectedCell];
    return assignment?.hospitalization?.id;
  }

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
  MobileCensusState _withReady(MobileCensusState s, MobileCensusReady ready) => switch (s) {
    MobileCensusReady _ => ready,
    MobileCensusDrawerOpening _ => MobileCensusDrawerOpening(ready: ready),
    MobileCensusSaving _ => MobileCensusSaving(ready: ready),
    MobileCensusVerifying _ => MobileCensusVerifying(ready: ready),
    MobileCensusAnomaly a => a.withReady(ready),
    _ => s,
  };
}
