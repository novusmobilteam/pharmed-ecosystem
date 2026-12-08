import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../providers/providers.dart';
import '../../hardware.dart';

final drawerExecutionSessionProvider = Provider<IMasterDrawerSession>((ref) {
  final session = MasterDrawerSession(
    startSession: ref.read(startMasterDrawerSessionUseCaseProvider),
    openCubicLid: ref.read(openCubicLidUseCaseProvider),
    monitorClosure: ref.read(monitorDrawerClosureUseCaseProvider),
    monitorCubicLid: ref.read(monitorCubicLidUseCaseProvider),
    openSerumTray: ref.read(openSerumTrayUseCaseProvider),
    trayLockService: ref.read(trayLockServiceProvider),
    cabinOperationService: ref.read(cabinOperationServiceProvider),
  );
  ref.onDispose(session.dispose);
  return session;
});

abstract class IMasterDrawerSession implements Listenable {
  MasterDrawerStage get stage;

  /// [closeCompletes] true ise çekmece confirmClose ÇAĞRILMADAN kapanırsa
  /// bu beklenmedik kapanış (Failed/unexpectedlyClosed) DEĞİL, işlemin
  /// tamamlanması (Closed) sayılır. Varsayılan false — eski davranış.
  Future<void> start({
    required MedicineAssignment assignment,
    double requestedQuantity = 0.0,
    int? explicitTargetStep,
    bool closeCompletes = false,
  });

  /// Kübik çekmecede TEK bir gözün kapağını açar.
  ///
  /// [awaitLidClose] false (varsayılan): eski davranış — aç komutu `ok`
  /// dönünce hemen Opened, kapak izlenmez.
  /// [awaitLidClose] true: Opened ancak `ac` okununca üretilir; kapak
  /// izlenir, `ac → kp` geçişinde LidClosed üretilir.
  Future<void> openCubicLid(MedicineAssignment cellAssignment, {bool awaitLidClose = false});

  void confirmClose();

  /// Kübik: kullanıcı aktif gözü onayladı — kapağın fiziksel kapanması
  /// beklenir. Yalnızca kapak izlenirken (awaitLidClose) ve Opened'da çalışır.
  void confirmLidClose();

  /// LidFailed sonrası son açılmaya çalışılan alt birimi (kübik göz ya da
  /// serum avadanlığı) aynı modda yeniden açar.
  Future<void> retryCubicLid();

  /// Kapak/avadanlık durum sorgusu koptuğunda (lidSensorLost /
  /// traySensorLost) kullanıcı kapağın kapandığını / avadanlığı yerine
  /// ittiğini elle onaylar. Loglanır, LidClosed üretir.
  void acknowledgeLidClosedManually();

  /// Elektromanyetik kilitli serum rafında TEK bir avadanlığın kilidini açar
  /// ve izler — kübik `openCubicLid(awaitLidClose: true)` ile aynı stage
  /// akışı: OpeningLid → Opened (kilit açıldı) → LidClosed (avadanlık yerine
  /// itildi). Ön koşul: serum kapağı açık (Opened).
  ///
  /// [watchKeypad] true ise kilit açıldıktan sonra kartın Al-Ver tuş değeri
  /// de periyodik okunur — bkz. [trayKeypad].
  ///
  /// [carryKeypad] (#479): aynı avadanlık yeniden açılıyorsa Al-Ver kartı
  /// sayacı sıfırlamaz, kaldığı yerden sayar. true ise son okuma korunur ve
  /// okuma oradan devam eder (kullanıcı değeri düzeltir).
  Future<void> openSerumTray(SerumTrayAddress address, {bool watchKeypad = false, bool carryKeypad = false});

  /// Aktif avadanlığın Al-Ver tuş değeri. Yalnızca `watchKeypad: true` ile
  /// açılmış avadanlıkta ve ilk okumadan sonra dolu; avadanlık yerine
  /// itildikten sonra da sıradaki alt birim/kapanışa kadar okunmaya devam eder.
  TrayKeypadReading? get trayKeypad;

  /// Aktif avadanlık şu an dışarıda (çekili, `s:02`) mı. Al-Ver girişi
  /// yalnızca bu sırada yapılabilir — itmede sayaç silinir (#448).
  bool get isTrayPulled;

  /// Al-Ver tuş değerini periyodu beklemeden hemen okur (izleniyorsa) —
  /// avadanlık itildiği anda karar verilirken son değerin kaçmaması için.
  Future<void> refreshTrayKeypad();

  /// LidFailed sonrası son açılmaya çalışılan avadanlığı yeniden açar.
  Future<void> retrySerumTray();

