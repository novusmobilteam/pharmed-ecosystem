// [SWREQ-CORE-ID-001] [IEC 62304 §5.5]
// Cihaz kimliği: ilk açılışta üretilen, dosyada saklanan UUID (#401).
//
// Neden: Eskiden kimlik işletim sisteminden okunuyordu (Windows'ta
// `SQMClient\MachineId`). Bu değer Windows kurulumunda üretilir ve klonlanmış
// imajlarda bütün PC'lerde AYNIDIR. Backend istasyonu bu kimlikle eşleştirdiği
// için klon PC'ler birbirinin istasyonuna/kabinine yönlendiriliyordu.
//
// Kurallar:
//   • Kimlik bir kez üretilir, dosyaya yazılır, sonraki açılışlarda okunur.
//   • Windows'ta dosyaya üretildiği bilgisayarın adı da yazılır. Dosya başka
//     adlı bir bilgisayarda bulunursa (imajla taşınmıştır) kimlik YENİDEN
//     üretilir: yanlış istasyona sessizce bağlanmaktansa kurulum sihirbazının
//     açılması güvenlidir. macOS'ta ad ağa göre değişebildiği için bakılmaz.
//   • Dosya hiçbir konuma yazılamazsa paylaşılan OS kimliğine DÜŞÜLMEZ;
//     oturumluk kimlik kullanılır ve sonuç [DeviceIdentitySource.volatile]
//     olarak raporlanır (uygulama hata loglar).
//
// Bu dosya loglama yapmaz (pharmed_utils en alt katman); sonucu
// [DeviceIdentityResult] olarak döndürür, uygulama loglar.
//
// Sınıf: Class B

import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Kimliğin nereden geldiği.
enum DeviceIdentitySource {
  /// Var olan dosyadan okundu.
  loaded,

  /// Dosya yoktu, yeni kimlik üretildi.
  created,

  /// Dosya başka bir bilgisayardan (imajla) gelmişti, yeni kimlik üretildi.
  regeneratedHostChanged,

  /// Dosya bozuktu ya da geçersiz kimlik içeriyordu, yeni kimlik üretildi.
  regeneratedInvalid,

  /// Hiçbir konuma yazılamadı; kimlik yalnızca bu oturum için geçerli.
  volatile,
}

class DeviceIdentityResult {
  const DeviceIdentityResult({
    required this.deviceId,
    required this.source,
    this.path,
    this.previousId,
    this.previousHost,
    this.errors = const [],
  });

  final String deviceId;
  final DeviceIdentitySource source;

  /// Kimliğin okunduğu / yazıldığı dosya. [DeviceIdentitySource.volatile]'da null.
  final String? path;

  /// Yeniden üretildiyse dosyadaki eski kimlik.
  final String? previousId;

  /// Bilgisayar değiştiği için yeniden üretildiyse dosyadaki eski bilgisayar adı.
  final String? previousHost;

  /// Okuma/yazma sırasında oluşan, akışı durdurmayan hatalar.
  final List<String> errors;

  bool get isPersistent => source != DeviceIdentitySource.volatile;

  Map<String, dynamic> toLogContext() => {
    'deviceId': deviceId,
    'source': source.name,
    if (path != null) 'path': path,
    if (previousId != null) 'previousId': previousId,
    if (previousHost != null) 'previousHost': previousHost,
    if (errors.isNotEmpty) 'errors': errors,
  };
}

class DeviceIdentityStore {
  /// [directories]: öncelik sırasıyla aday klasörler. Okumada ilk geçerli
  /// dosya kullanılır; yazmada yazılabilen ilk klasör.
  ///
  /// [hostname]: null ise bilgisayar adı kontrolü yapılmaz.
  DeviceIdentityStore({required this.directories, this.hostname, Random? random})
    : _random = random ?? Random.secure();

  /// Çalışılan platformun konumlarıyla.
  factory DeviceIdentityStore.forPlatform() {
    return DeviceIdentityStore(
      directories: platformDirectories(),
      // Windows'ta bilgisayar adı sabittir; macOS'ta ağa göre değişebilir.
      hostname: Platform.isWindows ? _safeHostname() : null,
    );
  }

  static const fileName = 'device-identity.json';

  final List<String> directories;
  final String? hostname;
  final Random _random;

