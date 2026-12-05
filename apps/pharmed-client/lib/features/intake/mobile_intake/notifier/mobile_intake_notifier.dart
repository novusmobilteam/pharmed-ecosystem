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
  MobileDrawerStage get _drawerStage => ref.read(mobileDrawerSessionProvider).stage;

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


  /// "Tekrar Dene" ile çekmece yeniden açıldıysa true. [_scanCabin] bu durumda
  /// baseline'ı yeniden kurmaz, korur (#412).
  bool _reopenPending = false;

  /// Baseline anındaki medyan RSSI'lar (çekmece açıkken). Kapanış
  /// doğrulamasında RSSI hareket algılaması için kullanılır (#414).
  Map<String, int> _baselineRssi = const {};

  @override
  MobileIntakeState build() {
    _drawer = MobileDrawerOrchestrator(ref: ref)
      ..init(onStageChange: _onDrawerStageChange, onEpcRead: _onEpcRead, onEpcLost: _onEpcLost, flowName: 'mobileIntake');

    ref.onDispose(() => _drawer.dispose());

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
  /// Check geçerse [_drawer.open] çağrılır; RFID session orchestrator tarafından başlatılır.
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
    _reopenPending = false;
    state = MobileIntakeDrawerOpening(ready: current.clearedRfidState);

    await _drawer.open(slots: current.slots, slot: current.selectedSlot);
  }

  /// Çekmece açıldıktan sonra baseline snapshot alır ve reconciliation yapar.
  ///
  /// Snapshot, seçili item'ların beklenen EPC'leri ile karşılaştırılır:
  ///   - matched    → rfidReadEpcs (seçili & kabinde, beklendiği gibi)
  ///   - notFound   → notFoundEpcs (seçili ama kabinde yok → otomatik eksik)
  ///   - unexpected → unexpectedEpcs (kabinde ama seçili değil → normal)
  ///
  /// Sonrasında baselineCompleted = true ile state güncellenir.
  ///
  /// SWREQ-CLI-INTAKE-009
  Future<void> _scanCabin() async {
    final current = state;
    if (current is MobileIntakeError) return;

    final ready = current.readyContext;
    if (ready == null) return;

    // Beklenen kabin tag'lerini çek — reconciliation için DEĞİL,
    // yalnızca kapanışta EPC → prescriptionItemId çözümü için lookup.
    final expectedResult = await _getCabinExpectedEpcs.call(ready.cabinId);
    String? errorMessage;
    expectedResult.when(
      ok: (value) => _expectedMap = {for (final e in value) (e.rfidTag ?? ''): e},
      error: (e) => errorMessage = e.message,
    );
    if (errorMessage != null) {
      state = MobileIntakeError(message: errorMessage!, previousState: ready);
      return;
    }

    // Snapshot → kümeler (#412): baseline yalnızca kabine ait / kapsamdaki
    // tag'lerden kurulur; okuma alanındaki yabancı tag'ler (elde tutulan,
    // arabadaki ilaçlar) baseline'a girmez. Reopen'da baseline korunur.
    final isReopen = _reopenPending;
    _reopenPending = false;

    final observed = await _drawer.snapshot();
    final rssi = _drawer.rssiMedians;
    // Reopen'da ilk açılıştaki değerler korunur; yalnızca eksikler eklenir.
    _baselineRssi = isReopen ? {...rssi, ..._baselineRssi} : rssi;
    final after = state;
    final afterReady = after.readyContext;
    if (afterReady == null) return;

    final partition = partitionRfidSnapshot(
      observed: observed,
      cabinEpcs: _cabinEpcs,
      trackedEpcs: afterReady.expectedEpcs,
      previous: isReopen
          ? RfidBaselinePartition(
              baselineEpcs: afterReady.baselineEpcs,
              baselineLostEpcs: afterReady.baselineLostEpcs,
              placedEpcs: afterReady.placedEpcs,
              ignoredEpcs: const {},
            )
          : null,
    );

    MedLogger.info(
      unit: LogUnit.intake,
      swreq: 'SWREQ-CLI-INTAKE-009',
      message: isReopen ? 'Reopen snapshot uzlaştırıldı' : 'Baseline snapshot kümelere ayrıldı',
      context: {
        'observed': observed.length,
        'baseline': partition.baselineEpcs.length,
        'lost': partition.baselineLostEpcs.length,
        'placed': partition.placedEpcs.length,
        'ignored': partition.ignoredEpcs.length,
      },
    );

    state = _withReady(
      after,
      afterReady.copyWith(
        baselineCompleted: true,
        baselineEpcs: partition.baselineEpcs,
        baselineLostEpcs: partition.baselineLostEpcs,
        placedEpcs: partition.placedEpcs,
      ),
    );
  }

  /// Backend'e göre bu kabinde olması gereken tag'ler (EXPECTED_MAP anahtarları).
  Set<String> get _cabinEpcs => _expectedMap.keys.where((e) => e.isNotEmpty).toSet();

  /// ClosedEarly / Error → "İptal". Kayıt YOK. İşlemi bitirir, Idle'a döner.
  Future<void> cancelEarlyClose() async {
    final current = state;
    final ready = current.readyContext;

    await _drawer.stop();
    _resetExpectedMap();
    _reopenPending = false;

    if (ready == null) {
      state = const MobileIntakeIdle(slots: [], mobileSlots: [], assignments: [], cabinId: 0);
      return;
    }

    // Sahne KORUNUR — slot/hasta listesi ekranda kalır
    state = MobileIntakeIdle(
      slots: ready.slots,
      mobileSlots: ready.mobileSlots,
      assignments: ready.assignments,
      cabinId: ready.cabinId,
    );
  }

  /// ClosedEarly → "Tekrar Dene". Çekmece yeniden açılır (check YOK — zaten geçildi).
  /// Baseline + _expectedMap + runtime kümeleri KORUNUR.
  Future<void> retryEarlyClose() async {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;


    _reopenPending = true;

    // ready olduğu gibi taşınır (baseline + placedEpcs + baselineLostEpcs dahil).
    // Sadece baselineCompleted false → UI "Tarama yapılıyor" gösterir,
    // complete butonu reopen tamamlanana kadar disabled.
    final reopening = ready.copyWith(baselineCompleted: false);
    state = MobileIntakeDrawerOpening(ready: reopening);

    await ref.read(mobileDrawerSessionProvider.notifier).reopen();
  }

  /// Alımı tamamla — çekmece açıkken çağrılır.
  ///
  /// Kayıt HEMEN YAPILMAZ (#414). Çekmece açıkken "alındı" kesin değildir:
  /// ilaç elde tutulup kabinin yanında kalırsa etiketi okunmaya devam eder.
  /// Akış:
  ///   1. RFID kapanışta açık tutulur, state = WaitingClose
  ///   2. Çekmece kapanınca [_verifyAfterClose]: kısa süre dinlenir, seçili
  ///      ilaçların etiketlerinin kaybolması (kullanıcı götürdü) beklenir
  ///   3. Hepsi doğrulandıysa [_saveIntake]; doğrulanamayan varsa Unverified
  ///      (kullanıcı çekmeceyi açıp kontrol eder ya da doğrulananlarla bitirir)
  ///
  /// SWREQ-CLI-INTAKE-003
  Future<void> completeIntake() async {
    final current = state;
    if (current is! MobileIntakeReady) return;
    if (current.selectedItemIds.isEmpty) return;
    if (!current.canComplete) return;

    // Tamamla çekmece AÇIKKEN basılır; kayıt kapanış doğrulamasından sonra.
    if (_drawerStage is! MobileDrawerOpened) return;

    _drawer.holdRfidOnClose();
    state = MobileIntakeWaitingClose(ready: current);
    closeMockMobileDrawerAfterSave(ref);
  }

  /// Çekmece kapandıktan sonra RFID kapanış doğrulamasını yapar (#414).
  ///
  /// [atClose]: kapanış anındaki Ready (WaitingClose'un içi). Doğrulama süresi
  /// boyunca epcLost/epcRead callback'leri state'i canlı günceller; süre
  /// sonunda karar [resolveIntakeCloseVerification] ile verilir.
  ///
  /// SWREQ-CLI-INTAKE-011
  Future<void> _verifyAfterClose(MobileIntakeReady atClose) async {
    state = MobileIntakeVerifying(ready: atClose);

    // Kapanışta kabinde olup henüz alınmamış görünen seçili ilaçlar.
    final pending = atClose.expectedEpcs.intersection(atClose.baselineEpcs).difference(atClose.baselineLostEpcs);
    final window = pending.isEmpty ? Duration.zero : RfidCloseVerificationConfig.intakeMaxWindow;

    final after = await _drawer.listenAfterClose(
      minWindow: pending.isEmpty ? Duration.zero : RfidCloseVerificationConfig.intakeMinWindow,
      maxWindow: window,
      until: () {
        final r = state.readyContext;
        return r != null && pending.every(r.baselineLostEpcs.contains);
      },
    );

    final current = state;
    if (current is! MobileIntakeVerifying) return; // dispose / fatal araya girdi

    final result = resolveIntakeCloseVerification(
      expectedEpcs: atClose.expectedEpcs,
      baselineEpcs: atClose.baselineEpcs,
      lostAtClose: atClose.baselineLostEpcs,
      lostNow: current.ready.baselineLostEpcs,
      presentNow: after.present,
      baselineRssi: _baselineRssi,
      currentRssi: after.rssi,
    );

    MedLogger.info(
      unit: LogUnit.intake,
      swreq: 'SWREQ-CLI-INTAKE-011',
      message: 'Kapanış doğrulaması tamamlandı',
      context: {
        'pending': pending.length,
        'taken': result.baselineLostEpcs.intersection(atClose.expectedEpcs).length,
        'unverified': result.unverifiedEpcs.length,
        'rssiMoved': result.rssiMovedEpcs.toList(),
        'drawerVisible': result.drawerVisible,
        'rssiMotion': RfidCloseVerificationConfig.rssiMotionEnabled,
      },
    );

    final finalReady = current.ready.copyWith(baselineLostEpcs: result.baselineLostEpcs);
    if (result.unverifiedEpcs.isNotEmpty) {
      state = MobileIntakeUnverified(ready: finalReady, unverifiedEpcs: result.unverifiedEpcs);
      return;
    }
    await _saveIntake(finalReady);
  }

  /// Unverified → "Çekmeceyi Aç". Aynı işlem sürer: çekmece yeniden açılır,
  /// baseline korunur; kullanıcı kontrol edip yeniden Tamamla der (#414).
  ///
  /// SWREQ-CLI-INTAKE-011
  Future<void> reopenUnverified() async {
    final current = state;
    if (current is! MobileIntakeUnverified) return;

    _reopenPending = true;
    state = MobileIntakeDrawerOpening(ready: current.ready.copyWith(baselineCompleted: false));
    await ref.read(mobileDrawerSessionProvider.notifier).reopen();
  }

  /// Unverified → "Doğrulananlarla Bitir". Doğrulanamayan ilaçlar kayda
  /// girmez ve eksik olarak da bildirilmez (kabinde olabilirler) (#414).
  ///
  /// SWREQ-CLI-INTAKE-011
  Future<void> finishWithVerified() async {
    final current = state;
    if (current is! MobileIntakeUnverified) return;
    await _saveIntake(current.ready);
  }

  /// Alım kaydı + ardından bildirimler (KAYIT ÖNCE, BİLDİRİM SONRA).
  /// Çekmece kapalıyken, kapanış doğrulamasından sonra çağrılır.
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
      unawaited(_reportUnplannedMovements(ready));
      state = MobileIntakeSuccess(ready: ready);
      return;
    }

    final result = await _completeIntake.call(params);

    result.when(
      ok: (_) {
        unawaited(_reportUnplannedMovements(ready));
        state = MobileIntakeSuccess(ready: ready);
      },
      // Kayıt başarısız → Error; "Tekrar Dene" yalnızca kaydı yeniden dener.
      error: (e) => state = MobileIntakeError(message: e.message, previousState: MobileIntakeSaving(ready: ready)),
    );
  }

  /// Error → "Tekrar Dene". Kayıt hatasıysa (kapanış sonrası) yalnızca kaydı
  /// yeniden dener; değilse Ready'e dönüp Tamamla akışını tekrarlar.
  Future<void> retryComplete() async {
    final current = state;
    if (current is! MobileIntakeError) return;
    if (current.previousState case MobileIntakeSaving(:final ready)) {
      await _saveIntake(ready);
      return;
    }
    final ready = current.previousState.readyContext;
    if (ready == null) return;

    state = ready;
    await completeIntake();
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
      final prescriptionItemId = _expectedMap[epc]?.prescriptionItemId;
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
    // ── Çekmece açıldı → sahneye geç, baseline tara ──────────────────────
    if (next is MobileDrawerOpened) {
      final current = state;
      // İlk açılış: CheckInProgress → Ready | Reopen: DrawerOpening → Ready
      final ready = switch (current) {
        MobileIntakeCheckInProgress(:final ready) => ready,
        MobileIntakeDrawerOpening(:final ready) => ready,
        _ => null,
      };
      if (ready != null) {
        state = ready;
        unawaited(_scanCabin());
      }
    }
    // ── Çekmece kapandı ──────────────────────────────────────────────────
    if (next is MobileDrawerClosed) {
      final current = state;
      switch (current) {
        // Tamamla basılmıştı → kapanış doğrulaması, ardından kayıt (#414)
        case MobileIntakeWaitingClose(:final ready):
          unawaited(_verifyAfterClose(ready));

        // Tamamla denmeden kapandı → kullanıcıya karar sor
        case MobileIntakeReady r:
          state = MobileIntakeClosedEarly(ready: r);

        default:
          break;
      }
    }

    // ── Çekmece donanım hatası → kurtarılamaz, FatalError ────────────────
    if (next is MobileDrawerFailed) {
      _resetExpectedMap();
      _reopenPending = false;
      final current = state;
      final cleaned = switch (current) {
        MobileIntakeReady r => r.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeCheckInProgress(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeDrawerOpening(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeSaving(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeWaitingClose(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeVerifying(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeUnverified(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        MobileIntakeClosedEarly(:final ready) => ready.clearedRfidState.copyWith(selectedItemIds: const {}),
        _ => current,
      };
      state = MobileIntakeFatalError(
        failure: CabinDrawerFailure(failure: next.failure, detail: next.detail),
        previousState: cleaned,
      );
    }
  }

  /// EPC okundu — çekmecede tag göründü.
  ///
  /// Anlamı duruma göre değişir:
  ///   - Rollback sırasında: kullanıcı alınan ilacı kabine geri koyuyor →
  ///     rfidReadEpcs'e ekle; previouslyTakenEpcs hepsi geri konduysa finalize.
  ///   - Baseline öncesi: snapshot bekliyor, hiçbir şey yapılmaz
  ///   - Baseline sonrası:
  ///     · takenEpcs içindeyse → ilaç geri konuldu, takenEpcs'ten çıkar
  ///     · notFoundEpcs içindeyse → eksikti, geç okundu, notFoundEpcs'ten çıkar
  ///     · expectedSelected içindeyse → matched, rfidReadEpcs'e ekle
  ///     · değilse → plan-dışı yeni tag, unexpectedEpcs'e ekle
  ///
  /// SWREQ-CLI-INTAKE-004
  void _onEpcRead(String epc) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;

    // KORUMA 1: Eğer baseline taraması henüz bitmediyse, okunan her etiket
    // kabinin kendi malıdır. Bunları unexpected yapamayız.
    if (!ready.baselineCompleted) return;

    // Baseline'daki tag geri okundu → lost'tan kurtar (geri kondu)
    if (ready.baselineEpcs.contains(epc)) {
      if (ready.baselineLostEpcs.contains(epc)) {
        state = _withReady(
          current,
          ready.copyWith(baselineLostEpcs: Set<String>.from(ready.baselineLostEpcs)..remove(epc)),
        );
      }
      return;
    }

    // Baseline'da yok → yabancı tag kabine girdi
    if (ready.placedEpcs.contains(epc)) return; // dedup
    // Snapshot'ın kaçırdığı kabin tag'i geç okundu → baseline'a ekle.
    // "Sonradan konan" sayılırsa yanlış uyarı/blokaj üretirdi (#412).
    if (isLateCabinRead(epc, cabinEpcs: _cabinEpcs, trackedEpcs: ready.expectedEpcs)) {
      state = _withReady(current, ready.copyWith(baselineEpcs: {...ready.baselineEpcs, epc}));
      return;
    }

    state = _withReady(current, ready.copyWith(placedEpcs: {...ready.placedEpcs, epc}));
  }

  /// EPC kayboldu — çekmeceden tag çıktı.
  ///
  /// Anlamı duruma göre değişir:
  ///   - Rollback sırasında: kullanıcı geri koyduğu bir tag'i tekrar çıkardı →
  ///     rfidReadEpcs'ten düş (rollback geriye gider).
  ///   - Baseline öncesi: snapshot bekliyor, hiçbir şey yapılmaz
  ///   - Baseline sonrası:
  ///     · rfidReadEpcs içindeyse (seçili) → takenEpcs'e ekle (normal alım)
  ///     · unexpectedEpcs içindeyse (seçili değil) → unplannedMovements'a ekle
  ///     · notFoundEpcs içindeyse → zaten yoktu, ignore
  ///
  /// SWREQ-CLI-INTAKE-005
  void _onEpcLost(String epc) {
    final current = state;
    final ready = current.readyContext;
    if (ready == null) return;
    if (!ready.baselineCompleted) return;

    // Baseline'daki bir tag çıktı → kabinden alındı (taken/unplanned, baselineLostEpcs).
    if (ready.baselineEpcs.contains(epc)) {
      if (ready.baselineLostEpcs.contains(epc)) return; // zaten lost, dedup
      state = _withReady(current, ready.copyWith(baselineLostEpcs: {...ready.baselineLostEpcs, epc}));
      return;
    }

    // Baseline'da olmayan yabancı tag (placedEpcs) çıktı → kullanıcı geri aldı.
    // placedEpcs'ten çıkar, "beklenmeyen" uyarısı kalkar.
    if (ready.placedEpcs.contains(epc)) {
      state = _withReady(current, ready.copyWith(placedEpcs: Set<String>.from(ready.placedEpcs)..remove(epc)));
      return;
    }

    // Ne baseline ne placed — bilinmiyor, ignore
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
    _reopenPending = false;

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
    _expectedMap = const <String, CabinExpectedEpc>{};
    _baselineRssi = const {}; // baseline'ın diğer yan ürünü (#414)
  }

  /// Sarmalayıcı state'in [ready] alanını günceller; sarmalanmamış Ready'i
  /// doğrudan döner. Tanımsız state'ler değişmeden döner.
  MobileIntakeState _withReady(MobileIntakeState s, MobileIntakeReady ready) => switch (s) {
    MobileIntakeReady _ => ready,
    MobileIntakeCheckInProgress _ => MobileIntakeCheckInProgress(ready: ready),
    MobileIntakeDrawerOpening _ => MobileIntakeDrawerOpening(ready: ready),
    MobileIntakeSaving _ => MobileIntakeSaving(ready: ready),
    MobileIntakeWaitingClose _ => MobileIntakeWaitingClose(ready: ready),
    MobileIntakeVerifying _ => MobileIntakeVerifying(ready: ready),
    MobileIntakeClosedEarly _ => MobileIntakeClosedEarly(ready: ready),
    MobileIntakeSuccess _ => MobileIntakeSuccess(ready: ready),
    _ => s,
  };
}