  /// Kilidi açık ama henüz ÇEKİLMEMİŞ (`s:01`) avadanlığın açmasını `c` ile
  /// iptal eder ve LidClosed üretir — örn. Al-Ver ile 0 girilip yeniden
  /// açılan avadanlıkta kullanıcı "hiç almadım, devam et" dedi (#475).
  /// Avadanlık çekiliyse ya da `c` doğrulanamazsa false döner, stage değişmez.
  Future<bool> cancelSerumTray();

  Future<void> reopen();
  Future<void> stop();
}

// [SWREQ-CLI-CABIN-OP-011] [IEC 62304 §5.5]
// Master kabin çekmece oturumunun TEK gerçek kaynağı. Uygulama ömrü boyunca
// tek örnek olmalı — masterDrawerSessionProvider ile DI'dan enjekte edilir,
// kendi kendine singleton YARATMAZ (bkz. aşağıdaki provider).
//
// KÜBİK KAPAK İZLEME (awaitLidClose=true):
//   OpeningLid ─(ac)→ Opened ─confirmLidClose→ WaitingForLidClose ─(kp)→ LidClosed
//                        └──────────────(kp, onay yok)──────────────→ LidClosed
//   • "Kapandı" kararı yalnızca ac GÖRÜLDÜKTEN sonra gelen kp ile verilir
//     (aç komutu sonrası solenoid gecikmesiyle okunan kp yok sayılır).
//   • ac süre içinde gelmezse LidFailed(lidNotOpened); izleme sürer, ac
//     gelirse akış kendiliğinden Opened'a döner.
//   • Durum sorgusu koparsa LidFailed(lidSensorLost); kullanıcı
//     acknowledgeLidClosedManually ile devam edebilir.
//
// SERUM AVADANLIK KİLİDİ (openSerumTray) — kübik kapağın birebir eşi:
//   OpeningLid ─(s:01/02)→ Opened ─confirmLidClose→ WaitingForLidClose ─(s:03 → c)→ LidClosed
//                              └────────────(s:03 → c, onay yok)────────────→ LidClosed
//   • k (tümünü kilitle) + o (hedef portu aç) → durum polling ile izlenir.
//   • "Yerine itildi" kararı yalnızca açık (01/02) GÖRÜLDÜKTEN sonra gelen 03 ile.
//   • [#279] Yeni firmware: itilen port 03'te (close bekleniyor) kalır; oturum
//     03'ü görünce portu OTOMATİK c ile kapatır (→ 00) ve LidClosed'a geçer.
//     Kapatılmazsa kart yeni o'yu kabul etmez (noo4). Kullanıcıdan işlem
//     beklenmez. Kapatma başarısızsa loglanır; bir sonraki unlock meşgul
//     dönerse servis portu kapatıp tekrar dener.
//   • Hiç çekilmeden onaylanırsa açma iptal edilir (c) → 00 → LidClosed.
//   • 01/02 süre içinde gelmezse LidFailed(trayUnlockFailed); art arda okuma
//     hatasında LidFailed(traySensorLost) — izleme sürer, okuma gelirse devam.
//   • [#219] Kilitler NORMALDE SERBESTTİR: kapak açıkken k + o ile enerjilenen
//     kartlar; kapak/çekmece kapanınca, oturum hata ile bitince, stop/start/
//     dispose'da x ile serbest bırakılır (_releaseTrayLocks). Saha akışı #217.
//
// Sınıf: Class B
class MasterDrawerSession extends ChangeNotifier implements IMasterDrawerSession {
  MasterDrawerSession({
    required StartMasterDrawerSessionUseCase startSession,
    required OpenCubicLidUseCase openCubicLid,
    required MonitorDrawerClosureUseCase monitorClosure,
    required MonitorCubicLidUseCase monitorCubicLid,
    required OpenSerumTrayUseCase openSerumTray,
    required ITrayLockService trayLockService,
    required ICabinOperationService cabinOperationService,
  }) : _startSession = startSession,
       _openCubicLidUseCase = openCubicLid,
       _monitorClosure = monitorClosure,
       _monitorCubicLid = monitorCubicLid,
       _openSerumTrayUseCase = openSerumTray,
       _trayLock = trayLockService,
       _cabinOperationService = cabinOperationService;

  final StartMasterDrawerSessionUseCase _startSession;
  final OpenCubicLidUseCase _openCubicLidUseCase;
  final MonitorDrawerClosureUseCase _monitorClosure;
  final MonitorCubicLidUseCase _monitorCubicLid;
  final OpenSerumTrayUseCase _openSerumTrayUseCase;
  final ITrayLockService _trayLock;
  final ICabinOperationService _cabinOperationService;

  StreamSubscription<DrawerSessionEvent>? _sessionSub;
  StreamSubscription<DrawerSessionEvent>? _sensorSub;

  MedicineAssignment? _lastAssignment;
  double _lastRequestedQuantity = 0.0;
  int? _lastExplicitTargetStep;
  bool _lastCloseCompletes = false;

