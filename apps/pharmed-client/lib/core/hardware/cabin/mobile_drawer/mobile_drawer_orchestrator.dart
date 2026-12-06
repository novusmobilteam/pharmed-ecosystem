// [SWREQ-CLI-CABIN-OP-005] [IEC 62304 §5.5]
// Mobil çekmece + RFID oturumlarını birlikte yöneten composition helper.
//
// Sorumluluk:
//   - mobileDrawerSessionProvider'a subscribe olur, stage geçişlerini
//     feature notifier'a callback ile iletir
//   - RFID'yi YALNIZCA çekmece kapalıyken okur ([scanClosed], #420): feature
//     açılış öncesi ve kapanış sonrası çağırır. Çekmece açıkken RFID kapalıdır
//     (anten kabinin içinde; açık çekmecenin ucu okunamıyor, güç artırılınca
//     etraftaki ilgisiz etiketler okunuyor).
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
import '../../rfid/rfid_closed_scan.dart';
import '../../rfid/rfid_scan_session_notifier.dart';
import 'mobile_drawer_stage.dart';

typedef DrawerStageCallback = void Function(MobileDrawerStage? previous, MobileDrawerStage current);

class MobileDrawerOrchestrator {
  MobileDrawerOrchestrator({required this.ref});

  final Ref ref;

  ProviderSubscription<MobileDrawerSessionState>? _drawerSub;

  DrawerStageCallback? _onStage;

  bool _initialized = false;

  /// dispose sonrası taramanın ref'e dokunmaması için.
  bool _disposed = false;

  /// Log'daki işlem akışının adı (init'te verilir, ör. `mobileRefill`).
  String _flowName = 'mobileDrawer';

  /// Bu orkestratörün başlattığı işlem akışı.
  String? _flowId;
  static bool _globalConnecting = false;

  IRfidService get _rfid => ref.read(rfidServiceProvider);

  /// Listener'ları başlatır. Feature notifier build() içinde çağırmalı.
  /// [onStageChange] her drawer stage geçişinde çağrılır.
  /// [flowName]: log'daki işlem akışının adı (bkz. dosya başı).
  void init({DrawerStageCallback? onStageChange, String flowName = 'mobileDrawer'}) {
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

    _drawerSub = ref.listen<MobileDrawerSessionState>(
      mobileDrawerSessionProvider,
      (prev, next) => _handleStageChange(prev?.stage, next.stage),
    );
  }

  /// Tüm subscription'ları kapatır. Feature notifier ref.onDispose'da çağırmalı.
  Future<void> dispose() async {
    _disposed = true;
    final flowId = _flowId;
    _flowId = null;
    if (flowId != null && MedLogger.currentFlowId == flowId) MedLogger.endFlow('screenClosed');

    _drawerSub?.close();
    _drawerSub = null;

    // RFID oturumunu kapat — bir sonraki feature (dolum→alım geçişi) temiz başlasın.
    ref.read(rfidScanSessionProvider.notifier).stop();
    if (_rfid.isConnected) {
      await _rfid.disconnect();
    }

    _onStage = null;
    _initialized = false;
    _globalConnecting = false; // static guard'ı da temizle — geçişte kalıntı kalmasın
  }

  /// Verilen [slot] için yeni bir çekmece oturumu başlatır.
  /// Port numarası [slots] listesindeki sıraya göre çözülür
  /// (MobileSlotVisual.portOf).
  ///
  /// RFID bu sırada KAPALIDIR; feature açılıştan önce [scanClosed] çağırır.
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

  /// Çekmece ve RFID oturumlarını sıfırlar.
  Future<void> stop() async {
    ref.read(rfidScanSessionProvider.notifier).stop();
    await Future.delayed(const Duration(milliseconds: 150));
    if (_rfid.isConnected) {
      await _rfid.disconnect();
    }
    await ref.read(mobileDrawerSessionProvider.notifier).stop();
  }

  /// Kabini çekmece KAPALIYKEN tarar; okunan etiketleri medyan RSSI'larıyla
  /// döner (EPC → RSSI) (#420, #428).
  ///
  /// RFID bağlanır, inventory başlatılır, okunan etiket sayısı sabitlenene
  /// kadar beklenir (en kısa süre; bkz. [RfidScanSessionNotifier.snapshot]),
  /// sonra inventory durdurulur. RFID bağlanamazsa `null` döner: boş sonuç
  /// döndürmek "her şey kabinden çıktı" anlamına gelirdi.
  ///
  /// SWREQ-CLI-RFID-SCAN-006
  Future<Map<String, int>?> scanClosed() async {
    if (_disposed) return null;
    await _ensureRfidConnected();
    if (_disposed || !_rfid.isConnected) {
      MedLogger.error(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CLI-RFID-SCAN-006',
        message: 'Kapalı çekmece taraması yapılamadı: RFID bağlı değil',
      );
      return null;
    }
    final rfid = ref.read(rfidScanSessionProvider.notifier);
    rfid.start();
    if (!ref.read(rfidScanSessionProvider).isScanning) return null; // inventory başlamadı
    try {
      final epcs = await rfid.snapshot();
      final rssi = rfid.rssiMedians;
      // RSSI'ı okunamayan etiket (olmamalı) en zayıf değerle temsil edilir.
      return {for (final epc in epcs) epc: rssi[epc] ?? kRfidRssiUnknown};
    } finally {
      if (!_disposed) await rfid.stop();
    }
  }

  void _handleStageChange(MobileDrawerStage? prev, MobileDrawerStage next) {
    // Çekmece açıkken RFID okunmaz (#420). Açılış anında önceki bir taramadan
    // kalan inventory varsa durdurulur.
    if (next is MobileDrawerOpened && prev is! MobileDrawerOpened) {
      unawaited(ref.read(rfidScanSessionProvider.notifier).stop());
    }
    _onStage?.call(prev, next);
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
