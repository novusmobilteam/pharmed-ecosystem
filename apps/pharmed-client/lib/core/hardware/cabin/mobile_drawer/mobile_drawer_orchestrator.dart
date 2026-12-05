// [SWREQ-CLI-CABIN-OP-005] [IEC 62304 §5.5]
// Mobil çekmece + RFID oturumlarını birlikte yöneten composition helper.
//
// Sorumluluk:
//   - mobileDrawerSessionProvider'a subscribe olur
//   - rfidScanSessionProvider.epcStream'i dinler
//   - Drawer.Opened anında RFID polling'i otomatik başlatır
//   - Drawer.Closed/Failed anında RFID polling'i otomatik durdurur
//   - Stage geçişleri ve EPC okumaları için feature notifier'a callback yapar
//
// Feature notifier'ları (refill, pickup, return, ...) kendi build() içinde
// bir instance oluşturur, init() çağırır, dispose'da temizler.
//
// State manipülasyonu YAPMAZ — feature notifier callback'lerle kendi state'ini
// yönetir.
//
// İŞLEM AKIŞI (#343): her open() yeni bir MedLogger akışı başlatır (önceki
// çekmecenin akışı `superseded` ile kapanır); dispose() akışı kapatır. Bu
// aradaki loglar, ağ istekleri ve RFID olayları aynı flowId'yi taşır.
//
// Sınıf: Class B

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../providers/providers.dart';
import 'mobile_drawer_session_notifier.dart';
import 'mobile_drawer_session_state.dart';
import '../../rfid/rfid_scan_session_notifier.dart';
import 'mobile_drawer_stage.dart';

typedef DrawerStageCallback = void Function(MobileDrawerStage? previous, MobileDrawerStage current);

typedef EpcReadCallback = void Function(String epc);
typedef EpcLostCallback = void Function(String epc);

class MobileDrawerOrchestrator {
  MobileDrawerOrchestrator({required this.ref});

  final Ref ref;

  ProviderSubscription<MobileDrawerSessionState>? _drawerSub;

  DrawerStageCallback? _onStage;

  EpcReadCallback? _onEpc;
  EpcLostCallback? _onEpcLost;

  StreamSubscription<String>? _epcSub;
  StreamSubscription<String>? _epcLostSub;

  bool _initialized = false;
  bool _isConnecting = false;

  /// true iken çekmece kapanınca RFID durdurulmaz; feature [listenAfterClose]
  /// ile kapanış doğrulamasını yapar ve RFID'yi o kapatır (#414).
  bool _holdRfidOnClose = false;

  /// dispose sonrası kapanış doğrulama döngüsünün ref'e dokunmaması için.
  bool _disposed = false;

  /// Log'daki işlem akışının adı (init'te verilir, ör. `mobileRefill`).
  String _flowName = 'mobileDrawer';

  /// Bu orkestratörün başlattığı işlem akışı.
  String? _flowId;
  static bool _globalConnecting = false;

  IRfidService get _rfid => ref.read(rfidServiceProvider);

