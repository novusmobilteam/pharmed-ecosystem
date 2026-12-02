// [SWREQ-CAM-062] [IEC 62304 §5.5]
// Hikvision ISAPI etkinleştirme şifrelemesi. Kamera ilk şifreyi düz metin
// kabul etmez:
//   1. İstemci RSA-1024 anahtar çifti üretir; açık anahtarın modülünü
//      `base64(hex(n))` olarak POST /ISAPI/Security/challenge ile gönderir.
//   2. Kamera rastgele bir anahtar metni (32 hex karakter) üretir, açık
//      anahtarla (PKCS#1 v1.5) şifreler ve `base64(hex(şifreli))` döner.
//   3. İstemci özel anahtarla çözer. Anahtar metninin hex çözümü (16 bayt)
//      AES-128 anahtarıdır.
//   4. Gönderilen değer: base64(hex(AES-ECB(anahtarMetni[0:16]) +
//      AES-ECB(şifre, 16 bayta sıfırla doldurulmuş))).
// Kaynak: Hikvision ISAPI geliştirici kılavuzu "Directly Activate Device" ve
// sahada kullanılan açık kaynak toplu kurulum betikleriyle aynı biçim.
// Sınıf: Class B

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

class HikvisionActivationCrypto {
  HikvisionActivationCrypto(this._privateKey, this._modulus);

  /// Yeni RSA-1024 anahtar çifti üretir. CPU'da ~yüz ms sürebilir; UI
  /// iş parçacığında değil `Isolate.run` içinde çağırın.
  factory HikvisionActivationCrypto.generate({Random? seedSource}) {
    final source = seedSource ?? Random.secure();
    final secureRandom = FortunaRandom()
      ..seed(KeyParameter(Uint8List.fromList(List.generate(32, (_) => source.nextInt(256)))));
    final generator = RSAKeyGenerator()
      ..init(ParametersWithRandom(RSAKeyGeneratorParameters(BigInt.from(65537), 1024, 64), secureRandom));
    final pair = generator.generateKeyPair();
    final publicKey = pair.publicKey as RSAPublicKey;
    return HikvisionActivationCrypto(pair.privateKey as RSAPrivateKey, publicKey.modulus!);
  }

  final RSAPrivateKey _privateKey;
  final BigInt _modulus;

  /// `<PublicKey><key>` içeriği.
  String get publicKeyPayload {
    var hex = _modulus.toRadixString(16);
    if (hex.length.isOdd) hex = '0$hex';
    return base64.encode(ascii.encode(hex));
  }

  /// `<Challenge><key>` içeriğini çözer; 32 karakterlik anahtar metnini döner.
  /// Biçim beklenen gibi değilse [FormatException].
  String decryptChallenge(String challengeKey) {
    final hexText = ascii.decode(base64.decode(challengeKey.trim())).trim();
    final engine = PKCS1Encoding(RSAEngine())..init(false, PrivateKeyParameter<RSAPrivateKey>(_privateKey));
    final plain = engine.process(hexToBytes(hexText));
    if (plain.length < 32) throw const FormatException('Challenge anahtarı kısa');
    final keyText = ascii.decode(plain.sublist(plain.length - 32));
    if (!RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(keyText)) {
      throw const FormatException('Challenge anahtarı hex değil');
    }
    return keyText;
  }

  /// `<ActivateInfo><password>` içeriği. [password] en fazla 16 ASCII karakter.
  static String encryptPassword(String randomKeyText, String password) {
    final passwordBytes = ascii.encode(password);
    if (passwordBytes.length > 16) throw ArgumentError.value(password.length, 'password', 'En fazla 16 karakter');

    final aes = AESEngine()..init(true, KeyParameter(hexToBytes(randomKeyText)));
    Uint8List block(List<int> input) {
      final inBlock = Uint8List(16)..setRange(0, input.length, input);
      final out = Uint8List(16);
      aes.processBlock(inBlock, 0, out, 0);
      return out;
    }

    final encrypted = [...block(ascii.encode(randomKeyText.substring(0, 16))), ...block(passwordBytes)];
    return base64.encode(ascii.encode(bytesToHex(encrypted)));
  }

  static Uint8List hexToBytes(String hex) {
    final clean = hex.trim();
    if (clean.length.isOdd || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(clean)) {
      throw const FormatException('Geçersiz hex');
    }
    return Uint8List.fromList([
      for (var i = 0; i < clean.length; i += 2) int.parse(clean.substring(i, i + 2), radix: 16),
    ]);
  }

  static String bytesToHex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