  // ── Kübik kapak izleme durumu ─────────────────────────────────────────────

  /// ac bu süre içinde okunmazsa LidFailed(lidNotOpened).
  static const _lidOpenTimeout = Duration(seconds: 5);

  StreamSubscription<CubicLidStatus>? _lidSub;
  Timer? _lidOpenTimer;

  MedicineAssignment? _lastLidAssignment;
  bool _lastLidAwaitClose = false;

  /// Bu göz için ac en az bir kez görüldü mü (kenar tespiti).
  bool _lidSeenOpen = false;

  /// Kullanıcı bu göz/avadanlık için "Tamamla" dedi mi (confirmLidClose).
  bool _lidCloseConfirmed = false;

  // ── Serum avadanlık izleme durumu ─────────────────────────────────────────

  /// Kilit açıldıktan sonra 01/02 bu süre içinde okunmazsa LidFailed(trayUnlockFailed).
  static const _trayUnlockTimeout = Duration(seconds: 5);

  /// Art arda bu kadar okuma hatasında LidFailed(traySensorLost).
  static const _trayMaxReadErrors = 3;

  StreamSubscription<TrayLockStatus>? _traySub;
  Timer? _trayUnlockTimer;
  SerumTrayAddress? _lastTrayAddress;

  /// [#219] Bu oturumda `k` ile enerjilenen kilit kartları — bitişte `x`.
  final Set<int> _energizedTrayDevices = {};
  TrayLockStatus? _lastTrayStatus;

  /// Bu avadanlık için açık (01/02) en az bir kez görüldü mü (kenar tespiti).
  bool _traySeenActive = false;
  int _trayReadErrors = 0;

  /// Son açılmaya çalışılan alt birim serum avadanlığı mı (retry yönlendirmesi).
  bool _lastSubUnitIsTray = false;

  // ── Al-Ver tuş değeri ─────────────────────────────────────────────────────

  /// Avadanlık çekiliyken `t` okuma aralığı (#458). Kullanıcı son tuşa basıp
  /// hemen iterse değer kaçmasın diye kısa tutulur — itmede sayaç silinir.
  /// `t` cevabı ~100–190 ms sürdüğünden okumalar pratikte art arda yapılır;
  /// in-flight guard aynı anda tek okuma bırakır, `s` okumalarıyla seri hat
  /// sırayla paylaşılır.
  static const _keypadPollInterval = Duration(milliseconds: 200);

  Timer? _keypadTimer;
  bool _keypadReadInFlight = false;

  /// Sıfırdan farklı değerden 00'a düşüş teyit bekliyor — bkz. [_startKeypadWatch].
  bool _keypadZeroPending = false;

  /// #479: yeniden açmada taşınan değer henüz kartla teyit edilmedi — o
  /// sırada çekiliyken okunan 00 "değişiklik yok" sayılır.
  bool _keypadCarried = false;

  /// Son açmada taşınan okuma — açma hata verip yeniden denenirse kaybolmasın.
  TrayKeypadReading? _lastCarried;
  bool _lastWatchKeypad = false;

  TrayKeypadReading? _trayKeypad;
  @override
  TrayKeypadReading? get trayKeypad => _trayKeypad;

  MasterDrawerStage _stage = const MasterDrawerIdle();
  @override
  MasterDrawerStage get stage => _stage;

  void _setStage(MasterDrawerStage stage) {
    _stage = stage;
    notifyListeners();
  }

  @override
  Future<void> start({
    required MedicineAssignment assignment,
    double requestedQuantity = 0.0,
    int? explicitTargetStep,
    bool closeCompletes = false,
  }) async {
    await _cancelAll();
    _lastAssignment = assignment;
    _lastRequestedQuantity = requestedQuantity;
    _lastExplicitTargetStep = explicitTargetStep;
    _lastCloseCompletes = closeCompletes;

    _sessionSub = _startSession
        .call(assignment: assignment, requestedQuantity: requestedQuantity, explicitTargetStep: explicitTargetStep)
        .listen(
          _onEvent,
          onError: (Object e, StackTrace st) {
            // Beklenmeyen istisna — kullanıcıya bağlantı hatası olarak yansır,
            // gerçek sebep yalnızca bu logda görünür.
            MedLogger.error(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-CLI-CABIN-OP-011',
              message: 'Çekmece açma akışı beklenmeyen bir hatayla sonlandı',
              context: {'assignmentId': assignment.id, 'cabinDrawerDetailId': assignment.cabinDrawerDetailId},
              error: e,
              stackTrace: st,
            );
            _setStage(MasterDrawerFailed(failure: MasterDrawerFailure.managerConnectFailed, detail: e.toString()));
          },
          onDone: () => _sessionSub = null,
        );
  }

