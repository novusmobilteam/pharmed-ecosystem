import 'package:device_info_plus/device_info_plus.dart';

import 'device_identity_store.dart';

/// Cihaz kimliği. Backend istasyonu bu değerle eşleştirir (login, istasyon,
/// kabin kurulumu, dashboard).
///
/// [SWREQ-CORE-ID-001] Kimlik, ilk açılışta üretilen ve dosyada saklanan bir
/// UUID'dir (bkz. [DeviceIdentityStore], #401). Örn.
/// "B4CD266B-D2B0-4263-ADFA-A0E0F923B123". Gerçek bir MAC değildir; ad
/// backend uçlarıyla uyum için korunur.
///
/// Eskiden işletim sisteminin kimliği okunuyordu (Windows'ta
/// `SQMClient\MachineId`); klonlanmış imajlarda bütün PC'lerde aynı olduğu
/// için bırakıldı. Tanı amaçlı hâlâ [getSystemId] ile okunabilir.
class DeviceInfo {
  static String? _identityOverride;
  static Future<DeviceIdentityResult>? _identity;

  /// [SWREQ-CORE-005] Test cihazı kimliği.
  ///
  /// Bu paket kimin, hangi sürümde override verebileceğine KARAR VERMEZ —
  /// karar uygulamadadır (pharmed-client'ta yalnızca sahte donanımlı test
  /// sürümü, bkz. `DevDeviceIdentity`). null → fiziksel kimlik.
  static void setIdentityOverride(String? value) {
    _identityOverride = (value == null || value.isEmpty) ? null : value;
  }

  static bool get hasIdentityOverride => _identityOverride != null;

  /// Kalıcı cihaz kimliğini çözer (ilk çağrıda dosyadan okur ya da üretir,
  /// sonra aynı sonucu döndürür). Uygulama açılışta çağırıp sonucu loglar.
  /// Hata fırlatmaz.
  static Future<DeviceIdentityResult> initialize() {
    return _identity ??= DeviceIdentityStore.forPlatform().resolve();
  }

  /// Backend'e giden cihaz kimliği: test cihazı seçiliyse onun kimliği,
  /// değilse kalıcı UUID.
  static Future<String> getMacAddress() async {
    final override = _identityOverride;
    if (override != null) return override;
    return (await initialize()).deviceId;
  }

  /// İşletim sisteminin kimliği (Windows: `SQMClient\MachineId`, macOS:
  /// IOPlatformUUID). Klonlanmış imajlarda aynı olabilir — kimlik olarak
  /// KULLANILMAZ, yalnızca tanı/log içindir. Okunamazsa null.
  static Future<String?> getSystemId() async {
    try {
      final data = (await DeviceInfoPlugin().deviceInfo).data;
      final raw = data['systemGUID'] ?? data['deviceId'];
      if (raw == null) return null;
      final value = raw.toString().replaceAll(RegExp(r'^\{|\}$'), '').trim();
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }
}
