// [SWREQ-CAM-060] [IEC 62304 §5.5]
// Kamera kurulumu: ağda bulma, etkinleştirme (ilk şifre), kayıt hesabı ve IP.
// Teknisyen SADP / kamera web arayüzü kullanmadan kurulumu Kabin Dizayn
// ekranından tamamlar. Gerçek uygulama: pharmed_hardware
// (HikvisionCameraSetupService).
// Sınıf: Class B

import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// Kameranın HTTP (ISAPI) adresi.
class CameraEndpoint extends Equatable {
  const CameraEndpoint(this.host, {this.httpPort = 80});

  final String host;
  final int httpPort;

  @override
  List<Object?> get props => [host, httpPort];

  @override
  String toString() => httpPort == 80 ? host : '$host:$httpPort';
}

/// Kamera hesabı. [toString] şifreyi hiçbir zaman yazmaz. [SWREQ-CAM-005]
class CameraCredentials {
  const CameraCredentials(this.username, this.password);

  final String username;
  final String password;

  @override
  String toString() => 'CameraCredentials($username, ***)';
}

/// Ağda bulunan (SADP cevabı veren) kamera.
class DiscoveredCamera extends Equatable {
  const DiscoveredCamera({
    required this.ipAddress,
    required this.macAddress,
    required this.activated,
    this.subnetMask,
    this.gateway,
    this.model,
    this.serialNumber,
    this.firmwareVersion,
    this.httpPort = 80,
    this.dhcp = false,
    this.reachable = true,
  });

  final String ipAddress;

  /// Büyük harf, `-` ayraçlı (ör. `BC-BA-C2-11-22-33`). Kameranın kalıcı kimliği.
  final String macAddress;

  /// false → kamera fabrika ayarında, şifresi yok; önce etkinleştirilmeli.
  final bool activated;
  final String? subnetMask;
  final String? gateway;

  /// Ör. `DS-2CD1323G2-LIUF`.
  final String? model;
  final String? serialNumber;
  final String? firmwareVersion;
  final int httpPort;
  final bool dhcp;

  /// false → kamera bu bilgisayarın ağ kartlarından hiçbiriyle aynı alt ağda
  /// değil; HTTP ile ulaşılamaz (etkinleştirme/IP için PC'ye aynı alt ağdan
  /// bir adres verilmeli ya da kamera ikinci ağ kartına bağlanmalı).
  final bool reachable;

  CameraEndpoint get endpoint => CameraEndpoint(ipAddress, httpPort: httpPort);

  @override
  List<Object?> get props => [ipAddress, macAddress, activated, subnetMask, gateway, model, serialNumber, httpPort, dhcp, reachable];
}

enum CameraActivationState { activated, notActivated }

/// Kayıt hesabı hazırlandığında ne yapıldı.
enum CameraRecordingAccountResult { created, updated }

/// Kamera kurulum işlemleri. Hata durumunda [CameraSetupException] döner.
abstract interface class ICameraSetupService {
  /// Yerel ağdaki kameraları arar. Hiç kamera yoksa boş liste (hata değil).
  Future<Result<List<DiscoveredCamera>>> discover({Duration timeout = const Duration(seconds: 3)});

  /// Kimlik doğrulama gerektirmez. Kamera cevap vermezse `unreachable`.
  Future<Result<CameraActivationState>> activationState(CameraEndpoint endpoint);

  /// Fabrika ayarındaki kameraya yönetici (`admin`) şifresini belirler.
  Future<Result<void>> activate(CameraEndpoint endpoint, String adminPassword);

  /// Yalnızca canlı izleme yetkili (Viewer) [username] hesabını açar; hesap
  /// zaten varsa şifresini [password] yapar. [admin] yönetici hesabı olmalı;
  /// değilse `userManagementDenied`.
  Future<Result<CameraRecordingAccountResult>> ensureRecordingAccount(
    CameraEndpoint endpoint,
    CameraCredentials admin, {
    required String username,
    required String password,
  });

  /// Kameranın IP adresini [newIp] yapar (statik), gerekiyorsa yeniden
  /// başlatır ve yeni adreste cevap verene kadar bekler (en fazla [timeout]).
  Future<Result<void>> changeIpAddress(
    CameraEndpoint endpoint,
    CameraCredentials admin,
    String newIp, {
    Duration timeout = const Duration(minutes: 2),
  });
}

/// Hikvision şifre kuralı (etkinleştirme ve hesap şifreleri için).
/// 8-16 karakter, yalnızca ASCII; rakam, küçük harf, büyük harf ve özel
/// karakterden en az ikisi; kullanıcı adını içeremez. [SWREQ-CAM-061]
class CameraPasswordPolicy {
  const CameraPasswordPolicy();

  static const minLength = 8;
  static const maxLength = 16;
  static final _ascii = RegExp(r'^[\x21-\x7E]*$');

  bool lengthOk(String p) => p.length >= minLength && p.length <= maxLength;

  /// Boşluk ve ASCII dışı karakter (ör. Türkçe harfler) kabul edilmez.
  bool charactersOk(String p) => _ascii.hasMatch(p);

  int characterKinds(String p) => [
    RegExp(r'\d'),
    RegExp('[a-z]'),
    RegExp('[A-Z]'),
    RegExp(r'[^\da-zA-Z]'),
  ].where((r) => r.hasMatch(p)).length;

  bool varietyOk(String p) => characterKinds(p) >= 2;

  bool notContainsUsername(String p, String username) =>
      username.isEmpty || !p.toLowerCase().contains(username.toLowerCase());

  bool isValid(String p, {String username = 'admin'}) =>
      lengthOk(p) && charactersOk(p) && varietyOk(p) && notContainsUsername(p, username);

  /// Kayıt hesabı için güçlü şifre: 16 karakter, büyük + küçük harf + rakam.
  /// Özel karakter yok (RTSP adresinde kodlama derdi çıkarmasın); karışık
  /// görünen karakterler (0/O, 1/l/I) dışarıda. Kimse görmez, yazmaz.
  String generate({Random? random}) {
    final r = random ?? Random.secure();
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghijkmnpqrstuvwxyz';
    const digits = '23456789';
    const all = upper + lower + digits;
    String pick(String set) => set[r.nextInt(set.length)];
    final chars = [pick(upper), pick(lower), pick(digits), for (var i = 0; i < maxLength - 3; i++) pick(all)]..shuffle(r);
    return chars.join();
  }
}
