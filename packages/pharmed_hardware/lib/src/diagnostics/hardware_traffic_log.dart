// [SWREQ-HW-DIAG-001] [IEC 62304 §5.5]
// Donanım trafiği halka tamponu (#344).
//
// Seri port (RS485) ve RFID okuyucu ile konuşulan son çerçeveler bellekte
// tutulur. Normal akışta diske ya da sunucuya HİÇBİR ŞEY yazılmaz; donanım
// kaynaklı bir WARN/ERROR loglandığında son çerçeveler kayda `hw` alanı olarak
// eklenir (client: `initAppLogging` → `MedLogger.registerAttachment('hw', …)`).
// Böylece sahada "karta ne
// gönderdik, kart ne döndü" sorusu hatanın kendi kaydından cevaplanır.
//
// Satır biçimi (tek satır, dil bağımsız):
//   16:42:01.123 SER TX  COM3 :Ya262;
//   16:42:01.160 SER RX  COM3 +ok- 37ms
//   16:42:02.180 SER TO  COM3 :TS1031; 1000ms deneme 2/2
//   16:42:02.181 SER DROP COM3 .ok, (komut :Ya262;)
//   16:42:05.004 RFID TX 192.168.1.50:4001 A0 04 01 89 …
//
// Sınıf: Class B

// Katman kuralı (#342): bu dosya pharmed_ui'ye bağımlı değildir; MedLogger'a
// bağlama uygulama tarafında yapılır.

import 'dart:collection';
import 'dart:typed_data';

enum HardwareChannel {
  serial('SER'),
  rfid('RFID');

  const HardwareChannel(this.tag);
  final String tag;
}

/// Çerçeve türü.
enum HardwareFrameKind {
  /// Gönderilen komut.
  tx('TX'),

  /// Komutun yanıtı.
  rx('RX'),

  /// Yanıt gelmedi.
  timeout('TO'),

  /// Gelen veri atıldı (ör. başka komutun geç yanıtı).
  drop('DROP'),

  /// Bağlantı/port olayı (açıldı, kapandı, kurtarma).
  event('EVT');

  const HardwareFrameKind(this.tag);
  final String tag;
}

class HardwareTrafficLog {
  HardwareTrafficLog._();

  /// Uygulama genelinde tek tampon.
  static final HardwareTrafficLog instance = HardwareTrafficLog._();

  /// Kanal başına tutulan en fazla çerçeve.
  static const int capacityPerChannel = 200;

  /// Bir hata kaydına kanal başına eklenen en fazla çerçeve.
  static const int attachPerChannel = 30;

  /// Bu süreden eski çerçeveler hata kaydına eklenmez — hatayla ilgisiz eski trafik.
  static const Duration attachWindow = Duration(minutes: 2);

  /// Tek satırda gösterilen en fazla veri uzunluğu (karakter).
  static const int maxPayloadLength = 160;

  final Map<HardwareChannel, ListQueue<({DateTime at, String line})>> _frames = {
    for (final c in HardwareChannel.values) c: ListQueue(),
  };

  /// Bir çerçeve ekler. [target]: port adı ya da okuyucu adresi.
  /// [elapsed]: komuttan yanıta (ya da zaman aşımına) geçen süre.
  void add(
    HardwareChannel channel,
    HardwareFrameKind kind,
    String payload, {
    String? target,
    Duration? elapsed,
    String? note,
    DateTime? at,
  }) {
    final time = at ?? DateTime.now();
    final text = payload.length > maxPayloadLength
        ? '${payload.substring(0, maxPayloadLength)}…(+${payload.length - maxPayloadLength})'
        : payload;
    final b = StringBuffer()
      ..write(_time(time))
      ..write(' ${channel.tag} ${kind.tag}');
    if (target != null && target.isNotEmpty) b.write(' $target');
    b.write(' ${_visible(text)}');
    if (elapsed != null) b.write(' ${elapsed.inMilliseconds}ms');
    if (note != null && note.isNotEmpty) b.write(' $note');

    final queue = _frames[channel]!;
    queue.addLast((at: time, line: b.toString()));
    while (queue.length > capacityPerChannel) {
      queue.removeFirst();
    }
  }

  /// Baytları hex olarak ekler (RFID gibi ikili protokoller için).
  void addBytes(
    HardwareChannel channel,
    HardwareFrameKind kind,
    List<int> bytes, {
    String? target,
    Duration? elapsed,
    String? note,
  }) {
    add(channel, kind, hex(bytes), target: target, elapsed: elapsed, note: note);
  }

  /// Son çerçeveler, eskiden yeniye. [window] dışındakiler atlanır.
  List<String> recent({HardwareChannel? channel, int? limit, Duration? window, DateTime? now}) {
    final since = window == null ? null : (now ?? DateTime.now()).subtract(window);
    final channels = channel == null ? HardwareChannel.values : [channel];
    final result = <String>[];
    for (final c in channels) {
      final lines = [
        for (final f in _frames[c]!)
          if (since == null || !f.at.isBefore(since)) f.line,
      ];
      final n = limit ?? lines.length;
      result.addAll(lines.length > n ? lines.sublist(lines.length - n) : lines);
    }
    return result;
  }

  /// Hata kaydına eklenecek bölüm: kanal başına son [attachPerChannel]
  /// çerçeve, son [attachWindow] içinden.
  List<String> forAttachment({DateTime? now}) =>
      recent(limit: attachPerChannel, window: attachWindow, now: now);

  void clear() {
    for (final q in _frames.values) {
      q.clear();
    }
  }

  static String hex(List<int> bytes) {
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    return data.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
  }

  /// Kontrol karakterlerini görünür yapar (\r, \n, 0x00 …).
  static String _visible(String s) => s.replaceAllMapped(
    RegExp(r'[\x00-\x1F\x7F]'),
    (m) => switch (m[0]) {
      '\r' => r'\r',
      '\n' => r'\n',
      _ => '\\x${m[0]!.codeUnitAt(0).toRadixString(16).padLeft(2, '0')}',
    },
  );

  static String _time(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}.${t.millisecond.toString().padLeft(3, '0')}';
  }
}