  /// Listener'ları başlatır. Feature notifier build() içinde çağırmalı.
  ///
  /// [onStageChange] her drawer stage geçişinde çağrılır.
  /// [onEpcRead] her yeni okunan EPC için çağrılır (deduplication oturum içinde).
  /// [flowName]: log'daki işlem akışının adı (bkz. dosya başı).
  void init({
    DrawerStageCallback? onStageChange,
    EpcReadCallback? onEpcRead,
    EpcLostCallback? onEpcLost,
    String flowName = 'mobileDrawer',
  }) {
    if (_initialized) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CLI-CABIN-OP-005',
        message: 'init() zaten çağrılmış, yeniden başlatma atlandı',
      );
      return;
    }
    _initialized = true;
    _disposed = false;
    _flowName = flowName;

    _onStage = onStageChange;
    _onEpc = onEpcRead;
    _onEpcLost = onEpcLost;

    _drawerSub = ref.listen<MobileDrawerSessionState>(
      mobileDrawerSessionProvider,
      (prev, next) => _handleStageChange(prev?.stage, next.stage),
    );

    _epcSub = ref.read(rfidScanSessionProvider.notifier).epcStream.listen(_handleEpcRead);
    _epcLostSub = ref.read(rfidScanSessionProvider.notifier).epcLostStream.listen(_handleEpcLost);
  }

  /// Tüm subscription'ları kapatır. Feature notifier ref.onDispose'da çağırmalı.
  Future<void> dispose() async {
    _disposed = true;
    _holdRfidOnClose = false;
    final flowId = _flowId;
    _flowId = null;
    if (flowId != null && MedLogger.currentFlowId == flowId) MedLogger.endFlow('screenClosed');

    _drawerSub?.close();
    _drawerSub = null;
    await _epcSub?.cancel();
    await _epcLostSub?.cancel();

    // RFID oturumunu kapat — bir sonraki feature (dolum→alım geçişi) temiz başlasın.
    // Aksi halde inventory açık kalır, yeni feature Opened'da erken/çift inventory yaşar.
    ref.read(rfidScanSessionProvider.notifier).stop();
    if (_rfid.isConnected) {
      await _rfid.disconnect();
    }

    _onStage = null;
    _epcSub = null;
    _epcLostSub = null;
    _onEpc = null;
    _onEpcLost = null;
    _initialized = false;
    _isConnecting = false;
    _globalConnecting = false; // static guard'ı da temizle — geçişte kalıntı kalmasın
  }

  /// Verilen [slot] için yeni bir çekmece oturumu başlatır.
  /// Port numarası [slots] listesindeki sıraya göre çözülür
  /// (MobileSlotVisual.portOf).
  ///
  /// RFID polling otomatik olarak Opened anında başlar.
  Future<void> open({required List<MobileSlotVisual> slots, required MobileSlotVisual slot}) async {
    final index = slots.indexWhere((s) => s.slotId == slot.slotId);
    _flowId = MedLogger.beginFlow(_flowName, context: {'slotId': slot.slotId, 'cekmeceSirasi': index + 1});
    final int port;
    try {
      port = MobileSlotVisual.portOf(slots, slot);
    } on StateError catch (e) {
      // Önceden yakalanmıyordu: ekran "açılıyor"da kalıyor, iz kalmıyordu (#176).
      MedLogger.error(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CLI-CABIN-OP-005',
        message: 'Çekmece için kart portu çözülemedi',
        context: {'slotId': slot.slotId, 'cekmeceSirasi': index + 1, 'toplamCekmece': slots.length, 'error': e.message},
      );
      await ref
          .read(mobileDrawerSessionProvider.notifier)
          .fail(failure: MobileDrawerFailure.openCommandFailed, slotId: slot.slotId, detail: e.message);
      return;
    }
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CLI-CABIN-OP-005',
      message: 'Mobil çekmece açma isteği',
      context: {'slotId': slot.slotId, 'cekmeceSirasi': index + 1, 'toplamCekmece': slots.length, 'port': port},
    );
    await ref.read(mobileDrawerSessionProvider.notifier).start(drawerPort: port, slotId: slot.slotId);
  }

  /// Aynı slot ile çekmeceyi tekrar açar (Closed/Failed sonrası).
  Future<void> reopen() async {
    await ref.read(mobileDrawerSessionProvider.notifier).reopen();
  }

  /// Çekmece ve RFID oturumlarını sıfırlar. Banner kaybolur.
  Future<void> stop() async {
    _holdRfidOnClose = false;
    ref.read(rfidScanSessionProvider.notifier).stop();
    await Future.delayed(const Duration(milliseconds: 150));
    if (_rfid.isConnected) {
      await _rfid.disconnect();
    }
    await ref.read(mobileDrawerSessionProvider.notifier).stop();
  }

  /// Baseline snapshot — RFID inventory aktifken çağrılır.
  /// [window] süresi boyunca biriken EPC'leri döner.
  ///
  /// Çekmece açıldıktan sonra _handleStageChange RFID'yi başlatır;
  /// feature notifier _onStage callback'inde MobileDrawerOpened gördüğünde
  /// bu metodu çağırarak baseline alır.
  Future<Set<String>> snapshot({Duration window = const Duration(milliseconds: 1500)}) {
    return ref.read(rfidScanSessionProvider.notifier).snapshot();
  }

  /// Bir sonraki kapanışta RFID'yi açık tutar. Feature, Tamamla anında (çekmece
  /// açıkken) çağırır; kapanış event'inde [listenAfterClose] ile doğrulama yapar.
  ///
  /// SWREQ-CLI-RFID-SCAN-005
  void holdRfidOnClose() => _holdRfidOnClose = true;

  /// Şu an kapsama alanındaki etiketler.
  Set<String> get presentEpcs => ref.read(rfidScanSessionProvider.notifier).presentEpcs;

  /// Kapsama alanındaki etiketlerin medyan RSSI'ları (dBm).
  Map<String, int> get rssiMedians => ref.read(rfidScanSessionProvider.notifier).rssiMedians;

  /// Çekmece kapandıktan sonra RFID'yi dinlemeye devam eder, sonra durdurur.
  ///
  /// En az [minWindow] beklenir; sonra [until] true dönerse ya da [maxWindow]
  /// dolarsa biter. Bu sürede epcRead/epcLost callback'leri çalışmaya devam
  /// eder (feature kümeleri canlı güncellenir). Bitince, RFID durdurulmadan
  /// hemen önceki okunan etiketler ve medyan RSSI'ları döner.
  ///
  /// SWREQ-CLI-RFID-SCAN-005
  Future<({Set<String> present, Map<String, int> rssi})> listenAfterClose({
    required Duration minWindow,
    required Duration maxWindow,
    bool Function()? until,
  }) async {
    final start = DateTime.now();
    var present = const <String>{};
    var rssi = const <String, int>{};
    MedLogger.info(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CLI-RFID-SCAN-005',
      message: 'Kapanış sonrası RFID doğrulaması başladı',
      context: {'minMs': minWindow.inMilliseconds, 'maxMs': maxWindow.inMilliseconds},
    );
    try {
      while (!_disposed) {
        final elapsed = DateTime.now().difference(start);
        if (elapsed >= maxWindow) break;
        if (elapsed >= minWindow && (until?.call() ?? false)) break;
        await Future.delayed(const Duration(milliseconds: 250));
      }
    } finally {
      _holdRfidOnClose = false;
      if (!_disposed) {
        present = presentEpcs;
        rssi = rssiMedians;
        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-CLI-RFID-SCAN-005',
          message: 'Kapanış sonrası RFID doğrulaması bitti',
          context: {'elapsedMs': DateTime.now().difference(start).inMilliseconds},
        );
        await ref.read(rfidScanSessionProvider.notifier).stop();
      }
    }
    return (present: present, rssi: rssi);
  }

  void _handleStageChange(MobileDrawerStage? prev, MobileDrawerStage next) {
    final rfidNotifier = ref.read(rfidScanSessionProvider.notifier);

    if (next is MobileDrawerOpened && prev is! MobileDrawerOpened) {
      if (!_isConnecting) {
        _isConnecting = true;
        // Opened'ı feature notifier'a inventory HAZIR olduktan sonra bildir.
        unawaited(
          _onDrawerOpened(rfidNotifier).whenComplete(() {
            _isConnecting = false;
            _onStage?.call(prev, next);
          }),
        );
      }
      return; // Opened için _onStage'i aşağıda TEKRAR çağırma
    } else if (next is MobileDrawerClosed && _holdRfidOnClose) {
      // Kapanış doğrulaması: RFID açık kalır, feature listenAfterClose ile kapatır.
    } else if (next is MobileDrawerClosed || next is MobileDrawerFailed) {
      _holdRfidOnClose = false;
      _onDrawerClosed(rfidNotifier);
    }

    _onStage?.call(prev, next);
  }

  Future<void> _onDrawerOpened(RfidScanSessionNotifier rfidNotifier) async {
    await _ensureRfidConnected();
    rfidNotifier.start();
  }

  void _onDrawerClosed(RfidScanSessionNotifier rfidNotifier) {
    rfidNotifier.stop();
  }

  void _handleEpcRead(String epc) {
    _onEpc?.call(epc);
  }

  void _handleEpcLost(String epc) {
    _onEpcLost?.call(epc);
  }

  Future<void> _ensureRfidConnected() async {
    // Zaten bağlıysa hiçbir şey yapma — reconnect döngüsünü kır.
    if (_rfid.isConnected) {
      MedLogger.info(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CLI-CABIN-OP-005',
        message: 'RFID zaten bağlı, reconnect atlandı',
      );
      return;
    }

    while (_globalConnecting) {
      await Future.delayed(const Duration(milliseconds: 50));
    }

    // Bekleme bitince başka bir çağrı bağlamış olabilir — tekrar kontrol et.
    if (_rfid.isConnected) return;

    _globalConnecting = true;
    try {
      ref.read(rfidScanSessionProvider.notifier).stop();
      await Future.delayed(const Duration(milliseconds: 150));

      // disconnect'e gerek yok — zaten bağlı değiliz (yukarıda kontrol edildi).

      MedLogger.info(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CLI-CABIN-OP-005',
        message: 'RFID connect başlatılıyor',
      );

      final result = await _rfid.connect('192.168.1.190', 6000);
      final connected = result.when(
        ok: (_) {
          MedLogger.info(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CLI-CABIN-OP-005',
            message: 'RFID connect başarılı',
          );
          return true;
        },
        error: (e) {
          MedLogger.error(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CLI-CABIN-OP-005',
            message: 'RFID connect başarısız',
            context: {'error': e.message},
          );
          return false;
        },
      );

      // RF gücü okuyucunun hafızasına bırakılmaz: her bağlantıda sabit değer
      // yazılır (#332). Başarısız olursa okuma okuyucunun mevcut gücüyle sürer.
      if (connected) {
        final powerResult = await _rfid.setPower(DeviceConstants.rfidPowerDbm);
        powerResult.when(
          ok: (_) => MedLogger.info(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CLI-CABIN-OP-005',
            message: 'RFID gücü ayarlandı',
            context: {'dbm': DeviceConstants.rfidPowerDbm},
          ),
          error: (e) => MedLogger.warn(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CLI-CABIN-OP-005',
            message: 'RFID gücü ayarlanamadı, okuyucunun mevcut gücüyle devam ediliyor',
            context: {'dbm': DeviceConstants.rfidPowerDbm, 'error': e.message},
          ),
        );
      }
    } finally {
      _globalConnecting = false;
    }
  }
}
