// [SWTEST-CLI-RFID-SCAN-004] Mobil kabin baseline RFID snapshot ayrımı (#412).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/rfid/rfid_baseline_partition.dart';

void main() {
  group('partitionRfidSnapshot — ilk açılış', () {
    test('dolum hedefi okuma alanındaysa baseline\'a girmez, placed sayılır', () {
      final p = partitionRfidSnapshot(
        observed: {'CAB1', 'CAB2', 'NEW1'},
        cabinEpcs: {'CAB1', 'CAB2'},
        incomingEpcs: {'NEW1', 'NEW2'},
      );

      expect(p.baselineEpcs, {'CAB1', 'CAB2'});
      expect(p.placedEpcs, {'NEW1'});
      expect(p.baselineLostEpcs, isEmpty);
      expect(p.ignoredEpcs, isEmpty);
    });

    test('kabine ait olmayan yakındaki tag yok sayılır', () {
      final p = partitionRfidSnapshot(observed: {'CAB1', 'CART1'}, cabinEpcs: {'CAB1'});

      expect(p.baselineEpcs, {'CAB1'});
      expect(p.placedEpcs, isEmpty);
      expect(p.ignoredEpcs, {'CART1'});
    });

    test('kapsamdaki tag backend listesinde yoksa da baseline\'a girer', () {
      final p = partitionRfidSnapshot(observed: {'SEL1'}, cabinEpcs: const {}, trackedEpcs: {'SEL1'});

      expect(p.baselineEpcs, {'SEL1'});
    });

    test('dolum hedefi kabin listesinde de olsa baseline\'a girmez', () {
      final p = partitionRfidSnapshot(observed: {'NEW1'}, cabinEpcs: {'NEW1'}, incomingEpcs: {'NEW1'});

      expect(p.baselineEpcs, isEmpty);
      expect(p.placedEpcs, {'NEW1'});
    });
  });

  group('partitionRfidSnapshot — reopen', () {
    const previous = RfidBaselinePartition(
      baselineEpcs: {'CAB1', 'CAB2', 'CAB3'},
      baselineLostEpcs: {'CAB2'},
      placedEpcs: {'NEW1', 'NEW2'},
      ignoredEpcs: {},
    );

    test('baseline korunur; okunmayanlar lost, geri gelenler lost\'tan çıkar', () {
      final p = partitionRfidSnapshot(
        observed: {'CAB1', 'CAB2', 'NEW1'},
        cabinEpcs: {'CAB1', 'CAB2', 'CAB3'},
        previous: previous,
      );

      expect(p.baselineEpcs, {'CAB1', 'CAB2', 'CAB3'});
      expect(p.baselineLostEpcs, {'CAB3'});
      expect(p.placedEpcs, {'NEW1'});
    });

    test('dolum hedefi reopen\'da okunursa placed sayılır', () {
      final p = partitionRfidSnapshot(
        observed: {'CAB1', 'CAB2', 'CAB3', 'NEW3'},
        cabinEpcs: {'CAB1', 'CAB2', 'CAB3'},
        incomingEpcs: {'NEW3'},
        previous: previous,
      );

      expect(p.placedEpcs, {'NEW3'});
      expect(p.baselineLostEpcs, isEmpty);
    });

    test('alınan ilaç reopen sonrası hem lost hem "bulunamadı" olmaz', () {
      // Alım: SEL1 alınmıştı (lost). Reopen snapshot'ında yok.
      const before = RfidBaselinePartition(
        baselineEpcs: {'SEL1', 'CAB1'},
        baselineLostEpcs: {'SEL1'},
        placedEpcs: {},
        ignoredEpcs: {},
      );
      final p = partitionRfidSnapshot(
        observed: {'CAB1'},
        cabinEpcs: {'SEL1', 'CAB1'},
        trackedEpcs: {'SEL1'},
        previous: before,
      );

      // notFound = expected ∖ baseline → SEL1 baseline'da kaldığı için boş.
      expect(p.baselineEpcs.contains('SEL1'), isTrue);
      expect(p.baselineLostEpcs, {'SEL1'});
    });
  });

  group('isLateCabinRead', () {
    test('kabine ait tag geç okunursa true', () {
      expect(isLateCabinRead('CAB9', cabinEpcs: {'CAB9'}), isTrue);
      expect(isLateCabinRead('SEL1', cabinEpcs: const {}, trackedEpcs: {'SEL1'}), isTrue);
    });

    test('yabancı tag ve dolum hedefi false', () {
      expect(isLateCabinRead('X', cabinEpcs: {'CAB9'}), isFalse);
      expect(isLateCabinRead('NEW1', cabinEpcs: {'NEW1'}, incomingEpcs: {'NEW1'}), isFalse);
    });
  });
}
