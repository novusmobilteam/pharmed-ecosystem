import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import '../../intake.dart';

// [SWREQ-CLI-INTAKE-001] [IEC 62304 §5.5]
// Mobil kabin ilaç alım ekranı state yönetimi.
//
// Sorumluluk:
//   - CabinVisualizerData'dan slot + atama verilerini alır
//   - Göz seçimi → hasta bilgisini çözer → reçeteleri çeker
//   - Alım başlatma → CheckMobileIntakeUseCase ile backend validasyon → çekmece açar
//   - RFID kaybı → takenEpcs günceller (dolumun tersi: kayıp = alındı)
//   - Alım tamamlama → çekmece kapalıyken CompleteMobileIntakeUseCase çağırır
//
// Dolumdan farkı:
//   - startIntake öncesi CheckMobileIntakeUseCase çalışır
//   - rfidReadEpcs yerine takenEpcs takip edilir (EPC kaybolunca alındı sayılır)
//   - EPC geri gelirse takenEpcs'ten çıkarılır (ilaç geri konuldu)
//   - canComplete: seçili RFID'li item'ların EPC'si takenEpcs'te olmalı
//
// Sınıf: Class B

final mobileIntakeNotifierProvider = NotifierProvider<MobileIntakeNotifier, MobileIntakeState>(
  MobileIntakeNotifier.new,
);

class MobileIntakeNotifier extends Notifier<MobileIntakeState> {
  late final MobileDrawerOrchestrator _drawer;

  GetBedAssignmentsUseCase get _getAssignments => ref.read(getBedAssignmentsUseCaseProvider);
  GetPatientPrescriptionHistoryUseCase get _getPrescriptionHistory =>
      ref.read(getPatientPrescriptionHistoryUseCaseProvider);
  GetCabinExpectedEpcsUseCase get _getCabinExpectedEpcs => ref.read(getCabinExpectedEpcsUseCaseProvider);
  CheckMobileIntakeUseCase get _checkIntake => ref.read(checkMobileIntakeUseCaseProvider);
  CompleteMobileIntakeUseCase get _completeIntake => ref.read(completeMobileIntakeUseCaseProvider);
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
  late final _autoComplete = RfidAnomalyAutoComplete(unit: LogUnit.intake);

  /// Kapanış taramasında kabine giren yabancı etiketlerin ilaca çözümü.
  /// Kayıttan sonra fazla stok bildirimi için kullanılır (#467).
  ForeignTagResolution _foreign = ForeignTagResolution.empty;

  @override
  MobileIntakeState build() {
    _drawer = MobileDrawerOrchestrator(ref: ref)
      ..init(onStageChange: _onDrawerStageChange, flowName: 'mobileIntake');

    ref.onDispose(() {
      _autoComplete.disarm();
      _drawer.dispose();
    });

    return const MobileIntakeUninitialized();
  }

