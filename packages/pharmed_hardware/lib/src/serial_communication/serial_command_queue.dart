// [SWREQ-HW-SER-003] [IEC 62304 §5.5]
// RS485 hattı için FIFO komut kuyruğu.
//
// Hat yarı-dupleks ve tektir: aynı anda yalnızca bir komut gönderilip
// yanıtı beklenebilir. Bu kuyruk komutları geliş sırasıyla tek tek çalıştırır.
//
// Eski yaklaşımdan (bayrak + 50 ms yoklama, 5 sn sonra kilidi zorla kırma)
// farkları:
//   • Sıra garantisi: önce gelen önce çalışır, yoklama yarışı yoktur.
//   • Süren komut asla kesilmez. Sırada çok bekleyen çağıran kendisi
//     [SerialQueueTimeoutException] ile sıradan çıkar; hattaki komut ve
//     arkasındaki sıra etkilenmez.
//
// Saf Dart'tır; seri porta dokunmaz, birim testiyle doğrulanır.
//
// Sınıf: Class B

import 'dart:async';

/// Sırada beklerken süre doldu; komut hiç gönderilmedi.
class SerialQueueTimeoutException implements Exception {
  const SerialQueueTimeoutException(this.waited, this.queuedAhead);

  /// Ne kadar beklendi.
  final Duration waited;

  /// Sıraya girildiği anda önde bekleyen (çalışan dahil) iş sayısı.
  final int queuedAhead;

  @override
  String toString() => 'SerialQueueTimeoutException(waited: $waited, queuedAhead: $queuedAhead)';
}

class SerialCommandQueue {
  /// Son sıraya girenin bitiş sinyali; yeni gelen bunu bekler.
  Future<void> _tail = Future<void>.value();

  int _pending = 0;

  /// Çalışan + sırada bekleyen iş sayısı.
  int get pending => _pending;

  /// Hatta çalışan ya da sırada bekleyen iş var mı?
  bool get isBusy => _pending > 0;

  /// [action]'ı sırası gelince çalıştırır ve sonucunu döner.
  ///
  /// [waitTimeout] verilirse ve sıra bu sürede gelmezse [action] hiç
  /// çalıştırılmadan [SerialQueueTimeoutException] fırlatılır. Bu durumda
  /// arkadaki işler, önümüzdeki iş bitince sıralarını normal şekilde alır.
  ///
  /// [action] hata fırlatsa da sıra bir sonrakine geçer.
  Future<T> run<T>(Future<T> Function() action, {Duration? waitTimeout}) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    final queuedAhead = _pending;
    _pending++;

    if (waitTimeout != null) {
      try {
        await previous.timeout(waitTimeout);
      } on TimeoutException {
        _pending--;
        // Sıradan çıkıyoruz ama zinciri koparmıyoruz: arkamızdakiler,
        // önümüzdeki iş bitince devam etsin.
        unawaited(previous.whenComplete(done.complete));
        throw SerialQueueTimeoutException(waitTimeout, queuedAhead);
      }
    } else {
      await previous;
    }

    try {
      return await action();
    } finally {
      _pending--;
      done.complete();
    }
  }
}
