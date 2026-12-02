// [SWREQ-CORE-LOG-005] İşlem akışı (flow) korelasyonu (#343).

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/hardware.dart';
import 'package:pharmed_client/core/logging/shipping/shipping.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _CaptureSink implements LogSink {
  final entries = <LogEntry>[];
  @override
  void write(LogEntry entry) => entries.add(entry);
}

class _NoopRequestHandler extends RequestInterceptorHandler {
  @override
  void next(RequestOptions requestOptions) {}
}

void main() {
  late _CaptureSink sink;

  setUp(() {
    sink = _CaptureSink();
    MedLogger.addSink(sink);
  });

  tearDown(() {
    // Testler birbirini etkilemesin.
    MedLogger.endFlow('test');
  });

  group('MedLogger akışı', () {
    test('akış boyunca yazılan her kayıt aynı flowId\'yi taşır', () {
      final id = MedLogger.beginFlow('intake', context: {'jobs': 2});
      MedLogger.info(unit: 'SW-UNIT-TEST', swreq: 'S', message: 'adım 1');
      MedLogger.warn(unit: 'SW-UNIT-TEST', swreq: 'S', message: 'adım 2');
      MedLogger.endFlow('completed');
      MedLogger.info(unit: 'SW-UNIT-TEST', swreq: 'S', message: 'akış dışı');

      final inFlow = sink.entries.where((e) => e.flowId == id).map((e) => e.message).toList();
      expect(inFlow, ['İşlem başladı: intake', 'adım 1', 'adım 2', 'İşlem bitti: intake']);
      expect(sink.entries.last.flowId, isNull);
      expect(sink.entries.last.session?['flow'], isNull);
      expect(sink.entries[1].session?['flow'], 'intake');
    });

    test('bitiş kaydı sonucu ve süreyi içerir', () {
      MedLogger.beginFlow('refill');
      MedLogger.endFlow('stoppedByUser');
      final end = sink.entries.last;
      expect(end.message, 'İşlem bitti: refill');
      expect(end.context?['result'], 'stoppedByUser');
      expect(end.context?['sureMs'], isA<int>());
    });

    test('yeni akış, süreni superseded ile kapatır', () {
      final first = MedLogger.beginFlow('mobileRefill');
      final second = MedLogger.beginFlow('mobileRefill');
      expect(second, isNot(first));
      final closed = sink.entries.firstWhere((e) => e.message.startsWith('İşlem bitti'));
      expect(closed.flowId, first);
      expect(closed.context?['result'], 'superseded');
      expect(MedLogger.currentFlowId, second);
    });

    test('biten akış kısa süre recentFlowId olarak kalır', () {
      final id = MedLogger.beginFlow('census');
      MedLogger.endFlow('abortedAfterError');
      expect(MedLogger.currentFlowId, isNull);
      expect(MedLogger.recentFlowId, id);
    });

    test('endFlow akış yokken bir şey yapmaz', () {
      MedLogger.endFlow('completed');
      MedLogger.endFlow('completed');
      expect(sink.entries.where((e) => e.message.startsWith('İşlem bitti')), isEmpty);
    });

    test('kısa referans 8 büyük hex karakter', () {
      expect(MedLogger.shortRef('7c1e2f9a-0b3d-4c5e-8f60-1a2b3c4d5e6f'), '7C1E2F9A');
      expect(MedLogger.newId(), matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
      expect(MedLogger.newId(hexLength: 16), matches(RegExp(r'^[0-9a-f]{16}$')));
    });
  });

  group('Log gönderimi', () {
    test('flowId correlationId alanına yazılır', () {
      final id = MedLogger.beginFlow('intake');
      MedLogger.warn(unit: 'SW-UNIT-TEST', swreq: 'S', message: 'x');
      final json = DeviceLogMapper.toJson(sink.entries.last, appRunId: 'run-1')!;
      expect(json['correlationId'], id);
    });

    test('akış dışı kayıtta correlationId yoktur', () {
      MedLogger.warn(unit: 'SW-UNIT-TEST', swreq: 'S', message: 'x');
      final json = DeviceLogMapper.toJson(sink.entries.last, appRunId: 'run-1')!;
      expect(json.containsKey('correlationId'), isFalse);
    });
  });

  group('NetworkLogInterceptor başlıkları', () {
    test('her istek tekil X-Request-Id taşır; akış varsa X-Flow-Id eklenir', () {
      final interceptor = NetworkLogInterceptor();

      final a = RequestOptions(path: '/a', method: 'GET');
      interceptor.onRequest(a, _NoopRequestHandler());
      expect(a.headers[NetworkLogInterceptor.requestIdHeader], matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(a.headers.containsKey(NetworkLogInterceptor.flowIdHeader), isFalse);

      final flowId = MedLogger.beginFlow('intake');
      final b = RequestOptions(path: '/b', method: 'POST');
      interceptor.onRequest(b, _NoopRequestHandler());
      expect(b.headers[NetworkLogInterceptor.flowIdHeader], flowId);
      expect(b.headers[NetworkLogInterceptor.requestIdHeader], isNot(a.headers[NetworkLogInterceptor.requestIdHeader]));
      expect(NetworkLogInterceptor.requestIdOf(b), b.headers[NetworkLogInterceptor.requestIdHeader]);
    });

    test('yeniden denemede istek kimliği korunur', () {
      final interceptor = NetworkLogInterceptor();
      final o = RequestOptions(path: '/a', method: 'GET');
      interceptor.onRequest(o, _NoopRequestHandler());
      final first = o.headers[NetworkLogInterceptor.requestIdHeader];
      interceptor.onRequest(o, _NoopRequestHandler());
      expect(o.headers[NetworkLogInterceptor.requestIdHeader], first);
    });
  });

  group('Olay kodu ve önceki adımlar', () {
    test('event context\'e yazılır, WARN/ERROR\'da errorType olarak gönderilir', () {
      MedLogger.warn(unit: LogUnit.serial, swreq: 'S', message: 'x', event: 'serial.queue_timeout');
      final warn = sink.entries.last;
      expect(warn.context?['event'], 'serial.queue_timeout');
      expect(DeviceLogMapper.toJson(warn, appRunId: 'run')!['errorType'], 'serial.queue_timeout');

      MedLogger.info(unit: LogUnit.serial, swreq: 'S', message: 'y', event: 'serial.recovery.ok');
      expect(DeviceLogMapper.toJson(sink.entries.last, appRunId: 'run')!.containsKey('errorType'), isFalse);
    });

    test('açık errorType olay kodunun önüne geçer', () {
      MedLogger.error(
        unit: LogUnit.net,
        swreq: 'S',
        message: 'x',
        event: 'net.error.badResponse',
        context: {'errorType': 'ServiceException'},
      );
      expect(DeviceLogMapper.toJson(sink.entries.last, appRunId: 'run')!['errorType'], 'ServiceException');
    });

    test('ikinci hata da önceki adımlarıyla yazılır (tampon boşaltılmaz)', () {
      MedLogger.debug(unit: LogUnit.net, swreq: 'S', message: 'adım-a');
      MedLogger.warn(unit: LogUnit.net, swreq: 'S', message: 'ilk hata');
      MedLogger.error(unit: LogUnit.net, swreq: 'S', message: 'ikinci hata');
      final first = sink.entries[sink.entries.length - 2];
      final second = sink.entries.last;
      expect(first.breadcrumbs?.any((l) => l.contains('adım-a')), isTrue);
      expect(second.breadcrumbs?.any((l) => l.contains('adım-a')), isTrue);
    });

    test('kabin işlemi hatasının olay kodu', () {
      expect(
        const CabinMasterDrawerFailure(failure: MasterDrawerFailure.managerConnectFailed).logEvent,
        'cabin.master_drawer.managerConnectFailed',
      );
      expect(const CabinApiFailure(message: 'x').logEvent, 'cabin.api_failure');
      expect(const CabinApiFailure(message: 'x').logContext, {'message': 'x'});
      expect(
        const CabinValidationFailure(reason: CabinValidationReason.noValidTargets).logEvent,
        'cabin.validation.noValidTargets',
      );
    });
  });

  group('Ek bağlam (attachment)', () {
    tearDown(() => MedLogger.unregisterAttachment('hw-test'));

    test('yalnız kayıtlı birimlerin WARN/ERROR kayıtlarına eklenir', () {
      MedLogger.registerAttachment('hw-test', units: {LogUnit.serial}, provide: () => ['16:42:01.160 SER RX COM3 +ok-']);

      MedLogger.warn(unit: LogUnit.serial, swreq: 'S', message: 'seri hata');
      expect(sink.entries.last.context?['hw-test'], ['16:42:01.160 SER RX COM3 +ok-']);

      MedLogger.info(unit: LogUnit.serial, swreq: 'S', message: 'bilgi');
      expect(sink.entries.last.context?.containsKey('hw-test') ?? false, isFalse);

      MedLogger.error(unit: LogUnit.net, swreq: 'S', message: 'ağ hatası');
      expect(sink.entries.last.context?.containsKey('hw-test') ?? false, isFalse);
    });

    test('boş sonuç ya da sağlayıcı hatası kaydı bozmaz', () {
      MedLogger.registerAttachment('hw-test', units: {LogUnit.serial}, provide: () => const <String>[]);
      MedLogger.warn(unit: LogUnit.serial, swreq: 'S', message: 'a', context: {'x': 1});
      expect(sink.entries.last.context, {'x': 1});

      MedLogger.registerAttachment('hw-test', units: {LogUnit.serial}, provide: () => throw StateError('x'));
      MedLogger.warn(unit: LogUnit.serial, swreq: 'S', message: 'b');
      expect(sink.entries.last.message, 'b');
    });
  });
}
