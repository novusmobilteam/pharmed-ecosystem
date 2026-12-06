// [SWTEST-CLI-RFID-SCAN-006] Kapalı çekmece taraması karşılaştırması ve olağan dışı hareketler (#420).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/rfid/rfid_closed_scan.dart';
import 'package:pharmed_core/pharmed_core.dart';

void main() {
  group('reconcileClosedScan', () {
    test('baseline\'dan okunmayan lost, yeni okunan placed olur', () {
      final r = reconcileClosedScan(
        baselineEpcs: {'CAB1', 'CAB2', 'SEL1'},
        environmentEpcs: const {},
        after: {'CAB1', 'CAB2', 'NEW1'},
        cabinEpcs: {'CAB1', 'CAB2', 'SEL1'},
        incomingEpcs: {'NEW1'},
      );
      expect(r.baselineLostEpcs, {'SEL1'});
      expect(r.placedEpcs, {'NEW1'});
    });

    test('açılış öncesi de okunan çevre etiketi konuldu sayılmaz', () {
      final r = reconcileClosedScan(
        baselineEpcs: {'CAB1'},
        environmentEpcs: {'CART1'},
        after: {'CAB1', 'CART1', 'X1'},
        cabinEpcs: {'CAB1'},
      );
      expect(r.placedEpcs, {'X1'});
    });

    test('ilk taramanın kaçırdığı kabin etiketi baseline\'a eklenir, konuldu sayılmaz', () {
      final r = reconcileClosedScan(
        baselineEpcs: {'CAB1'},
        environmentEpcs: const {},
        after: {'CAB1', 'CAB2'},
        cabinEpcs: {'CAB1', 'CAB2'},
      );
      expect(r.baselineEpcs, {'CAB1', 'CAB2'});
      expect(r.placedEpcs, isEmpty);
      expect(r.baselineLostEpcs, isEmpty);
    });

    test('dolum hedefi açılış öncesi çevrede okunsa da kapanışta konuldu sayılır', () {
      final r = reconcileClosedScan(
        baselineEpcs: {'CAB1'},
        environmentEpcs: {'NEW1'},
        after: {'CAB1', 'NEW1'},
        cabinEpcs: {'CAB1'},
        incomingEpcs: {'NEW1'},
      );
      expect(r.placedEpcs, {'NEW1'});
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

  group('resolveForeignTags', () {
    test('hastanın reçete satırındaki etiket ilaca çözülür, diğerleri çözülemez', () {
      final items = [PrescriptionItem(id: 1, medicineId: 10, rfidTag: 'E1')];
      final r = resolveForeignTags({'E1', 'E2'}, items);
      expect(r.resolved.keys, ['E1']);
      expect(r.unresolved, {'E2'});
    });
  });
}