  /// Platformun aday klasörleri (öncelik sırasıyla).
  ///
  ///   Windows : %ProgramData%\PharMed (kullanıcıdan bağımsız),
  ///             %LOCALAPPDATA%\PharMed (ProgramData yazılamazsa)
  ///   macOS   : ~/Library/Application Support/PharMed (sandbox'ta container)
  ///   Linux   : $XDG_DATA_HOME/PharMed ya da ~/.local/share/PharMed
  static List<String> platformDirectories() {
    String? env(String key) {
      final v = Platform.environment[key];
      return v == null || v.isEmpty ? null : v;
    }

    final sep = Platform.pathSeparator;
    String join(String a, List<String> parts) => [a, ...parts].join(sep);

    final dirs = <String>[];
    if (Platform.isWindows) {
      final programData = env('ProgramData') ?? env('PROGRAMDATA');
      final localAppData = env('LOCALAPPDATA');
      if (programData != null) dirs.add(join(programData, ['PharMed']));
      if (localAppData != null) dirs.add(join(localAppData, ['PharMed']));
    } else if (Platform.isMacOS) {
      final home = env('HOME');
      if (home != null) dirs.add(join(home, ['Library', 'Application Support', 'PharMed']));
    } else if (Platform.isLinux) {
      final xdg = env('XDG_DATA_HOME');
      final home = env('HOME');
      if (xdg != null) {
        dirs.add(join(xdg, ['PharMed']));
      } else if (home != null) {
        dirs.add(join(home, ['.local', 'share', 'PharMed']));
      }
    }
    return dirs;
  }

  /// Kimliği okur; yoksa, başka bilgisayardan geldiyse ya da bozuksa üretir.
  /// Hata fırlatmaz.
  Future<DeviceIdentityResult> resolve() async {
    final errors = <String>[];
    String? previousId;
    String? previousHost;
    var reason = DeviceIdentitySource.created;

    for (final dir in directories) {
      final file = File('$dir${Platform.pathSeparator}$fileName');
      try {
        if (!await file.exists()) continue;
        final record = _Record.tryParse(await file.readAsString());
        if (record == null) {
          errors.add('Geçersiz kimlik dosyası: ${file.path}');
          if (reason == DeviceIdentitySource.created) reason = DeviceIdentitySource.regeneratedInvalid;
          continue;
        }
        final host = hostname;
        if (host != null && record.host != null && !_sameHost(record.host!, host)) {
          // İmajla taşınmış dosya: bu kimlik başka bir bilgisayarın. Sonraki
          // konuma da bakılır — bu dosya yazılamadığı için kimlik daha önce
          // orada üretilmiş olabilir.
          previousId ??= record.deviceId;
          previousHost ??= record.host;
          reason = DeviceIdentitySource.regeneratedHostChanged;
          continue;
        }
        return DeviceIdentityResult(
          deviceId: record.deviceId,
          source: DeviceIdentitySource.loaded,
          path: file.path,
          errors: errors,
        );
      } catch (e) {
        errors.add('Kimlik dosyası okunamadı (${file.path}): $e');
      }
    }

    final id = generateUuidV4(_random);
    final record = _Record(deviceId: id, host: hostname, createdAt: DateTime.now().toUtc());
    for (final dir in directories) {
      try {
        final path = await _write(dir, record);
        return DeviceIdentityResult(
          deviceId: id,
          source: reason,
          path: path,
          previousId: previousId,
          previousHost: previousHost,
          errors: errors,
        );
      } catch (e) {
        errors.add('Kimlik dosyası yazılamadı ($dir): $e');
      }
    }

    return DeviceIdentityResult(
      deviceId: id,
      source: DeviceIdentitySource.volatile,
      previousId: previousId,
      previousHost: previousHost,
      errors: errors,
    );
  }

  Future<String> _write(String dir, _Record record) async {
    await Directory(dir).create(recursive: true);
    final file = File('$dir${Platform.pathSeparator}$fileName');
    // Önce geçici dosyaya yaz, sonra taşı: yarım yazılmış kimlik kalmasın.
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(const JsonEncoder.withIndent('  ').convert(record.toJson()), flush: true);
    if (await file.exists()) await file.delete();
    await tmp.rename(file.path);
    return file.path;
  }

  static bool _sameHost(String a, String b) => a.trim().toLowerCase() == b.trim().toLowerCase();

  static String? _safeHostname() {
    try {
      final h = Platform.localHostname.trim();
      return h.isEmpty ? null : h;
    } catch (_) {
      return null;
    }
  }

  static final _uuidPattern = RegExp(r'^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$');

  static bool isValidId(String value) => _uuidPattern.hasMatch(value);

  /// RFC 4122 sürüm 4 UUID, büyük harf (eski kimliklerle aynı biçim).
  static String generateUuidV4([Random? random]) {
    final r = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // sürüm 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 varyantı
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

class _Record {
  const _Record({required this.deviceId, this.host, this.createdAt});

  final String deviceId;
  final String? host;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    if (host != null) 'host': host,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };

  static _Record? tryParse(String text) {
    try {
      final json = jsonDecode(text);
      if (json is! Map) return null;
      final id = json['deviceId'];
      if (id is! String || !DeviceIdentityStore.isValidId(id)) return null;
      final host = json['host'];
      return _Record(
        deviceId: id,
        host: host is String && host.trim().isNotEmpty ? host : null,
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
    } catch (_) {
      return null;
    }
  }
}