  @override
  Future<void> stop() async {
    await _cancelAll();
    _setStage(const MasterDrawerIdle());
  }

  @override
  void confirmClose() {
    // LidClosed: son gözün kapağı kapandı. LidFailed: son göz açılamadığı
    // için atlandı — iki durumda da çekmece kapanışı istenebilir.
    if (_stage is! MasterDrawerOpened && _stage is! MasterDrawerLidClosed && _stage is! MasterDrawerLidFailed) {
      return;
    }

    // Çekmece kapanışı beklenirken kapak izlemesi çalışmaya devam ederse,
    // kullanıcının kapağı kapatması WaitingForClose'u LidClosed ile ezer.
    _cancelLidWatch();
    _cancelTrayWatch();
    _cancelKeypadWatch();

    _setStage(const MasterDrawerWaitingForClose());
    _cabinOperationService.triggerManualClose();
  }

  @override
  Future<void> reopen() async {
    final assignment = _lastAssignment;
    if (assignment == null) return;
    await start(
      assignment: assignment,
      requestedQuantity: _lastRequestedQuantity,
      explicitTargetStep: _lastExplicitTargetStep,
      closeCompletes: _lastCloseCompletes,
    );
  }

  // ════════════════════════════════════════════════════════════════
  // KÜBİK KAPAK
  // ════════════════════════════════════════════════════════════════

  @override
  Future<void> openCubicLid(MedicineAssignment cellAssignment, {bool awaitLidClose = false}) async {
    _cancelLidWatch();
    _cancelTrayWatch();
    _cancelKeypadWatch();
    _lastLidAssignment = cellAssignment;
    _lastLidAwaitClose = awaitLidClose;
    _lastSubUnitIsTray = false;

    _setStage(const MasterDrawerOpeningLid());
    try {
      // Otomatik tekrar denemeler use case içinde — buraya sadece son hata düşer.
      await _openCubicLidUseCase(cellAssignment: cellAssignment);
    } on CabinConnectionException catch (e) {
      _setStage(
        MasterDrawerFailed(
          failure: e.failure == CabinConnectionFailure.managerNotFound
              ? MasterDrawerFailure.managerNotFound
              : MasterDrawerFailure.managerConnectFailed,
          detail: e.detail,
        ),
      );
      return;
    } on MasterDrawerException catch (e) {
      _setStage(MasterDrawerLidFailed(failure: e.failure, detail: e.detail));
      return;
    }

    if (!awaitLidClose) {
      _setStage(const MasterDrawerOpened());
      return;
    }
    _startLidWatch(cellAssignment);
  }

  @override
  void confirmLidClose() {
    if (_traySub != null) {
      _confirmTrayClose();
      return;
    }
    if (_lidSub == null || _stage is! MasterDrawerOpened) return;
    _lidCloseConfirmed = true;
    _setStage(const MasterDrawerWaitingForLidClose());
    _cabinOperationService.triggerManualLidClose();
  }

  @override
  Future<void> retryCubicLid() async {
    if (_lastSubUnitIsTray) return retrySerumTray();
    final cell = _lastLidAssignment;
    if (cell == null || _stage is! MasterDrawerLidFailed) return;
    await openCubicLid(cell, awaitLidClose: _lastLidAwaitClose);
  }

