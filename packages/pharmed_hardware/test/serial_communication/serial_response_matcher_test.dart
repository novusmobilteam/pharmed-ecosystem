// [SWREQ-HW-SER-004] SerialResponseMatcher birim testleri (#340).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_hardware/src/serial_communication/serial_response_matcher.dart';

void main() {
  group('SerialResponseMatcher.familyOf', () {
    test('yönetim kartı yanıtları', () {
      expect(SerialResponseMatcher.familyOf('+ok-'), SerialFrameFamily.management);
      expect(SerialResponseMatcher.familyOf('+no-'), SerialFrameFamily.management);
      expect(SerialResponseMatcher.familyOf('+(23.4,45)-'), SerialFrameFamily.management);
    });

    test('çekmece kartı yanıtları', () {
      expect(SerialResponseMatcher.familyOf('.ok,'), SerialFrameFamily.control);
      expect(SerialResponseMatcher.familyOf('.h3,'), SerialFrameFamily.control);
      expect(SerialResponseMatcher.familyOf(' .v05, '), SerialFrameFamily.control);
    });

    test('tepsi kilit kartı yanıtları', () {
      expect(SerialResponseMatcher.familyOf(r'/01ok\'), SerialFrameFamily.trayLock);
    });

    test('bilinmeyen çerçeve null döner', () {
      expect(SerialResponseMatcher.familyOf(''), isNull);
      expect(SerialResponseMatcher.familyOf('ac;'), isNull);
      expect(SerialResponseMatcher.familyOf(':Ya262;'), isNull);
    });
  });

  group('SerialResponseMatcher.matches', () {
    test('kendi ailesinin yanıtını kabul eder', () {
      expect(SerialResponseMatcher.matches(':Ya262;', '+ok-'), isTrue);
      expect(SerialResponseMatcher.matches(':TS1031;', '.h3,'), isTrue);
      expect(SerialResponseMatcher.matches('<i01:1o>', r'/01ok\'), isTrue);
    });

    test('başka ailenin geç gelen yanıtını reddeder', () {
      // Satır seçimi beklenirken önceki çekmece komutunun geç yanıtı.
      expect(SerialResponseMatcher.matches(':Ya262;', '.ok,'), isFalse);
      // Çekmece durumu beklenirken önceki satır seçiminin geç yanıtı.
      expect(SerialResponseMatcher.matches(':TS1031;', '+ok-'), isFalse);
      expect(SerialResponseMatcher.matches('<i01:1o>', '+ok-'), isFalse);
      expect(SerialResponseMatcher.matches(':TO1037;', r'/01ok\'), isFalse);
    });

    test('emin olunamayan durumda kabul eder', () {
      // Kübik komutlarının yanıt çerçevesi belgelenmemiş: denetlenmez.
      expect(SerialResponseMatcher.matches(':ZS1015;', '+ok-'), isTrue);
      expect(SerialResponseMatcher.matches(':ZS1015;', '.ac,'), isTrue);
      // Ailesi çıkarılamayan yanıt.
      expect(SerialResponseMatcher.matches(':Ya262;', 'ok;'), isTrue);
    });
  });
}
