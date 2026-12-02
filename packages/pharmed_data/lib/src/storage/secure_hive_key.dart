// [SWREQ-DATA-STORE-002] [KVKK] Hive kutularını şifreleyen anahtar (#346).
//
// 32 baytlık AES anahtarı ilk açılışta üretilir ve işletim sisteminin güvenli
// deposunda tutulur (Windows: Kimlik Bilgisi Yöneticisi / DPAPI, macOS:
// Keychain) — Hive dosyasının yanında DURMAZ. Dosya kopyalansa da anahtarsız
// okunamaz.
//
// Güvenli depo okunamazsa (ör. kullanıcı profili bozuk) uygulama açılmaya devam
// eder: şifre olmadan çalışılır ve sonuç [SecureHiveKeyResult.error] ile döner;
// uygulama bunu ERROR olarak loglar.
//
// Sınıf: Class B

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SecureHiveKeyResult {
  const SecureHiveKeyResult({this.cipher, this.created = false, this.error});

  /// null ise kutular şifresiz açılır.
  final HiveAesCipher? cipher;

  /// Anahtar bu açılışta üretildi mi (ilk açılış ya da depo sıfırlanmış).
  final bool created;

  final Object? error;
}

abstract final class SecureHiveKey {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  /// [name] ile saklanan anahtarı okur; yoksa üretip saklar.
  static Future<SecureHiveKeyResult> load(String name) async {
    try {
      final existing = await _storage.read(key: name);
      if (existing != null) {
        final bytes = base64Decode(existing);
        if (bytes.length == 32) return SecureHiveKeyResult(cipher: HiveAesCipher(bytes));
      }
      final key = Hive.generateSecureKey();
      await _storage.write(key: name, value: base64Encode(key));
      return SecureHiveKeyResult(cipher: HiveAesCipher(key), created: true);
    } catch (e) {
      return SecureHiveKeyResult(error: e);
    }
  }
}
