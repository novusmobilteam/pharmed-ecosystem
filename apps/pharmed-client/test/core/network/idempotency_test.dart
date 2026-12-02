// [SWREQ-NET-008] Stok değiştiren isteklerde Idempotency-Key ve çift gönderim koruması (#348).

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// İsteği ağa çıkarmadan yanıtlar, gördüğü anahtarları kaydeder.
class _Recorder extends Interceptor {
  final List<String?> keys = [];

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    keys.add(options.headers[Idempotency.header] as String?);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    handler.resolve(Response(requestOptions: options, statusCode: 200, data: {'isSuccess': true, 'data': true}));
  }
}

class _Source extends BaseRemoteDataSource {
  _Source({required super.apiManager});

  @override
  String get logSwreq => 'SWREQ-NET-008';

  @override
  String get logUnit => LogUnit.net;

  Future<Result<void>> mutate(Object body, {bool idempotent = true}) => postRequest(
    path: '/Stock/mutate',
    body: body,
    idempotent: idempotent,
    parser: BaseRemoteDataSource.voidParser(),
  );
}

void main() {
  group('Idempotency', () {
    test('aynı girdiler aynı anahtarı, farklı gövde farklı anahtarı verir', () {
      String k(Object body) => Idempotency.derive(scope: 'f1', method: 'post', path: '/a', body: body);
      expect(k({'q': 1}), k({'q': 1}));
      expect(k({'q': 1}), hasLength(32));
      expect(k({'q': 1}), isNot(k({'q': 2})));
      expect(
        Idempotency.derive(scope: 'f1', method: 'POST', path: '/a'),
        isNot(Idempotency.derive(scope: 'f2', method: 'POST', path: '/a')),
      );
    });

    test('akış yoksa rastgele anahtar', () {
      final a = Idempotency.keyFor(method: 'POST', path: '/a');
      expect(a, hasLength(32));
      expect(a, isNot(Idempotency.keyFor(method: 'POST', path: '/a')));
    });
  });

  group('BaseRemoteDataSource idempotent', () {
    late _Recorder recorder;
    late _Source source;

    setUp(() {
      recorder = _Recorder();
      source = _Source(
        apiManager: APIManager(baseUrl: 'http://test.local', tokenProvider: TokenHolder(), extraInterceptors: [recorder]),
      );
    });

    tearDown(() => MedLogger.endFlow('test'));

    test('aynı istek yoldayken ikinci kez gönderilmez', () async {
      MedLogger.beginFlow('refill');
      final results = await Future.wait([source.mutate({'q': 1}), source.mutate({'q': 1})]);
      expect(results.every((r) => r.isSuccess), isTrue);
      expect(recorder.keys, hasLength(1));
    });

    test('aynı akışta tekrar deneme aynı anahtarla gider', () async {
      MedLogger.beginFlow('refill');
      await source.mutate({'q': 1});
      await source.mutate({'q': 1});
      await source.mutate({'q': 2});
      expect(recorder.keys, hasLength(3));
      expect(recorder.keys[0], recorder.keys[1]);
      expect(recorder.keys[2], isNot(recorder.keys[0]));
    });

    test('yeni akış yeni anahtar', () async {
      MedLogger.beginFlow('refill');
      await source.mutate({'q': 1});
      MedLogger.beginFlow('refill');
      await source.mutate({'q': 1});
      expect(recorder.keys[0], isNot(recorder.keys[1]));
    });

    test('işaretsiz istek başlık taşımaz', () async {
      await source.mutate({'q': 1}, idempotent: false);
      expect(recorder.keys.single, isNull);
    });
  });
}
