// [SWTEST-CLI-RFID-SCAN-005] Mobil kabin kapanış doğrulaması ve RSSI hareket algılama (#414).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/rfid/rfid_close_verification.dart';

void main() {
  group('closedDrawerVisible', () {
    test('referans yoksa bilinemez', () {
      expect(closedDrawerVisible(references: const {}, presentNow: {'A'}), isNull);
    });

    test('referansların çoğu okunuyorsa görünür, hepsi kaybolduysa görünmez', () {
      expect(closedDrawerVisible(references: {'A', 'B', 'C'}, presentNow: {'A', 'B'}), isTrue);
      expect(closedDrawerVisible(references: {'A', 'B', 'C'}, presentNow: const {}), isFalse);
    });
  });

  group('detectRssiMoved', () {
    test('ortak kayma düşülür; yalnızca belirgin sapan aday hareket etmiş sayılır', () {
      // Kapanışta tüm etiketler ~5 dB zayıfladı; SEL1 ayrıca 12 dB daha zayıfladı.
      final moved = detectRssiMoved(
        baselineRssi: {'R1': -50, 'R2': -55, 'R3': -60, 'SEL1': -48, 'SEL2': -52},
        currentRssi: {'R1': -55, 'R2': -60, 'R3': -65, 'SEL1': -65, 'SEL2': -58},
        candidates: {'SEL1', 'SEL2'},
        references: {'R1', 'R2', 'R3'},
        thresholdDb: 8,
      );
      expect(moved, {'SEL1'});
    });

    test('yeterli referans yoksa karar verilmez', () {
      final moved = detectRssiMoved(
        baselineRssi: {'R1': -50, 'SEL1': -48},
        currentRssi: {'R1': -50, 'SEL1': -70},
        candidates: {'SEL1'},
        references: {'R1'},
        minReferences: 2,
      );
      expect(moved, isEmpty);
    });

    test('baseline RSSI\'ı olmayan aday değerlendirilmez', () {
      final moved = detectRssiMoved(
        baselineRssi: {'R1': -50, 'R2': -50},
        currentRssi: {'R1': -50, 'R2': -50, 'SEL1': -80},
        candidates: {'SEL1'},
        references: {'R1', 'R2'},
      );
      expect(moved, isEmpty);
    });
  });

  group('resolveIntakeCloseVerification', () {
    test('kapanıştan sonra kaybolan seçili ilaç, çekmece görünürse alındı', () {
      final r = resolveIntakeCloseVerification(
        expectedEpcs: {'SEL1', 'SEL2'},
        baselineEpcs: {'SEL1', 'SEL2', 'R1', 'R2'},
        lostAtClose: {'SEL1'},
        lostNow: {'SEL1', 'SEL2'},
        presentNow: {'R1', 'R2'},
        rssiMotionEnabled: false,
      );
      expect(r.drawerVisible, isTrue);
      expect(r.baselineLostEpcs, {'SEL1', 'SEL2'});
      expect(r.unverifiedEpcs, isEmpty);
    });

    test('kapalı çekmece görünmüyorsa kapanış sonrası kayıplar kabul edilmez', () {
      final r = resolveIntakeCloseVerification(
        expectedEpcs: {'SEL1', 'SEL2'},
        baselineEpcs: {'SEL1', 'SEL2', 'R1', 'R2'},
        lostAtClose: {'SEL1'},
        lostNow: {'SEL1', 'SEL2', 'R1', 'R2'},
        presentNow: const {},
        rssiMotionEnabled: false,
      );
      expect(r.drawerVisible, isFalse);
      // R1/R2 izinsiz çıkış sayılmaz, SEL2 doğrulanamadı.
      expect(r.baselineLostEpcs, {'SEL1'});
      expect(r.unverifiedEpcs, {'SEL2'});
    });

    test('hâlâ okunan seçili ilaç doğrulanamadı; RSSI açıkken belirgin saptıysa alındı', () {
      Set<String> unverified({required bool rssi}) => resolveIntakeCloseVerification(
        expectedEpcs: {'SEL1'},
        baselineEpcs: {'SEL1', 'R1', 'R2'},
        lostAtClose: const {},
        lostNow: const {},
        presentNow: {'SEL1', 'R1', 'R2'},
        baselineRssi: {'SEL1': -50, 'R1': -55, 'R2': -60},
        currentRssi: {'SEL1': -40, 'R1': -56, 'R2': -61},
        rssiMotionEnabled: rssi,
      ).unverifiedEpcs;

      expect(unverified(rssi: false), {'SEL1'});
      expect(unverified(rssi: true), isEmpty);
    });

    test('baseline\'da hiç olmayan seçili ilaç doğrulanamadı listesine girmez (bulunamadı)', () {
      final r = resolveIntakeCloseVerification(
        expectedEpcs: {'SEL1'},
        baselineEpcs: {'R1'},
        lostAtClose: const {},
        lostNow: const {},
        presentNow: {'R1'},
        rssiMotionEnabled: false,
      );
      expect(r.unverifiedEpcs, isEmpty);
    });
  });

  group('resolveRefillCloseVerification', () {
    test('kapanıştan sonra kaybolan hedef doğrulanamadı, kalan hedef yerleştirildi', () {
      final r = resolveRefillCloseVerification(
        expectedEpcs: {'NEW1', 'NEW2'},
        baselineEpcs: {'CAB1', 'CAB2'},
        placedAtClose: {'NEW1', 'NEW2'},
        lostAtClose: const {},
        lostNow: const {},
        presentNow: {'CAB1', 'CAB2', 'NEW1'},
      );
      expect(r.drawerVisible, isTrue);
      expect(r.placedEpcs, {'NEW1'});
      expect(r.unverifiedEpcs, {'NEW2'});
    });

    test('kapalı çekmece görünmüyorsa kapanış anındaki yerleştirmeler kullanılır', () {
      final r = resolveRefillCloseVerification(
        expectedEpcs: {'NEW1'},
        baselineEpcs: {'CAB1', 'CAB2'},
        placedAtClose: {'NEW1'},
        lostAtClose: const {},
        lostNow: {'CAB1', 'CAB2'},
        presentNow: const {},
      );
      expect(r.drawerVisible, isFalse);
      expect(r.placedEpcs, {'NEW1'});
      expect(r.baselineLostEpcs, isEmpty);
      expect(r.unverifiedEpcs, isEmpty);
    });
  });
}
