// [SWREQ-CORE-005] [SWREQ-DATA-STORE-001] [IEC 62304 §5.5]
// Yerel deponun (Hive) açılışı. Bütün main_*.dart dosyaları bunu kullanır.
//
// Klasör (#346): %LOCALAPPDATA%\PharMed\hive\client (bkz. pharmedHiveDirectory).
// Eskiden Belgeler klasörüydü ve manager ile aynı kutuları paylaşıyordu (#39);
// ilk açılışta eski konumdaki ayar / kabin / kamera kutuları kopyalanır, düz
// metin token kutuları eski konumdan silinir.
//
// Test cihazı seçiliyse (yalnızca bilgisayar test sürümü) Hive o cihazın kendi
// klasöründe açılır; taşıma yapılmaz.
//
// Token ve kullanıcı kutuları güvenli depodaki anahtarla şifrelenir
// ([ClientStorage.authCipher]).
//
// Loglama kurulduktan sonra, runApp'ten önce çağrılır.
//
// Sınıf: Class B

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../dev_identity/dev_device_identity.dart';

/// Client'ın Hive kutuları: eski konumdan (Belgeler) taşınanlar.
const clientMigratedBoxes = {
  'app_settings',
  'camera_devices',
  'recording_outbox',
  'cabin_cache',
  'drawer_slot_cache',
  'drawer_unit_cache',
  'cabin_meta_cache',
  'cabin_stock_cache',
};

/// Düz metin token içeren eski kutular: taşınmaz, eski konumdan silinir.
const clientLegacyAuthBoxes = {'client_auth_token', 'client_auth_user'};

abstract final class ClientStorage {
  /// Token/kullanıcı kutularının şifresi. [initClientStorage] sonrası dolar;
  /// güvenli depo okunamazsa null (şifresiz).
  static HiveCipher? authCipher;
}

Future<void> initClientStorage() async {
  final devHiveDir = await DevDeviceIdentity.bootstrap();

  String? legacy;
  if (devHiveDir == null) {
    try {
      legacy = (await getApplicationDocumentsDirectory()).path;
    } catch (_) {
      // Bilinçli: Belgeler klasörü yoksa taşınacak eski veri de yoktur.
    }
  }

  final report = await AppHiveStorage.init(
    directory: devHiveDir ?? pharmedHiveDirectory('client'),
    legacyDirectory: legacy,
    migrateBoxes: clientMigratedBoxes,
    deleteFromLegacy: clientLegacyAuthBoxes,
  );
  if (report.errors.isEmpty) {
    MedLogger.info(
      unit: LogUnit.data,
      swreq: 'SWREQ-DATA-STORE-001',
      message: 'Yerel depo açıldı',
      context: report.toLogContext(),
    );
  } else {
    MedLogger.warn(
      unit: LogUnit.data,
      swreq: 'SWREQ-DATA-STORE-001',
      message: 'Yerel depo açıldı; eski konumdan taşımada hata var',
      event: 'storage.migration_error',
      context: report.toLogContext(),
    );
  }

  final key = await SecureHiveKey.load('pharmed.client.hive.authKey');
  ClientStorage.authCipher = key.cipher;
  if (key.error != null) {
    MedLogger.error(
      unit: LogUnit.data,
      swreq: 'SWREQ-DATA-STORE-002',
      message: 'Güvenli depo okunamadı — oturum bilgisi şifresiz saklanacak',
      event: 'storage.secure_key_unavailable',
      error: key.error,
    );
  } else if (key.created) {
    MedLogger.info(unit: LogUnit.data, swreq: 'SWREQ-DATA-STORE-002', message: 'Oturum deposu için yeni anahtar üretildi');
  }
}
