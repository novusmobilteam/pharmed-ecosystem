// [SWREQ-CORE-LOG-002] [SWREQ-CAM-023]
// Uygulamanın cihazda kalıcı veri yazdığı klasörler (loglar, kamera kayıtları).
//
//   Windows : %LOCALAPPDATA%\PharMed\…           (kiosk — değişmedi)
//   Hive    : <kök>\hive\client (#346; bkz. client_storage.dart)
//   macOS   : ~/Library/Application Support/PharMed/…, loglar ~/Library/Logs/PharMed
//             (sandbox'ta HOME uygulama container'ını gösterir)
//   Linux   : $XDG_DATA_HOME/PharMed ya da ~/.local/share/PharMed
// Hiçbiri çözülemezse geçici klasöre düşülür (kalıcı değildir).
//
// Sınıf: Class B

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pharmed_data/pharmed_data.dart' show pharmedDataRoot;

// Kök klasör artık pharmed_data'da (manager ve hw-test de kullanır, #346).
export 'package:pharmed_data/pharmed_data.dart' show pharmedDataRoot, pharmedHiveDirectory;

String? _env(String key) {
  final v = Platform.environment[key];
  return v == null || v.isEmpty ? null : v;
}

/// Log dosyalarının klasörü. macOS'ta Console.app'in de gösterdiği standart
/// `~/Library/Logs` altı; diğerlerinde veri kökünün `logs` alt klasörü.
String appLogDirectoryPath() {
  if (Platform.isMacOS) {
    final home = _env('HOME');
    if (home != null) return p.join(home, 'Library', 'Logs', 'PharMed');
  }
  return p.join(pharmedDataRoot(), 'logs');
}

/// Klasörü işletim sisteminin dosya yöneticisinde açar (yoksa oluşturur).
/// Hata fırlatmaz; açılamazsa false döner.
Future<bool> revealInFileManager(String path) async {
  try {
    await Directory(path).create(recursive: true);
    final command = Platform.isWindows ? 'explorer' : (Platform.isMacOS ? 'open' : 'xdg-open');
    await Process.run(command, [path]);
    return true;
  } catch (_) {
    return false;
  }
}
