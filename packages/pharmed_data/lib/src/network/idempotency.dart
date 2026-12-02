// [SWREQ-NET-008] [IEC 62304 §5.5]
// Stok değiştiren isteklerde tekrar koruması (#348).
//
// Alım, dolum, sayım, boşaltma, iade, fire/imha gibi istekler sunucuda işlenip
// yanıt geç kalırsa kullanıcı tekrar dener ve stok iki kez değişebilir. Bu
// isteklere `Idempotency-Key` başlığı eklenir:
//
//   * Aynı işlem akışında (MedLogger flow) aynı uca aynı gövdeyle giden istek
//     aynı anahtarı taşır → tekrar denemeyi sunucu tanıyabilir.
//   * Akış yoksa anahtar rastgeledir (yalnızca istek kimliği gibi davranır).
//   * Aynı anahtarlı istek hâlâ yoldaysa ikinci kez gönderilmez; çağıran ilk
//     isteğin sonucunu alır (çift dokunma koruması — sunucu desteği gerekmez).
//
// Sunucu sözleşmesi: docs/backend/idempotency.md
// Sınıf: Class B

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

abstract final class Idempotency {
  /// İstek başlığı.
  static const header = 'Idempotency-Key';

  /// [scope] (işlem akışı kimliği) + yöntem + yol + gövdeden türetilen 32 hex
  /// anahtar. Aynı girdiler her zaman aynı anahtarı verir.
  static String derive({required String scope, required String method, required String path, Object? body}) {
    final input = '$scope\n${method.toUpperCase()}\n$path\n${body == null ? '' : jsonEncode(body)}';
    return sha256.convert(utf8.encode(input)).toString().substring(0, 32);
  }

  static final Random _random = Random.secure();

  /// Akış yokken kullanılan rastgele 32 hex anahtar.
  static String random() => List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  /// Anahtar için [scope] varsa türetir, yoksa rastgele üretir.
  static String keyFor({String? scope, required String method, required String path, Object? body}) =>
      scope == null ? random() : derive(scope: scope, method: method, path: path, body: body);
}

/// Aynı anahtarlı eşzamanlı çağrıları tek isteğe indirir.
class InFlightDeduper {
  final Map<String, Future<Object?>> _inFlight = {};

  /// Yoldaki istek sayısı (test/teşhis için).
  int get pending => _inFlight.length;

  /// [key] için yolda bir istek varsa onun sonucunu döner, yoksa [send]'i
  /// çalıştırır. [onJoined] ikinci çağrı birleştirildiğinde çağrılır.
  Future<T> run<T>(String key, Future<T> Function() send, {void Function()? onJoined}) {
    final existing = _inFlight[key];
    if (existing != null) {
      onJoined?.call();
      return existing.then((v) => v as T);
    }
    final future = send();
    _inFlight[key] = future;
    future.whenComplete(() => _inFlight.remove(key)).ignore();
    return future;
  }
}
