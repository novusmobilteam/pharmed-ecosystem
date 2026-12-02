// [SWREQ-DATA-AUTH-002]
// Access/refresh token ve AppUser bilgisini Hive'da saklar.
// İki ayrı box — token box String (access + refresh ayrı key), user box Map.
// Hive TypeAdapter yazmak yerine Map<String,dynamic> olarak serileştiriyoruz:
// auth verisi basit ve versiyon yönetimi gerekmez.
//
// [SWREQ-DATA-AUTH-006] [KVKK] (#346) [cipher] verilirse iki kutu da AES ile
// şifreli açılır (anahtar uygulamanın güvenli deposunda; client/manager
// `secure_hive_key.dart`). Şifresiz eski bir kutu şifreyle açılamazsa diskten
// silinip boş açılır: kullanıcı bir kez yeniden giriş yapar.
// Sınıf: Class B
// ─────────────────────────────────────────────────────────────────────────────

import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_core/pharmed_core.dart';

abstract interface class IAuthCacheDataSource {
  Future<void> saveToken(String token);
  Future<String?> readToken();

  /// [SWREQ-DATA-AUTH-005] null → refresh token silinir.
  Future<void> saveRefreshToken(String? refreshToken);
  Future<String?> readRefreshToken();
  Future<void> saveUser(AppUser user);
  Future<AppUser?> readUser();
  Future<void> clear();
}

class AuthCacheDataSource implements IAuthCacheDataSource {
  final String boxPrefix;
  String get _tokenBoxName => '${boxPrefix}auth_token';
  String get _userBoxName => '${boxPrefix}auth_user';
  static const _tokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'current_user';

  /// Kutuları şifreleyen anahtar; null ise şifresiz (yalnızca test/mock).
  final HiveCipher? cipher;

  AuthCacheDataSource({this.boxPrefix = '', this.cipher});

  Future<Box<T>> _open<T>(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box<T>(name);
    try {
      return await Hive.openBox<T>(name, encryptionCipher: cipher);
    } catch (_) {
      if (cipher == null) rethrow;
      // Şifresiz eski kutu ya da bozuk dosya: sil ve boş aç.
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox<T>(name, encryptionCipher: cipher);
    }
  }

  @override
  Future<void> saveToken(String token) async {
    final box = await _open<String>(_tokenBoxName);
    await box.put(_tokenKey, token);
  }

  @override
  Future<String?> readToken() async {
    final box = await _open<String>(_tokenBoxName);
    return box.get(_tokenKey);
  }

  @override
  Future<void> saveRefreshToken(String? refreshToken) async {
    final box = await _open<String>(_tokenBoxName);
    if (refreshToken == null || refreshToken.isEmpty) {
      await box.delete(_refreshTokenKey);
    } else {
      await box.put(_refreshTokenKey, refreshToken);
    }
  }

  @override
  Future<String?> readRefreshToken() async {
    final box = await _open<String>(_tokenBoxName);
    return box.get(_refreshTokenKey);
  }

  @override
  Future<void> saveUser(AppUser user) async {
    final box = await _open<dynamic>(_userBoxName);

    await box.put(_userKey, {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'surname': user.surname,
      'fullName': user.fullName,
      'role': user.roleName,
      'roleId': user.roleId,
      'isNotOrdered': user.isNotOrdered,
      'isAdmin': user.isAdmin,
      'canCreateEmergencyPatient': user.canCreateEmergencyPatient,
      'canCollectOverdueMedication': user.canCollectOverdueMedication,
      'stationIds': user.stationIds,
    });
  }

  @override
  Future<AppUser?> readUser() async {
    final box = await _open<dynamic>(_userBoxName);
    final raw = box.get(_userKey);
    if (raw == null) return null;

    final map = Map<String, dynamic>.from(raw as Map);
    return AppUser(
      id: map['id'] as int? ?? 0,
      email: map['email'] as String? ?? '',
      roleId: map['roleId'] as int? ?? 0,
      fullName: map['fullName'] as String? ?? '',
      name: map['name'] as String? ?? '',
      surname: map['surname'] as String? ?? '',
      roleName: map['role'] as String? ?? '',
      isNotOrdered: map['isNotOrdered'] as bool? ?? false,
      isAdmin: map['isAdmin'] as bool? ?? false,
      canCreateEmergencyPatient: map['canCreateEmergencyPatient'] as bool? ?? false,
      canCollectOverdueMedication: map['canCollectOverdueMedication'] as bool? ?? false,
      // Eski cache kayıtlarında alan yoksa boş liste → yetki yok (fail-safe).
      stationIds: (map['stationIds'] as List?)?.whereType<int>().toList() ?? const [],
    );
  }

  @override
  Future<void> clear() async {
    final tokenBox = await _open<String>(_tokenBoxName);
    final userBox = await _open<dynamic>(_userBoxName);
    await Future.wait([tokenBox.clear(), userBox.clear()]);
  }
}
