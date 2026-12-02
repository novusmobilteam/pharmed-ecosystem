// [SWREQ-HW-SER-003] SerialCommandQueue birim testleri (#340).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_hardware/src/serial_communication/serial_command_queue.dart';

void main() {
  group('SerialCommandQueue', () {
    test('işleri geliş sırasıyla, birbirine karışmadan çalıştırır', () async {
      final queue = SerialCommandQueue();
      final log = <String>[];

      Future<int> job(int id, int ms) => queue.run(() async {
            log.add('start $id');
            await Future<void>.delayed(Duration(milliseconds: ms));
            log.add('end $id');
            return id;
          });

      final results = await Future.wait([job(1, 30), job(2, 5), job(3, 1)]);

      expect(results, [1, 2, 3]);
      expect(log, ['start 1', 'end 1', 'start 2', 'end 2', 'start 3', 'end 3']);
      expect(queue.isBusy, isFalse);
    });

    test('hata fırlatan iş sırayı kilitlemez', () async {
      final queue = SerialCommandQueue();

      final failing = queue.run<int>(() async => throw StateError('port'));
      final next = queue.run(() async => 42);

      await expectLater(failing, throwsStateError);
      expect(await next, 42);
      expect(queue.pending, 0);
    });

    test('sırada çok bekleyen çağıran hata alır, süren iş kesilmez', () async {
      final queue = SerialCommandQueue();
      final release = Completer<void>();
      var longFinished = false;

      final long = queue.run(() async {
        await release.future;
        longFinished = true;
        return 'uzun';
      });

      final impatient = queue.run(() async => 'gönderilmemeli', waitTimeout: const Duration(milliseconds: 20));

      await expectLater(
        impatient,
        throwsA(isA<SerialQueueTimeoutException>().having((e) => e.queuedAhead, 'queuedAhead', 1)),
      );
      expect(longFinished, isFalse, reason: 'hattaki komut zorla kesilmemeli');

      release.complete();
      expect(await long, 'uzun');
      expect(longFinished, isTrue);
    });

    test('sıradan çıkan bekleyen, arkasındakilerin sırasını bozmaz', () async {
      final queue = SerialCommandQueue();
      final release = Completer<void>();
      final log = <String>[];

      final first = queue.run(() async {
        await release.future;
        log.add('first');
      });
      final quitter = queue.run(() async => log.add('quitter'), waitTimeout: const Duration(milliseconds: 10));
      final third = queue.run(() async => log.add('third'));

      await expectLater(quitter, throwsA(isA<SerialQueueTimeoutException>()));
      // first bitmeden third başlamamalı.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(log, isEmpty);

      release.complete();
      await first;
      await third;
      expect(log, ['first', 'third']);
      expect(queue.pending, 0);
    });

    test('süre içinde sırası gelen iş normal çalışır', () async {
      final queue = SerialCommandQueue();
      final a = queue.run(() async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return 'a';
      });
      final b = queue.run(() async => 'b', waitTimeout: const Duration(seconds: 1));
      expect(await a, 'a');
      expect(await b, 'b');
    });
  });
}
