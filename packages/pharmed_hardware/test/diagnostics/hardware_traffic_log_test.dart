// [SWREQ-HW-DIAG-001] HardwareTrafficLog birim testleri (#344).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_hardware/src/diagnostics/hardware_traffic_log.dart';

void main() {
  final log = HardwareTrafficLog.instance;
  setUp(log.clear);

  test('satır biçimi: saat, kanal, tür, hedef, veri, süre, not', () {
    log.add(
      HardwareChannel.serial,
      HardwareFrameKind.rx,
      '+ok-',
      target: 'COM3',
      elapsed: const Duration(milliseconds: 37),
      at: DateTime(2026, 12, 2, 16, 42, 1, 160),
    );
    expect(log.recent(), ['16:42:01.160 SER RX COM3 +ok- 37ms']);
  });

  test('kontrol karakterleri görünür yazılır, uzun veri kısaltılır', () {
    log.add(HardwareChannel.serial, HardwareFrameKind.tx, ':Ya262;\r\n\x00', at: DateTime(2026));
    expect(log.recent().single, endsWith(r':Ya262;\r\n\x00'));

    log.add(HardwareChannel.serial, HardwareFrameKind.rx, 'x' * 500, at: DateTime(2026));
    expect(log.recent().last, contains('…(+${500 - HardwareTrafficLog.maxPayloadLength})'));
  });

  test('ikili veri hex yazılır', () {
    log.addBytes(HardwareChannel.rfid, HardwareFrameKind.tx, [0xA0, 0x04, 0x01], target: '10.0.0.5:4001');
    expect(log.recent(channel: HardwareChannel.rfid).single, endsWith('RFID TX 10.0.0.5:4001 A0 04 01'));
  });

  test('kanal başına kapasite aşılınca en eskiler düşer', () {
    for (var i = 0; i < HardwareTrafficLog.capacityPerChannel + 5; i++) {
      log.add(HardwareChannel.serial, HardwareFrameKind.tx, 'c$i');
    }
    log.add(HardwareChannel.rfid, HardwareFrameKind.tx, 'r0');
    final serial = log.recent(channel: HardwareChannel.serial);
    expect(serial.length, HardwareTrafficLog.capacityPerChannel);
    expect(serial.first, endsWith(' c5'));
    expect(log.recent(channel: HardwareChannel.rfid), hasLength(1));
  });

  test('hata ekine yalnız pencere içindeki son çerçeveler girer', () {
    final now = DateTime(2026, 12, 2, 12);
    log.add(HardwareChannel.serial, HardwareFrameKind.tx, 'eski', at: now.subtract(const Duration(minutes: 5)));
    for (var i = 0; i < HardwareTrafficLog.attachPerChannel + 3; i++) {
      log.add(HardwareChannel.serial, HardwareFrameKind.tx, 'yeni$i', at: now.subtract(const Duration(seconds: 10)));
    }
    final attached = log.forAttachment(now: now);
    expect(attached, hasLength(HardwareTrafficLog.attachPerChannel));
    expect(attached.any((l) => l.contains('eski')), isFalse);
    expect(attached.last, endsWith('yeni${HardwareTrafficLog.attachPerChannel + 2}'));
  });
}
