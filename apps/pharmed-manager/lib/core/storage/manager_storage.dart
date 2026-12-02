// [SWREQ-DATA-STORE-001] [IEC 62304 §5.5]
// Manager'ın yerel deposu (Hive) — #346.
//
// Klasör: %LOCALAPPDATA%\PharMed\hive\manager (bkz. pharmedHiveDirectory).
// Eskiden Belgeler klasörüydü ve client ile aynı kutuları paylaşıyordu; aynı
// makinede ikisi açıkken dosya kilidi çakışıyordu (#39). İlk açılışta eski
// konumdaki kabin önbellek kutuları kopyalanır, düz metin token kutuları eski
// konumdan silinir. Token/kullanıcı kutuları güvenli depodaki anahtarla şifrelenir.
//
// Bütün main_*.dart dosyaları runApp'ten önce çağırır.
//
// Sınıf: Class B

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Eski konumdan taşınan kutular (manager'ın kullandığı önbellekler).
const managerMigratedBoxes = {
  'cabin_cache',
  'drawer_slot_cache',
  'drawer_unit_cache',
  'cabin_meta_cache',
  'cabin_stock_cache',
};

/// Düz metin token içeren eski kutular: taşınmaz, eski konumdan silinir.
const managerLegacyAuthBoxes = {'manager_auth_token', 'manager_auth_user'};

abstract final class ManagerStorage {
  /// Token/kullanıcı kutularının şifresi; güvenli depo okunamazsa null.
  static HiveCipher? authCipher;
}

Future<void> initManagerStorage() async {
  String? legacy;
  try {
    legacy = (await getApplicationDocumentsDirectory()).path;
  } catch (_) {
    // Bilinçli: Belgeler klasörü yoksa taşınacak eski veri de yoktur.
  }

  final report = await AppHiveStorage.init(
    directory: pharmedHiveDirectory('manager'),
    legacyDirectory: legacy,
    migrateBoxes: managerMigratedBoxes,
    deleteFromLegacy: managerLegacyAuthBoxes,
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

  final key = await SecureHiveKey.load('pharmed.manager.hive.authKey');
  ManagerStorage.authCipher = key.cipher;
  if (key.error != null) {
    MedLogger.error(
      unit: LogUnit.data,
      swreq: 'SWREQ-DATA-STORE-002',
      message: 'Güvenli depo okunamadı — oturum bilgisi şifresiz saklanacak',
      event: 'storage.secure_key_unavailable',
      error: key.error,
    );
  }
}