  Future<void> init(CabinVisualizerData data) async {
    final slots = data.slots.whereType<MobileSlotVisual>().toList();
    final mobileSlots = data.mobileSlots;

    state = MobileIntakeLoading(slots: slots, cabinId: data.cabinId);

    final assignmentResult = await _getAssignments.call();

    state = assignmentResult.when(
      ok: (assignments) =>
          MobileIntakeIdle(slots: slots, mobileSlots: mobileSlots, assignments: assignments, cabinId: data.cabinId),
      error: (e) => MobileIntakeError(
        message: e.message,
        previousState: MobileIntakeIdle(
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
      state = MobileIntakeIdle(slots: slots, mobileSlots: ms, assignments: assignments, cabinId: cabinId);
      return;
    }

    state = MobileIntakeSlotSelected(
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
      state = MobileIntakeSlotSelected(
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
      state = MobileIntakeNoPatient(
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
  /// Slot seçimi korunur.
  void clearPatientSelection() {
    final current = state;
    final selectedSlot = current.selectedSlot;
    if (selectedSlot == null) return;

    state = MobileIntakeSlotSelected(
      slots: current.slots,
      mobileSlots: current.mobileSlots,
      selectedSlot: selectedSlot,
      assignments: current.assignments,
      cabinId: current.cabinId,
    );
  }

  void onDatePresetChanged(DateRangePreset preset) {
    final current = state;
    if (current is! MobileIntakeReady) return;
    state = current.copyWith(datePreset: preset);
    _reloadPrescriptions();
  }

  void onStatusFilterChanged(PrescriptionMovementType? type) {
    final current = state;
    if (current is! MobileIntakeReady) return;
    state = current.copyWith(statusFilter: type, clearStatusFilter: type == null);
    _reloadPrescriptions();
  }

  /// İlaç işaretle / işareti kaldır.
  void toggleItemSelection(int itemId) {
    final current = state;
    if (current is! MobileIntakeReady) return;

    final item = current.prescriptionItems.firstWhereOrNull((i) => i.id == itemId);
    if (item == null || !(item.status?.canPurchase ?? false)) return;

    final next = {...current.selectedItemIds};
    if (!next.add(itemId)) next.remove(itemId);
    state = current.copyWith(selectedItemIds: next);
  }

  Future<void> _reloadPrescriptions() async {
    final current = state;
    if (current is! MobileIntakeReady) return;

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
      error: (e) => state = MobileIntakeError(message: e.message, previousState: current),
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

    state = MobileIntakeLoading(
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
        state = MobileIntakeReady(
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
          selectedItemIds: {},
        );
      },
      error: (e) {
        state = MobileIntakeError(
          message: e.message,
          previousState: MobileIntakeNoPatient(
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

  /// Alıma başla — önce backend check, sonra çekmece aç.
  ///
  /// [CheckMobileIntakeUseCase] hata dönerse çekmece açılmaz.
  /// Check geçerse önce çekmece kapalıyken kabin taranır, sonra çekmece açılır (#420).
  ///
  /// SWREQ-CLI-INTAKE-002
  Future<void> startIntake() async {
    final current = state;
    if (current is! MobileIntakeReady) return;
    if (current.selectedItemIds.isEmpty) return;

    // Check sırasında UI kilitlenir (isStarting: state is MobileIntakeCheckInProgress)
    state = MobileIntakeCheckInProgress(ready: current);

    // Check için EPC gönderilmez (yalnızca işlem yapılabilir mi kontrolü)
    final params = current.prescriptionItems
        .where((i) => i.id != null && current.selectedItemIds.contains(i.id))
        .map((i) => MobileIntakeParams(prescriptionDetailId: i.id!, dosePiece: i.dosePiece?.toDouble(), epc: i.rfidTag))
        .toList();

    final checkResult = await _checkIntake(params);

    if (checkResult is Error) {
      state = MobileIntakeError(message: checkResult.error.message, previousState: current);
      return;
    }

    // Kontrol geçti → dialog dolumdaki gibi HEMEN açılır ("Çekmece açılıyor").
    // Önceden CheckInProgress'te kalıyor, dialog ancak çekmece çekilip RFID
    // bağlandıktan sonra açılıyordu; çekmece çekilmezse hiç açılmıyordu.
    // Önceki işlemden kalan RFID kümeleri burada sıfırlanır.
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
  /// SWREQ-CLI-INTAKE-009
  Future<void> _scanThenOpen(MobileIntakeReady ready) async {
    state = MobileIntakeDrawerOpening(ready: ready.copyWith(baselineCompleted: false));

    final expectedResult = await _getCabinExpectedEpcs.call(ready.cabinId);
    String? errorMessage;
    expectedResult.when(
      ok: (value) => _expectedMap = {for (final e in value) ?e.rfidTag: e},
      error: (e) => errorMessage = e.message,
    );
    if (errorMessage != null) {
      state = MobileIntakeError(message: errorMessage!, previousState: ready);
      return;
    }

    // Sahte okuyucuda kabin ve işlem etiketleri hazırlanır (gerçekte null).
    ref
        .read(mockRfidControllerProvider)
        ?.report(
          title: 'Alım',
          move: MockRfidMove.remove,
          operationEpcs: ready.expectedEpcs,
          items: ready.prescriptionItems,
          cabinTags: _expectedMap,
        );
    final observed = await _drawer.scanClosed();
    if (state is! MobileIntakeDrawerOpening) return; // tarama sırasında iptal / hata
    if (observed == null) {
      state = MobileIntakeError(message: contextlessL10n().cabinOperation_error_rfidScanFailed, previousState: ready);
      return;
    }

    final pre = classifyPreOpenScan(observed: observed, cabinEpcs: _cabinEpcs, trackedEpcs: ready.expectedEpcs);
    _environmentEpcs = pre.environmentEpcs;
    _preRssi = observed;
    _insideThreshold = pre.insideThreshold;

    MedLogger.info(
      unit: LogUnit.intake,
      swreq: 'SWREQ-CLI-INTAKE-009',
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
    state = MobileIntakeDrawerOpening(ready: scanned);
    await _drawer.open(slots: scanned.slots, slot: scanned.selectedSlot);
  }

  /// Çekmece kapandı: kabini yeniden tarar ve açılış öncesi taramayla
  /// karşılaştırır ([reconcileClosedScan]). Olağan dışı hareket yoksa
  /// kaydeder; varsa [MobileIntakeAnomaly] ile kullanıcıya sorar (#420).
  ///
  /// SWREQ-CLI-INTAKE-012
  Future<void> _scanAfterClose(MobileIntakeReady ready) async {
    state = MobileIntakeVerifying(ready: ready);
    _foreign = ForeignTagResolution.empty;

    final after = await _drawer.scanClosed();
    if (state is! MobileIntakeVerifying) return;
    if (after == null) {
      state = MobileIntakeError(
        message: contextlessL10n().cabinOperation_error_rfidScanFailed,
        previousState: MobileIntakeVerifying(ready: ready),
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
      unit: LogUnit.intake,
      swreq: 'SWREQ-CLI-INTAKE-012',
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
      await _saveIntake(scanned);
      return;
    }
    _foreign = await _resolveForeign(scanned, anomalies);
    if (state is! MobileIntakeVerifying) return; // çözüm sırasında iptal / hata
    state = MobileIntakeAnomaly(
      ready: scanned,
      anomalies: anomalies,
      foreign: _foreign,
      autoCompleteAt: _autoComplete.arm(anomalies, _completeAfterTimeout),
    );
  }

  /// Kapanış taramasına göre olağan dışı hareketler (#420).
  List<RfidAnomaly> _anomaliesOf(MobileIntakeReady r) => buildRfidAnomalies(
    // Alınacağı taahhüt edilen ama kabinde kalan ilaç — kayda girmez, bildirim yok.
    notRemoved: r.expectedEpcs.intersection(r.baselineEpcs).difference(r.baselineLostEpcs),
    unplannedRemoval: r.unplannedMovements,
    foreignTag: r.placedEpcs,
  );

  /// Kabine giren yabancı etiketleri ilaca çözer: hastanın satırları,
  /// kabinin etiket listesi, ardından servis (başka hastanın ilacı) (#467).
  Future<ForeignTagResolution> _resolveForeign(MobileIntakeReady ready, List<RfidAnomaly> anomalies) {
    final foreign = {
      for (final a in anomalies)
        if (a.kind == RfidAnomalyKind.foreignTag) ...a.epcs,
    };
    return resolveForeignTagsWithLookup(
      foreign: foreign,
      items: ready.prescriptionItems,
      cabinTags: _expectedMap,
      lookup: ref.read(getPrescriptionItemByRfidTagUseCaseProvider).call,
      unit: LogUnit.intake,
    );
  }

  /// Engelleyen harekette kullanıcı süre içinde düzeltmeye başlamadı
  /// (kabinden uzaklaştı): işlem bu haliyle kaydedilir, tutarsızlık
  /// bildirimleri kayıttan sonra gider (#467).
  ///
  /// SWREQ-CLI-RFID-SCAN-008
  Future<void> _completeAfterTimeout() async {
    final current = state;
    if (current is! MobileIntakeAnomaly) return;
    await _saveIntake(current.ready);
  }

  /// Olağan dışı hareket → "Bu haliyle tamamla". Fiziksel duruma göre kaydeder;
  /// eksik/fazla stok bildirimleri kayıttan sonra gider (#420).
  ///
  /// SWREQ-CLI-INTAKE-012
  Future<void> completeAsIs() async {
    final current = state;
    if (current is! MobileIntakeAnomaly) return;
    // Engelleyen harekette kullanıcı bilinçli olarak tamamlayamaz (#467).
    if (current.blocksCompletion) return;
    await _saveIntake(current.ready);
  }

  /// Olağan dışı hareket → "Çekmeceyi açıp düzelt". Çekmece yeniden açılır
  /// (RFID kapalı); kapanınca kabin yeniden taranır. Açılış öncesi tarama
  /// (baseline) değişmez (#420).
  ///
  /// SWREQ-CLI-INTAKE-012
  Future<void> openToFix() async {
    final current = state;
    if (current is! MobileIntakeAnomaly) return;
    _autoComplete.disarm();
    state = MobileIntakeDrawerOpening(ready: current.ready);
    await _drawer.reopen();
  }

  /// Hata → "Tekrar Dene": kapanış taramasını ya da kaydı yeniden dener.
  Future<void> retryComplete() async {
    final current = state;
    if (current is! MobileIntakeError) return;
    switch (current.previousState) {
      case MobileIntakeVerifying(:final ready):
        await _scanAfterClose(ready);
      case MobileIntakeSaving(:final ready):
        await _saveIntake(ready);
      default:
        break;
    }
  }

  /// Sahte donanımda çekmecenin kapanmasını taklit eder (yalnızca test sürümü).
  void closeMockDrawer() => closeMockMobileDrawer(ref);

  /// Kabine konan yabancı etiketler için fazla stok bildirimi (#420).
  Future<void> _reportForeignTags(MobileIntakeReady r, ForeignTagResolution foreign) => reportForeignTagsAsExcess(
    resolution: foreign,
    hospitalizationId: r.assignmentByCoord[r.selectedCell]?.hospitalization?.id,
    type: CabinInventoryType.intake,
    reportExcess: ref.read(reportExcessStockUseCaseProvider),
    unit: LogUnit.intake,
  );

  /// Backend'e göre bu kabinde olması gereken tag'ler (EXPECTED_MAP anahtarları).
  Set<String> get _cabinEpcs => _expectedMap.keys.where((e) => e.isNotEmpty).toSet();

  /// Alım kaydı + ardından bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA).
  /// Çekmece kapalıyken, kapanış taramasından sonra çağrılır.
  ///
  /// Kayıt payload'ı: yalnızca ALINDIĞI kesinleşen item'lar.
  ///   - RFID'li + taken            → kayda girer
  ///   - RFID'li + notFound         → GİRMEZ (kabinde yoktu, eksik bildirilir)
  ///   - RFID'li + doğrulanamadı    → GİRMEZ (bildirim de yok)
  ///   - RFID'siz                   → girer (eksikse kullanıcı manuel bildirir)
  ///
  /// SWREQ-CLI-INTAKE-003
  Future<void> _saveIntake(MobileIntakeReady ready) async {
    state = MobileIntakeSaving(ready: ready);

    final params = ready.prescriptionItems
        .where((i) {
          if (i.id == null || !ready.selectedItemIds.contains(i.id)) return false;
          final isRfid = i.medicine is Drug && (i.medicine as Drug).isRfidEnable && i.rfidTag != null;
          if (isRfid) return ready.takenEpcs.contains(i.rfidTag);
          return true;
        })
        .map((i) => MobileIntakeParams(prescriptionDetailId: i.id!, dosePiece: i.dosePiece?.toDouble(), epc: i.rfidTag))
        .toList();

    // Alınan hiçbir şey yoksa kayıt atlanır; eksik bildirimleri yine gider.
    if (params.isEmpty) {
      unawaited(_reportAfterSave(ready));
      state = MobileIntakeSuccess(ready: ready);
      return;
    }

    final result = await _completeIntake.call(params);

    result.when(
      ok: (_) {
        unawaited(_reportAfterSave(ready));
        state = MobileIntakeSuccess(ready: ready);
      },
      // Kayıt başarısız → Error; "Tekrar Dene" yalnızca kaydı yeniden dener.
      error: (e) => state = MobileIntakeError(message: e.message, previousState: MobileIntakeSaving(ready: ready)),
    );
  }

  /// Kayıt sonrası bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA): eksik stok,
  /// ardından kabine konan yabancı etiketler için fazla stok (#420).
  Future<void> _reportAfterSave(MobileIntakeReady ready) async {
    // Kayıttan hemen sonra sıfırlanabileceği için baştan alınır.
    final foreign = _foreign;
    await _reportUnplannedMovements(ready);
    await _reportForeignTags(ready, foreign);
  }

  /// RFID'siz bir item'ı "eksik" işaretler / kaldırır.
  /// Servise anında gitmez; çekmece fiziksel kapandığında topluca eksik stok
  /// bildirimine dönüşür ve complete params'ından dışlanır.
  ///
  /// SWREQ-CLI-INTAKE-007
  void toggleMarkMissing(int itemId) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;

    final marked = ready.markedMissingItemIds;
    final next = marked.contains(itemId) ? (Set<int>.from(marked)..remove(itemId)) : {...marked, itemId};

    state = _withReady(current, ready.copyWith(markedMissingItemIds: next));
  }

  /// Plan dışı hareketleri eczaneye bildirir.
  /// SWREQ-CLI-INTAKE-008
  Future<void> _reportUnplannedMovements(MobileIntakeReady ready) async {
    // a) Otomatik eksik — EPC bazlı:
    //   1) unplannedMovements — almaması gereken ilaç alındı (baseline'dan izinsiz çıkış)
    //   2) notFoundEpcs        — alacağı ilaç kabinde hiç yoktu (okunmadı)
    final autoReport = <String>{...ready.unplannedMovements, ...ready.notFoundEpcs};
    for (final epc in autoReport) {
      // Backend kabin listesinde yoksa hastanın reçete satırlarından bulunur (#428).
      final prescriptionItemId =
          _expectedMap[epc]?.prescriptionItemId ?? prescriptionItemIdForTag(epc, ready.prescriptionItems);
      if (prescriptionItemId == null) continue;

      final r = await _reportMissingStock.call(prescriptionItemId: prescriptionItemId, type: CabinInventoryType.intake);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.intake,
          swreq: 'SWREQ-CLI-INTAKE-008',
          message: 'otomatik eksik bildirimi başarısız (retry yok)',
          context: {'itemId': prescriptionItemId, 'epc': epc, 'error': r.error.message},
        );
      }
    }

    // b) Manuel eksik — markedMissingItemIds (RFID'siz item'lar)
    for (final itemId in ready.markedMissingItemIds) {
      final r = await _reportMissingStock.call(prescriptionItemId: itemId, type: CabinInventoryType.intake);
      if (r is Error) {
        MedLogger.error(
          unit: LogUnit.intake,
          swreq: 'SWREQ-CLI-INTAKE-008',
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
      if (current is MobileIntakeDrawerOpening && current.ready.baselineCompleted) state = current.ready;
    }

    // ── Çekmece kapandı → kabini tara, olağan dışı hareketi değerlendir ──
    if (next is MobileDrawerClosed) {
      final current = state;
      if (current is MobileIntakeReady && current.baselineCompleted) unawaited(_scanAfterClose(current));
    }

    // ── Çekmece donanım hatası → kurtarılamaz, FatalError ────────────────
    if (next is MobileDrawerFailed) {
      _resetExpectedMap();
      final current = state;
      final cleaned = switch (current) {
        MobileIntakeReady r => r.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeCheckInProgress(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeDrawerOpening(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeSaving(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeVerifying(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeAnomaly(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        _ => current,
      };
      state = MobileIntakeFatalError(
        failure: CabinDrawerFailure(failure: next.failure, detail: next.detail),
        previousState: cleaned,
      );
    }
  }

  void dismissError() {
    final current = state;
    final previous = switch (current) {
      MobileIntakeError(:final previousState) => previousState,
      MobileIntakeFatalError(:final previousState) => previousState,
      _ => null,
    };
    if (previous == null) return;

    unawaited(_drawer.stop());
    _resetExpectedMap();

    // previousState'ten gerçek Ready'yi çıkar — wrapper/NoPatient olabilir.
    // RFID kümeleri temizlenir: eski baseline/alınanlar aynı hastanın bir
    // sonraki alımına taşınıp "Tamamla"yı erken açıyordu.
    final ready = current.readyContext;
    state = ready?.clearedRfidState ?? previous;
  }

  Future<void> dismissSuccess() async {
    final current = state;
    if (current is! MobileIntakeSuccess) return;

    await _drawer.stop();

    state = MobileIntakeIdle(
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

  /// Sarmalayıcı state'in [ready] alanını günceller (ör. RFID'siz ilaç için
  /// manuel işaretleme); sarmalanmamış Ready'i doğrudan döner. Diğer
  /// state'ler değişmeden döner.
  MobileIntakeState _withReady(MobileIntakeState s, MobileIntakeReady ready) => switch (s) {
    MobileIntakeReady _ => ready,
    MobileIntakeDrawerOpening _ => MobileIntakeDrawerOpening(ready: ready),
    MobileIntakeSaving _ => MobileIntakeSaving(ready: ready),
    MobileIntakeVerifying _ => MobileIntakeVerifying(ready: ready),
    MobileIntakeAnomaly a => a.withReady(ready),
    _ => s,
  };
}
