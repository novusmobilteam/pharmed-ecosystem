// [SWREQ-DATA-STORE-001] [IEC 62304 §5.5] [KVKK]
// Uygulama başına yerel depo (Hive) klasörü ve eski konumdan tek seferlik taşıma (#346).
//
// Eskiden client ve manager `Hive.initFlutter()` ile kullanıcının Belgeler
// klasörüne, AYNI kutu adlarıyla yazıyordu:
//   • iki uygulama aynı makinede açıkken dosya kilidi çakışıyordu (#39),
//   • Belgeler OneDrive ile eşitlenebildiği için token ve kullanıcı bilgisi
//     buluta gidebiliyordu,
//   • loglar ve kayıtlar %LOCALAPPDATA%\PharMed altında, Hive ise Belgeler'deydi.
//
// Artık her uygulamanın kendi klasörü var:
//   Windows : %LOCALAPPDATA%\PharMed\hive\<uygulama>
//   macOS   : ~/Library/Application Support/PharMed/hive/<uygulama>
//   Linux   : $XDG_DATA_HOME/PharMed/hive/<uygulama>
//
// İlk açılışta yeni klasörde bir kutu yoksa ve eski konumda varsa kopyalanır
// (ayarlar, kabin tanımı, kamera listesi kaybolmaz). Eski dosyalar silinmez —
// güncellenmemiş diğer uygulama (ör. aynı makinedeki eski manager) onları
// kullanmaya devam edebilir. İstisna: [deleteFromLegacy]'deki kutular (düz metin
// token) kopyalanmaz, eski konumdan silinir.
//
// Sınıf: Class B

import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;

/// Kalıcı uygulama verisinin kökü (loglar, kayıtlar, Hive).
String pharmedDataRoot() {
  String? env(String key) {
    final v = Platform.environment[key];
    return v == null || v.isEmpty ? null : v;
  }

  if (Platform.isWindows) {
    final base = env('LOCALAPPDATA');
    if (base != null) return p.join(base, 'PharMed');
  } else if (Platform.isMacOS) {
    final home = env('HOME');
    if (home != null) return p.join(home, 'Library', 'Application Support', 'PharMed');
  } else if (Platform.isLinux) {
    final xdg = env('XDG_DATA_HOME');
    if (xdg != null) return p.join(xdg, 'PharMed');
    final home = env('HOME');
    if (home != null) return p.join(home, '.local', 'share', 'PharMed');
  }
  return p.join(Directory.systemTemp.path, 'PharMed');
}

/// Log dosyalarının klasörü (client ve manager ortak; dosya adları uygulamaya
/// göre ayrılır). macOS'ta Console.app'in de gösterdiği `~/Library/Logs`
/// altı; diğerlerinde veri kökünün `logs` alt klasörü.
String pharmedLogDirectory() {
  final home = Platform.environment['HOME'];
  if (Platform.isMacOS && home != null && home.isNotEmpty) return p.join(home, 'Library', 'Logs', 'PharMed');
  return p.join(pharmedDataRoot(), 'logs');
}

/// Bir uygulamanın Hive klasörü: `<pharmedDataRoot>/hive/<app>`.
String pharmedHiveDirectory(String app) => p.join(pharmedDataRoot(), 'hive', app);

/// [AppHiveStorage.init] sonucu — uygulama loglar.
class HiveStorageReport {
  const HiveStorageReport({
    required this.directory,
    this.legacyDirectory,
    this.copied = const [],
    this.deletedLegacy = const [],
    this.errors = const [],
  });

  final String directory;
  final String? legacyDirectory;

  /// Eski konumdan kopyalanan kutular.
  final List<String> copied;

  /// Eski konumdan silinen kutular (düz metin token).
  final List<String> deletedLegacy;

  /// Taşıma sırasında oluşan, açılışı durdurmayan hatalar.
  final List<String> errors;

  Map<String, dynamic> toLogContext() => {
    'dir': directory,
    if (legacyDirectory != null) 'legacyDir': legacyDirectory,
    if (copied.isNotEmpty) 'copied': copied,
    if (deletedLegacy.isNotEmpty) 'deletedLegacy': deletedLegacy,
    if (errors.isNotEmpty) 'errors': errors,
  };
}

abstract final class AppHiveStorage {
  /// Hive'ı [directory]'de başlatır.
  ///
  /// [legacyDirectory] verilirse, [migrateBoxes]'taki her kutu yeni klasörde
  /// yoksa oradan kopyalanır; [deleteFromLegacy]'deki kutular eski konumdan
  /// silinir. Taşıma hataları açılışı durdurmaz, rapora yazılır.
  static Future<HiveStorageReport> init({
    required String directory,
    String? legacyDirectory,
    Set<String> migrateBoxes = const {},
    Set<String> deleteFromLegacy = const {},
  }) async {
    await Directory(directory).create(recursive: true);

    final copied = <String>[];
    final deleted = <String>[];
    final errors = <String>[];

    final legacy = legacyDirectory;
    if (legacy != null && p.canonicalize(legacy) != p.canonicalize(directory) && Directory(legacy).existsSync()) {
      for (final box in migrateBoxes) {
        final source = File(boxFile(legacy, box));
        final target = File(boxFile(directory, box));
        if (!source.existsSync() || target.existsSync()) continue;
        try {
          await source.copy(target.path);
          copied.add(box);
        } catch (e) {
          errors.add('$box kopyalanamadı: $e');
        }
      }
      for (final box in deleteFromLegacy) {
        for (final path in [boxFile(legacy, box), lockFile(legacy, box)]) {
          final f = File(path);
          if (!f.existsSync()) continue;
          try {
            await f.delete();
            if (path.endsWith('.hive')) deleted.add(box);
          } catch (e) {
            errors.add('$box silinemedi: $e');
          }
        }
      }
    }

    Hive.init(directory);
    return HiveStorageReport(
      directory: directory,
      legacyDirectory: legacy,
      copied: copied,
      deletedLegacy: deleted,
      errors: errors,
    );
  }

  /// Hive kutu dosyası (Hive kutu adlarını küçük harfe çevirir).
  static String boxFile(String dir, String box) => p.join(dir, '${box.toLowerCase()}.hive');

  static String lockFile(String dir, String box) => p.join(dir, '${box.toLowerCase()}.lock');
}
