// [SWTEST-CLI-RFID-SCAN-006] Kapalı çekmece taraması karşılaştırması ve olağan dışı hareketler (#420).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/rfid/rfid_closed_scan.dart';
import 'package:pharmed_core/pharmed_core.dart';

void main() {
  // Senaryolarda kabin içi etiketler ~-45 dBm, kabinin yanındakiler ~-70 dBm.
  const cabin = {'CAB1': -44, 'CAB2': -47, 'CAB3': -50, 'CAB4': -46};

  group('insideRssiThreshold', () {
    test('kabin etiketlerinin alt dilimi eksi pay', () {
      // Sıralı: -50, -47, -46, -44 → %10 dilimi -50, pay 6 → -56
      expect(insideRssiThreshold(cabin, cabin.keys.toSet()), -56);
    });

    test('yeterli referans yoksa null', () {
      expect(insideRssiThreshold({'CAB1': -44}, {'CAB1'}), isNull);
    });
  });

  group('classifyPreOpenScan', () {
    test('backend listesinde olmayan ama güçlü okunan etiket kabin içi sayılır', () {
      final pre = classifyPreOpenScan(
        observed: {...cabin, 'TOMORROW': -48, 'CART1': -72},
        cabinEpcs: cabin.keys.toSet(),
        rssiEnabled: true,
      );
      expect(pre.baselineEpcs, {...cabin.keys, 'TOMORROW'});
      expect(pre.environmentEpcs, {'CART1'});
    });

    test('dolum hedefi baseline\'a girmez', () {
      final pre = classifyPreOpenScan(
        observed: {...cabin, 'NEW1': -45},
        cabinEpcs: cabin.keys.toSet(),
        incomingEpcs: {'NEW1'},
        rssiEnabled: true,
      );
      expect(pre.baselineEpcs.contains('NEW1'), isFalse);
      expect(pre.environmentEpcs.contains('NEW1'), isFalse);
    });

    test('RSSI kapalıyken yalnızca backend listesi', () {
      final pre = classifyPreOpenScan(
        observed: {...cabin, 'TOMORROW': -48},
        cabinEpcs: cabin.keys.toSet(),
        rssiEnabled: false,
      );
      expect(pre.environmentEpcs, {'TOMORROW'});
      expect(pre.insideThreshold, isNull);
    });
  });

  group('reconcileClosedScan (RSSI)', () {
    ClosedScanResult run(Map<String, int> before, Map<String, int> after, {Set<String> incoming = const {}}) {
      final pre = classifyPreOpenScan(
        observed: before,
        cabinEpcs: cabin.keys.toSet(),
        incomingEpcs: incoming,
        rssiEnabled: true,
      );
      return reconcileClosedScan(
        baselineEpcs: pre.baselineEpcs,
        environmentEpcs: pre.environmentEpcs,
        before: before,
        after: after,
        incomingEpcs: incoming,
        insideThreshold: pre.insideThreshold,
        rssiEnabled: true,
      );
    }

    test('saha: dolumda elde getirilen ekstra ilaç kabine konursa girdi sayılır', () {
      final r = run(
        {...cabin, 'NEW1': -70, 'NEW2': -71, 'EXTRA': -72},
        {...cabin, 'NEW1': -46, 'NEW2': -48, 'EXTRA': -47},
        incoming: {'NEW1', 'NEW2'},
      );
      expect(r.placedEpcs, {'NEW1', 'NEW2', 'EXTRA'});
      expect(r.baselineLostEpcs, isEmpty);
    });

    test('elde kalan / yanında duran ilaç girdi sayılmaz', () {
      final r = run(
        {...cabin, 'NEW1': -70, 'CART1': -72},
        {...cabin, 'NEW1': -69, 'CART1': -73},
        incoming: {'NEW1'},
      );
      expect(r.placedEpcs, isEmpty);
    });

    test('saha: alımda backend listesinde olmayan kabin ilacının alınması yakalanır', () {
      final r = run({...cabin, 'TOMORROW': -48}, cabin);
      expect(r.baselineLostEpcs, {'TOMORROW'});
    });

    test('alınıp kabinin yanında tutulan ilaç çıktı sayılır', () {
      final r = run(cabin, {...cabin, 'CAB2': -68});
      expect(r.baselineLostEpcs, {'CAB2'});
    });

    test('yerinde duran etiketin küçük oynaması çıktı sayılmaz', () {
      final r = run(cabin, {...cabin, 'CAB3': -53});
      expect(r.baselineLostEpcs, isEmpty);
    });

    test('açılıştan önce okunmayan, kabin içinde okunan etiket girdi', () {
      final r = run(cabin, {...cabin, 'X1': -45});
      expect(r.placedEpcs, {'X1'});
    });

    test('açılıştan önce okunmayan, zayıf okunan etiket (sonradan yaklaşan araba) girdi sayılmaz', () {
      final r = run(cabin, {...cabin, 'CART9': -75});
      expect(r.placedEpcs, isEmpty);
    });
  });

  group('reconcileClosedScan (RSSI kapalı)', () {
    test('okunmayan baseline çıktı; çevrede okunmamış yeni etiket girdi', () {
      final r = reconcileClosedScan(
        baselineEpcs: {'CAB1', 'SEL1'},
        environmentEpcs: {'CART1'},
        before: {'CAB1': -45, 'SEL1': -45, 'CART1': -70},
        after: {'CAB1': -45, 'CART1': -45, 'X1': -45},
        rssiEnabled: false,
      );
      expect(r.baselineLostEpcs, {'SEL1'});
      expect(r.placedEpcs, {'X1'});
    });
  });

  group('buildRfidAnomalies', () {
    test('boş gruplar listelenmez, sıra sabittir', () {
      final list = buildRfidAnomalies(foreignTag: {'X'}, notRemoved: {'S'}, unplannedRemoval: const {});
      expect(list.map((a) => a.kind), [RfidAnomalyKind.notRemoved, RfidAnomalyKind.foreignTag]);
    });

    test('hiç fark yoksa boş', () {
      expect(buildRfidAnomalies(), isEmpty);
    });
  });

  group('prescriptionItemIdForTag', () {
    test('etiketi reçete satırından bulur', () {
      final items = [PrescriptionItem(id: 7, rfidTag: 'E7')];
      expect(prescriptionItemIdForTag('E7', items), 7);
      expect(prescriptionItemIdForTag('E8', items), isNull);
    });
  });

  group('resolveForeignTags', () {
    test('hastanın reçete satırındaki etiket ilaca çözülür, diğerleri çözülemez', () {
      final items = [PrescriptionItem(id: 1, medicineId: 10, rfidTag: 'E1')];
      final r = resolveForeignTags({'E1', 'E2'}, items);
      expect(r.resolved.keys, ['E1']);
      expect(r.unresolved, {'E2'});
    });
  });
}
