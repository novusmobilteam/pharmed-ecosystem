// [SWTEST-CLI-RFID-SCAN-006] Kapalı çekmece taraması karşılaştırması ve olağan dışı hareketler (#420).
// [SWTEST-CLI-RFID-SCAN-008] Engelleyen hareket, otomatik tamamlama ve yabancı etiket çözümü (#467).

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

    test('kabinin etiket listesindeki etiket ilaca çözülür (#467)', () {
      final cabinTags = {
        'C1': CabinExpectedEpc(rfidTag: 'C1', prescriptionItem: PrescriptionItem(id: 2, medicineId: 20)),
        'C2': CabinExpectedEpc(rfidTag: 'C2', prescriptionItemId: 3, cabinStock: CabinStock(materialId: 30)),
      };
      final r = resolveForeignTags({'C1', 'C2', 'X'}, const [], cabinTags: cabinTags);
      expect(r.resolved['C1']?.medicineId, 20);
      expect(r.resolved['C2']?.medicineId, 30);
      expect(r.unregistered, {'X'});
    });
  });

  group('resolveForeignTagsWithLookup (#467)', () {
    test('eldeki verilerde olmayan etiket servisten çözülür; null kayıtsız, hata başarısız', () async {
      final lookedUp = <String>[];
      final r = await resolveForeignTagsWithLookup(
        foreign: {'E1', 'OTHER', 'BLANK', 'FAIL'},
        items: [PrescriptionItem(id: 1, medicineId: 10, rfidTag: 'E1')],
        cabinTags: const {},
        unit: 'test',
        lookup: (epc) async {
          lookedUp.add(epc);
          return switch (epc) {
            'OTHER' => Result.ok(PrescriptionItem(id: 9, medicineId: 90, rfidTag: 'OTHER')),
            'BLANK' => const Result.ok(null),
            _ => const Result.error(ServiceException(message: 'ağ', statusCode: 500)),
          };
        },
      );
      expect(lookedUp, unorderedEquals(['OTHER', 'BLANK', 'FAIL'])); // E1 yerelden
      expect(r.resolved.keys, unorderedEquals(['E1', 'OTHER']));
      expect(r.resolved['OTHER']?.medicineId, 90);
      expect(r.unregistered, {'BLANK'});
      expect(r.failed, {'FAIL'});
      expect(r.unresolved, {'BLANK', 'FAIL'});
    });

    test('yabancı etiket yoksa servis çağrılmaz', () async {
      var called = false;
      final r = await resolveForeignTagsWithLookup(
        foreign: const {},
        items: const [],
        cabinTags: const {},
        unit: 'test',
        lookup: (_) async {
          called = true;
          return const Result.ok(null);
        },
      );
      expect(called, isFalse);
      expect(r.resolved, isEmpty);
    });
  });

  group('rfidAnomaliesBlock (#467)', () {
    test('yabancı etiket ve işlem dışı çıkarma engeller; konmayan / alınmayan engellemez', () {
      expect(rfidAnomaliesBlock(buildRfidAnomalies(foreignTag: {'X'})), isTrue);
      expect(rfidAnomaliesBlock(buildRfidAnomalies(unplannedRemoval: {'X'})), isTrue);
      expect(rfidAnomaliesBlock(buildRfidAnomalies(notPlaced: {'X'}, notRemoved: {'Y'})), isFalse);
      expect(rfidAnomaliesBlock(buildRfidAnomalies(notPlaced: {'X'}, foreignTag: {'Y'})), isTrue);
    });
  });

  group('RfidAnomalyAutoComplete (#467)', () {
    test('engelleyen harekette süre dolunca tamamlar', () async {
      final auto = RfidAnomalyAutoComplete(unit: 'test', delay: const Duration(milliseconds: 20));
      var fired = 0;
      final at = auto.arm(buildRfidAnomalies(foreignTag: {'X'}), () async => fired++);
      expect(at, isNotNull);
      expect(auto.isArmed, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(fired, 1);
      expect(auto.isArmed, isFalse);
    });

    test('düzeltmeye başlanınca (disarm) tamamlamaz', () async {
      final auto = RfidAnomalyAutoComplete(unit: 'test', delay: const Duration(milliseconds: 20));
      var fired = 0;
      auto.arm(buildRfidAnomalies(unplannedRemoval: {'X'}), () async => fired++);
      auto.disarm();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(fired, 0);
    });

    test('engellemeyen harekette sayaç kurulmaz', () {
      final auto = RfidAnomalyAutoComplete(unit: 'test');
      expect(auto.arm(buildRfidAnomalies(notPlaced: {'X'}), () async {}), isNull);
      expect(auto.isArmed, isFalse);
    });
  });

  test('fazla stok bildirimi okunan etiketi rfidCardTag ile gönderir (#467, #470)', () {
    final json = ReportExcessStockParams(hospitalizationId: 5, medicineId: 10, quantity: 1, rfidCardTag: 'E1').toJson();
    expect(json['rfidCardTag'], 'E1');
    expect(json['materialId'], 10);
    expect(ReportExcessStockParams(medicineId: 10).toJson()['rfidCardTag'], isNull);
  });
}