  @override
  void acknowledgeLidClosedManually() {
    final stage = _stage;
    if (stage is MasterDrawerLidFailed && stage.failure == MasterDrawerFailure.traySensorLost) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-HW-TRAY-002',
        message: 'Serum avadanlığının yerine itildiği sensör olmadan kullanıcı onayıyla kabul edildi',
        context: {'address': _lastTrayAddress.toString(), 'lastStatus': _lastTrayStatus?.name},
      );
      _onTrayReturned();
      return;
    }
    if (stage is! MasterDrawerLidFailed || stage.failure != MasterDrawerFailure.lidSensorLost) return;

    MedLogger.warn(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CLI-CABIN-OP-011',
      message: 'Kübik kapak kapanışı sensör olmadan kullanıcı onayıyla kabul edildi',
      context: {
        'lidAssignmentId': _lastLidAssignment?.id,
        'lidSeenOpen': _lidSeenOpen,
        'lidCloseConfirmed': _lidCloseConfirmed,
      },
    );
    _onLidPhysicallyClosed();
  }

  void _startLidWatch(MedicineAssignment cellAssignment) {
    _lidSeenOpen = false;
    _lidCloseConfirmed = false;

    _lidOpenTimer = Timer(_lidOpenTimeout, () {
      if (_lidSeenOpen || _stage is! MasterDrawerOpeningLid) return;
      _setStage(const MasterDrawerLidFailed(failure: MasterDrawerFailure.lidNotOpened));
    });

    _lidSub = _monitorCubicLid(cellAssignment: cellAssignment).listen(_onLidStatus);
  }

  void _onLidStatus(CubicLidStatus status) {
    switch (status) {
      case CubicLidStatus.open:
        if (!_lidSeenOpen) {
          // İlk ac — kapak gerçekten açıldı (lidNotOpened'dan kurtulma dahil).
          _lidSeenOpen = true;
          _lidOpenTimer?.cancel();
          _lidOpenTimer = null;
          _setStage(const MasterDrawerOpened());
        } else if (_stage is MasterDrawerLidFailed) {
          // Sensör geri geldi, kapak hâlâ açık — kaldığımız yere dön.
          _setStage(_lidCloseConfirmed ? const MasterDrawerWaitingForLidClose() : const MasterDrawerOpened());
        }

      case CubicLidStatus.closed:
        // ac görülmeden okunan kp: açılış sonrası mekanik gecikme ya da
        // kapak henüz hiç açılmadı — kapanış sayılmaz.
        if (!_lidSeenOpen) return;
        _onLidPhysicallyClosed();

      case CubicLidStatus.timeoutError:
        if (_stage is MasterDrawerLidFailed) return; // zaten hata gösteriliyor
        _setStage(const MasterDrawerLidFailed(failure: MasterDrawerFailure.lidSensorLost));

      case CubicLidStatus.unknown:
        // Tekil okuma hatası — servis art arda hatada timeoutError üretir.
        break;
    }
  }

  void _onLidPhysicallyClosed() {
    _cancelLidWatch();
    _setStage(const MasterDrawerLidClosed());
  }

  void _cancelLidWatch() {
    _lidOpenTimer?.cancel();
    _lidOpenTimer = null;
    unawaited(_lidSub?.cancel());
    _lidSub = null;
  }

  // ════════════════════════════════════════════════════════════════
  // SERUM AVADANLIK KİLİDİ
  // ════════════════════════════════════════════════════════════════

  @override
  Future<void> openSerumTray(SerumTrayAddress address, {bool watchKeypad = false, bool carryKeypad = false}) async {
    // #479: aynı avadanlık yeniden açılıyor — kart sayacı korur, okuma da korunur.
    final carried = carryKeypad && watchKeypad && _lastTrayAddress == address ? (_trayKeypad ?? _lastCarried) : null;
    _lastCarried = carried;
    // Önce stage: izleme sıfırlanırken yapılan bildirimler önceki avadanlığın
    // LidClosed'ı üzerinden yeni hedefe ulaşmasın (#465).
    _setStage(const MasterDrawerOpeningLid());
    _cancelLidWatch();
    _cancelTrayWatch();
    _cancelKeypadWatch();
    _lastTrayAddress = address;
    _lastSubUnitIsTray = true;
    _lastWatchKeypad = watchKeypad;

    // `k` hata alsa bile gönderilmiş olabilir — bitişte serbest bırakılacaklara ekle.
    _energizedTrayDevices.add(address.deviceId);
    try {
      // Otomatik tekrar denemeler use case içinde — buraya sadece son hata düşer.
      await _openSerumTrayUseCase(address: address);
    } on MasterDrawerException catch (e) {
      _setStage(MasterDrawerLidFailed(failure: e.failure, detail: e.detail));
      return;
    }
    _startTrayWatch(address);
    if (watchKeypad) _startKeypadWatch(address, carried: carried);
  }

  @override
  Future<void> retrySerumTray() async {
    final address = _lastTrayAddress;
    if (address == null || _stage is! MasterDrawerLidFailed) return;
    await openSerumTray(address, watchKeypad: _lastWatchKeypad, carryKeypad: _lastCarried != null);
  }

  @override
  Future<bool> cancelSerumTray() async {
    final address = _lastTrayAddress;
    if (address == null || _traySub == null || !_traySeenActive) return false;
    if (_lastTrayStatus != TrayLockStatus.unlocked) return false; // çekili/itilmiş — iptal edilemez
    try {
      await _trayLock.cancelUnlock(deviceId: address.deviceId, port: address.port);
    } on TrayLockException catch (e) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-HW-TRAY-004',
        message: 'Açılan avadanlık iptal edilemedi',
        context: {'address': address.toString(), 'failure': e.failure.name, 'detail': e.detail},
      );
      return false;
    }
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-HW-TRAY-004',
      message: 'Açılan avadanlık çekilmeden iptal edildi (c)',
      context: {'address': address.toString()},
    );
    // Bu arada başka avadanlık açıldıysa ya da izleme bittiyse stage'e dokunma.
    if (_traySub == null || _lastTrayAddress != address) return false;
    _onTrayReturned();
    return true;
  }

  /// Kilit açıldıktan sonra Al-Ver sayacını periyodik okur.
  ///
  /// Saha (08.12.2026, #477): kart sayacı yeni `o` ile sıfırlar; avadanlık
  /// itildiğinde (`s:03`) ve `c` sonrasında sayaç KORUNUR (tuşlar kapanır,
  /// değer değiştirilemez). Bu yüzden:
  ///   - Çekiliyken (`s:02`) periyodik okunur — ekrandaki canlı değer.
  ///   - İtme görülünce `c`'den önce bir kez kesin okuma yapılır
  ///     ([_closePushedTray]); karar bu değerle verilir, 00 dahil.
  ///   - Referans her açılışta 0'dır ([TrayKeypadReading.fresh]).
  ///   - Çekiliyken sıfırdan farklı bir değerden 00'a düşüş bir sonraki
  ///     okumada teyit edilir (tekil hatalı cevaba karşı).
  void _startKeypadWatch(SerumTrayAddress address, {TrayKeypadReading? carried}) {
    _trayKeypad = carried;
    _keypadCarried = carried != null && carried.value != 0;
    _keypadZeroPending = false;
    if (carried != null) notifyListeners();
    _keypadTimer = Timer.periodic(_keypadPollInterval, (_) => unawaited(_readKeypad(address)));
    unawaited(_readKeypad(address));
  }

  @override
  Future<void> refreshTrayKeypad() async {
    final address = _lastTrayAddress;
    if (address == null || _keypadTimer == null) return;
    // Sayaç itmede ve `c` sonrasında korunur (#477) — çekili değilken de kesin okunur.
    await _readKeypad(address, force: true, settled: _lastTrayStatus != TrayLockStatus.pulled);
  }

  /// [settled]: avadanlık itildi/kapandı — tuşlar kapalı, değer son haliyle
  /// korunuyor (#477). Durum kapısı atlanır ve okunan değer (00 dahil)
  /// teyitsiz kabul edilir.
  Future<void> _readKeypad(SerumTrayAddress address, {bool force = false, bool settled = false}) async {
    if (_keypadReadInFlight && !force) return;
    // Periyodik okuma yalnızca avadanlık çekiliyken (canlı değer).
    if (!settled && _lastTrayStatus != TrayLockStatus.pulled) return;
    _keypadReadInFlight = true;
    try {
      final value = await _trayLock.getKeypadValue(deviceId: address.deviceId, port: address.port);
      if (_keypadTimer == null || _lastTrayAddress != address) return; // izleme bu arada bitti
      if (!settled && _lastTrayStatus != TrayLockStatus.pulled) return; // bu arada itildi — kesin okuma ayrıca yapılır
      final previous = _trayKeypad;
      // #479: taşınan değer varken kart yeniden açmadan sonra değişiklik
      // olana kadar 00 dönebilir — kesin okuma dışında yok sayılır.
      if (!settled && _keypadCarried && value == 0) return;
      if (value != 0) _keypadCarried = false;
      if (!settled && previous != null && previous.value != 0 && value == 0 && !_keypadZeroPending) {
        _keypadZeroPending = true; // bir sonraki okumada teyit edilir
        return;
      }
      _keypadZeroPending = false;
      final next = previous == null ? TrayKeypadReading.fresh(value) : previous.withValue(value);
      if (next != previous) {
        _trayKeypad = next;
        notifyListeners();
      }
    } catch (e) {
      // Tekil okuma hatası — sonraki periyotta tekrar denenir, son değer korunur.
      MedLogger.info(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-HW-TRAY-003',
        message: 'Al-Ver tuş değeri okunamadı',
        context: {'address': address.toString(), 'error': e.toString()},
      );
    } finally {
      _keypadReadInFlight = false;
    }
  }

  void _cancelKeypadWatch() {
    _keypadTimer?.cancel();
    _keypadTimer = null;
    if (_trayKeypad != null) {
      _trayKeypad = null;
      notifyListeners();
    }
  }

  void _startTrayWatch(SerumTrayAddress address) {
    _traySeenActive = false;
    _lidCloseConfirmed = false;
    _trayReadErrors = 0;
    _lastTrayStatus = null;

    _trayUnlockTimer = Timer(_trayUnlockTimeout, () {
      if (_traySeenActive || _stage is! MasterDrawerOpeningLid) return;
      _setStage(const MasterDrawerLidFailed(failure: MasterDrawerFailure.trayUnlockFailed));
    });

    _traySub = _trayLock
        .watchStatus(deviceId: address.deviceId, port: address.port)
        .listen(_onTrayStatus, onError: (Object _) => _onTrayReadError());
  }

  @override
  bool get isTrayPulled => _lastTrayStatus == TrayLockStatus.pulled;

  void _onTrayStatus(TrayLockStatus status) {
    _trayReadErrors = 0;
    final wasPulled = isTrayPulled;
    _lastTrayStatus = status;
    // Çekili ↔ değil geçişi stage değiştirmez; Al-Ver uyarısı için ayrıca bildirilir.
    if (wasPulled != isTrayPulled) notifyListeners();

    switch (status) {
      case TrayLockStatus.unlocked:
      case TrayLockStatus.pulled:
        if (!_traySeenActive) {
          // İlk 01/02 — kilit gerçekten açıldı.
          _traySeenActive = true;
          _trayUnlockTimer?.cancel();
          _trayUnlockTimer = null;
          _setStage(_lidCloseConfirmed ? const MasterDrawerWaitingForLidClose() : const MasterDrawerOpened());
        } else if (_stage is MasterDrawerLidFailed) {
          // Okuma geri geldi, avadanlık hâlâ açık — kaldığımız yere dön.
          _setStage(_lidCloseConfirmed ? const MasterDrawerWaitingForLidClose() : const MasterDrawerOpened());
        }

      // #279: 03 = yerine itildi, port kapatılmayı bekliyor → otomatik c.
      case TrayLockStatus.pushed:
        // Açık görülmeden okunan 03: bu açmaya ait değil — yerine itme sayılmaz.
        if (!_traySeenActive) return;
        final address = _lastTrayAddress;
        if (address == null) return;
        unawaited(_closePushedTray(address));

      // 00 = boşta: iptal (c) sonrası ya da kart kendiliğinden boşa döndü.
      case TrayLockStatus.idle:
        if (!_traySeenActive) return;
        _onTrayReturned();
    }
  }

  /// #279: yerine itilen avadanlığın portunu c ile kapatır (03 → 00) ve
  /// avadanlığı kapandı sayar. İlk deneme başarısızsa bir kez tekrarlanır;
  /// yine olmazsa loglanır ve akış sürdürülür (avadanlık fiziksel olarak
  /// yerinde; sonraki açmada servis portu kapatıp tekrar dener).
  bool _trayClosing = false;

  Future<void> _closePushedTray(SerumTrayAddress address) async {
    if (_trayClosing) return;
    _trayClosing = true;
    try {
      // #477: tuşlar itmede kapanır ama sayaç korunur — kararın son basışı
      // kaçırmaması için `c`'den önce kesin değer okunur.
      if (_keypadTimer != null) {
        await _readKeypad(address, force: true, settled: true);
        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-HW-TRAY-003',
          message: 'Avadanlık itildi — Al-Ver son değeri okundu',
          context: {'address': address.toString(), 'reading': _trayKeypad?.toString()},
        );
      }
      for (var attempt = 1; attempt <= 2; attempt++) {
        try {
          await _trayLock.closePort(deviceId: address.deviceId, port: address.port);
          MedLogger.info(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-HW-TRAY-002',
            message: 'Avadanlık yerine itildi, port kapatıldı (c)',
            context: {'address': address.toString(), 'attempt': attempt},
          );
          break;
        } on TrayLockException catch (e) {
          if (attempt == 2) {
            MedLogger.warn(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-HW-TRAY-002',
              message: 'Yerine itilen avadanlığın portu kapatılamadı',
              context: {'address': address.toString(), 'failure': e.failure.name, 'detail': e.detail},
            );
          }
        }
      }
      // Bu arada başka bir avadanlık açıldıysa ya da izleme bittiyse stage'e dokunma.
      if (_traySub == null || _lastTrayAddress != address) return;
      _onTrayReturned();
    } finally {
      _trayClosing = false;
    }
  }

  void _onTrayReadError() {
    _trayReadErrors++;
    if (_trayReadErrors < _trayMaxReadErrors) return;
    if (_stage is MasterDrawerLidFailed) return; // zaten hata gösteriliyor
    _setStage(const MasterDrawerLidFailed(failure: MasterDrawerFailure.traySensorLost));
  }

  /// Kullanıcı aktif avadanlığı onayladı. Hiç çekilmediyse açma iptal edilir
  /// (kilit kapanır → 00 → LidClosed); çekildiyse yerine itilmesi beklenir.
  void _confirmTrayClose() {
    if (_stage is! MasterDrawerOpened) return;
    _lidCloseConfirmed = true;
    _setStage(const MasterDrawerWaitingForLidClose());

    final address = _lastTrayAddress;
    if (address == null || _lastTrayStatus != TrayLockStatus.unlocked) return;
    unawaited(_cancelNeverPulledTray(address));
  }

  Future<void> _cancelNeverPulledTray(SerumTrayAddress address) async {
    try {
      await _trayLock.cancelUnlock(deviceId: address.deviceId, port: address.port);
    } on TrayLockException catch (e) {
      // alreadyPulled: kullanıcı tam bu arada çekti — yerine itilmesi beklenir.
      MedLogger.info(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-HW-TRAY-002',
        message: 'Çekilmemiş avadanlık iptal edilemedi — izleme sürüyor',
        context: {'address': address.toString(), 'failure': e.failure.name},
      );
    }
  }

  void _onTrayReturned() {
    _cancelTrayWatch();
    _setStage(const MasterDrawerLidClosed());
  }

  void _cancelTrayWatch() {
    _trayUnlockTimer?.cancel();
    _trayUnlockTimer = null;
    unawaited(_traySub?.cancel());
    _traySub = null;
  }

  // ════════════════════════════════════════════════════════════════
  // ANA ÇEKMECE SENSÖRÜ
  // ════════════════════════════════════════════════════════════════

  void _startPassiveCloseWatch() {
    _sensorSub?.cancel();
    final assignment = _lastAssignment;
    if (assignment == null) return;

    _sensorSub = _monitorClosure(assignment: assignment).listen((event) {
      switch (event) {
        case DrawerClosed():
          // Çekmece kapandıysa kapak da kapanmıştır — kapak izlemesini bırak.
          _cancelLidWatch();
          _cancelTrayWatch();
          _cancelKeypadWatch();
          unawaited(_releaseTrayLocks(reason: 'drawerClosed'));
          final wasExpected = _stage is MasterDrawerWaitingForClose;
          if (!wasExpected && _lastCloseCompletes) {
            MedLogger.info(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-CLI-CABIN-OP-011',
              message: 'Çekmece onay beklenmeden kapandı — tamamlama olarak kabul edildi',
              context: {'stage': _stage.toString()},
            );
          }
          _setStage(
            wasExpected || _lastCloseCompletes
                ? const MasterDrawerClosed()
                : const MasterDrawerFailed(failure: MasterDrawerFailure.unexpectedlyClosed),
          );
          _sensorSub?.cancel();
          _sensorSub = null;
        case DrawerFailed(:final failure, :final detail):
          _cancelLidWatch();
          _cancelTrayWatch();
          unawaited(_releaseTrayLocks(reason: 'drawerFailed'));
          _setStage(MasterDrawerFailed(failure: failure as MasterDrawerFailure, detail: detail));
          _sensorSub?.cancel();
          _sensorSub = null;
        default:
          break;
      }
    });
  }

  Future<void> _cancelAll() async {
    _cancelLidWatch();
    _cancelTrayWatch();
    _cancelKeypadWatch();
    await _sessionSub?.cancel();
    await _sensorSub?.cancel();
    _sessionSub = null;
    _sensorSub = null;
    await _releaseTrayLocks(reason: 'cancel');
  }

  /// [#219] Bu oturumda enerjilenen kilit kartlarını serbest bırakır (`x`).
  /// Kilitler normalde serbesttir; yalnız kapak açıkken enerjili kalırlar.
  /// Hata (ör. avadanlık hâlâ çekili → noo2) akışı durdurmaz, loglanır.
  Future<void> _releaseTrayLocks({required String reason}) async {
    if (_energizedTrayDevices.isEmpty) return;
    final devices = _energizedTrayDevices.toList();
    _energizedTrayDevices.clear();
    for (final deviceId in devices) {
      try {
        await _trayLock.unlockAll(deviceId: deviceId);
        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-HW-TRAY-002',
          message: 'Avadanlık kilitleri serbest bırakıldı',
          context: {'deviceId': deviceId, 'reason': reason},
        );
      } catch (e) {
        MedLogger.warn(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-HW-TRAY-002',
          message: 'Avadanlık kilitleri serbest bırakılamadı',
          context: {'deviceId': deviceId, 'reason': reason, 'error': e.toString()},
        );
      }
    }
  }

  void _onEvent(DrawerSessionEvent event) {
    final stage = switch (event) {
      DrawerOpeningWithStep(:final step) => MasterDrawerOpening(step: step),
      DrawerWaitingForPull() => const MasterDrawerWaitingForPull(),
      DrawerOpened() => const MasterDrawerOpened(),
      DrawerClosed() => const MasterDrawerClosed(),
      DrawerFailed(:final failure, :final detail) => MasterDrawerFailed(
        failure: failure as MasterDrawerFailure,
        detail: detail,
      ),
      DrawerOpening() => const MasterDrawerOpening(step: MasterDrawerOpeningStep.devicePreparing),
    };
    _setStage(stage);

    if (event is DrawerOpened) {
      _startPassiveCloseWatch();
    }
    if (event is DrawerClosed || event is DrawerFailed) {
      unawaited(_releaseTrayLocks(reason: event is DrawerClosed ? 'drawerClosed' : 'drawerFailed'));
    }
  }

  @override
  void dispose() {
    unawaited(_cancelAll());
    super.dispose();
  }
}
