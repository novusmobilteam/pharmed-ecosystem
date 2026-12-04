// [SWREQ-CABIN-UC-008] [#408]
// Mobil kabin düzen güncellemesi: PUT body'si (id koruma / yeni kayıt id 0)
// ve kaldırılacak gözlerdeki yatak ataması engeli.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// Çekmece [slotId]: her satır `slotId*100 + satır`, her göz `satırId*10 + göz`.
MobileDrawerSlot _slot(int slotId, int orderNumber, List<int> rowColumns) {
  return MobileDrawerSlot(
    id: slotId,
    orderNumber: orderNumber,
    address: '$orderNumber',
    cabinId: 116,
    units: [
      for (var r = 0; r < rowColumns.length; r++)
        MobileDrawerUnit(
          id: slotId * 100 + r + 1,
          slotId: slotId,
          orderNo: r + 1,
          cells: [
            for (var c = 0; c < rowColumns[r]; c++)
              MobileDrawerCell(id: (slotId * 100 + r + 1) * 10 + c + 1, unitId: slotId * 100 + r + 1, stepNo: c + 1),
          ],
        ),
    ],
  );
}

void main() {
  final a = _slot(1, 1, [3, 3]);
  final b = _slot(2, 2, [3, 3]);

  group('buildRequest', () {
    test('değişmeyen çekmece aynen, id\'leriyle gönderilir', () {
      final body = UpdateMobileCabinLayoutUseCase.buildRequest(
        cabinId: 116,
        slots: [a, b],
        rowColumnsBySlotId: {
          1: [3, 2, 4],
        },
      );
      expect(body.map((d) => d.id), [1, 2]);
      final untouched = body[1];
      expect(untouched.cabinDrawrs.map((r) => r.id), [201, 202]);
      expect(untouched.cabinDrawrs.first.details.map((c) => c.id), [2011, 2012, 2013]);
    });

    test('kalan göz id korur, yeni satır/göz id 0, kaldırılan göz gönderilmez', () {
      final body = UpdateMobileCabinLayoutUseCase.buildRequest(
        cabinId: 116,
        slots: [a, b],
        rowColumnsBySlotId: {
          1: [3, 2, 4],
        },
      );
      final rows = body.first.cabinDrawrs;
      expect(rows.map((r) => r.id), [101, 102, 0]);
      expect(rows.map((r) => r.compartmentNo), [3, 2, 4]);
      expect(rows[1].details.map((c) => c.id), [1021, 1022]);
      expect(rows[2].details.map((c) => c.id), [0, 0, 0, 0]);
      expect(rows[2].details.map((c) => c.stepNo), [1, 2, 3, 4]);
    });
  });

  group('blockedSlots', () {
    BedAssignment assigned(int cellId, String bed) =>
        BedAssignment(cabinId: 116, cellId: cellId, bed: Bed(name: bed));

    test('kaldırılan gözde atama varsa engeller', () {
      final blocked = UpdateMobileCabinLayoutUseCase.blockedSlots(
        cabinId: 116,
        slots: [a, b],
        rowColumnsBySlotId: {
          1: [3, 2],
        },
        assignments: [assigned(1023, 'Yatak 3')],
      );
      expect(blocked, {
        1: ['Yatak 3'],
      });
    });

    test('kalan gözdeki ve başka çekmecedeki atama engel değildir', () {
      final blocked = UpdateMobileCabinLayoutUseCase.blockedSlots(
        cabinId: 116,
        slots: [a, b],
        rowColumnsBySlotId: {
          1: [3, 2, 3],
        },
        assignments: [assigned(1021, 'Yatak 1'), assigned(2023, 'Yatak 5')],
      );
      expect(blocked, isEmpty);
    });
  });

  test('sınırlar: 1–8 satır, satır başına 1–8 göz', () {
    expect(UpdateMobileCabinLayoutUseCase.isValidLayout([1, 8]), isTrue);
    expect(UpdateMobileCabinLayoutUseCase.isValidLayout([]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidLayout([0]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidLayout([9]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidLayout(List.filled(9, 3)), isFalse);
  });
}
