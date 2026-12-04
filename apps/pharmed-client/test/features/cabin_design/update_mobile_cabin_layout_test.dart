// [SWREQ-CABIN-UC-008] [#408, #410]
// Mobil kabin düzen güncellemesi: PUT /CabinDesign/mobileBulk body'si
// (oluşturmadaki gibi id'siz), çekmece ekle/çıkar ve yatak ataması engeli.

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

BedAssignment _assigned(int cellId, String bed) => BedAssignment(cabinId: 116, cellId: cellId, bed: Bed(name: bed));

void main() {
  // Kayıtlı sıra ters verilir: orderNumber'a göre sıralandığı da doğrulanır.
  final slots = [_slot(2, 2, [3, 3]), _slot(1, 1, [3, 3])];

  group('buildRequest', () {
    test('tüm çekmeceler orderNumber sırasıyla, satırlar columnsCount ile gider', () {
      final body = UpdateMobileCabinLayoutUseCase.buildRequest(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 2, 4],
          [3, 3],
        ],
      );
      expect(body.map((d) => d.orderNumber), [1, 2]);
      expect(body.map((d) => d.address), ['1', '2']);
      expect(body.every((d) => d.cabinId == 116), isTrue);
      expect(body.first.details.map((r) => r.orderNumber), [1, 2, 3]);
      expect(body.first.details.map((r) => r.columnsCount), [3, 2, 4]);
      expect(body.first.toJson().keys, containsAll(['cabinId', 'orderNumber', 'address', 'details']));
    });

    test('yeni çekmece son sıranın arkasına eklenir, adresi sıra no', () {
      final body = UpdateMobileCabinLayoutUseCase.buildRequest(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 3],
          [3, 3],
          [4, 4, 4],
        ],
      );
      expect(body.map((d) => d.orderNumber), [1, 2, 3]);
      expect(body.last.address, '3');
      expect(body.last.details.map((r) => r.columnsCount), [4, 4, 4]);
    });

    test('kaldırılan çekmece body\'de yer almaz', () {
      final body = UpdateMobileCabinLayoutUseCase.buildRequest(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 3],
        ],
      );
      expect(body.map((d) => d.orderNumber), [1]);
    });
  });

  group('blockedSlots', () {
    test('düzeni değişen çekmecede atama varsa engeller', () {
      final blocked = UpdateMobileCabinLayoutUseCase.blockedSlots(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 3, 3],
          [3, 3],
        ],
        assignments: [_assigned(1011, 'Yatak 1')],
      );
      expect(blocked, {
        1: ['Yatak 1'],
      });
    });

    test('kaldırılan çekmecede atama varsa engeller', () {
      final blocked = UpdateMobileCabinLayoutUseCase.blockedSlots(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 3],
        ],
        assignments: [_assigned(2023, 'Yatak 5')],
      );
      expect(blocked, {
        2: ['Yatak 5'],
      });
    });

    test('değişmeyen çekmecedeki atama engel değildir', () {
      final blocked = UpdateMobileCabinLayoutUseCase.blockedSlots(
        cabinId: 116,
        slots: slots,
        layout: [
          [3, 3],
          [3, 3],
          [3],
        ],
        assignments: [_assigned(1011, 'Yatak 1'), _assigned(2023, 'Yatak 5')],
      );
      expect(blocked, isEmpty);
    });
  });

  test('sınırlar: 1–5 çekmece, 1–8 satır, satır başına 1–8 göz', () {
    expect(UpdateMobileCabinLayoutUseCase.isValidDrawerLayout([1, 8]), isTrue);
    expect(UpdateMobileCabinLayoutUseCase.isValidDrawerLayout([]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidDrawerLayout([0]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidDrawerLayout([9]), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidDrawerLayout(List.filled(9, 3)), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidCabinLayout(const []), isFalse);
    expect(UpdateMobileCabinLayoutUseCase.isValidCabinLayout(List.filled(5, const [3])), isTrue);
    expect(UpdateMobileCabinLayoutUseCase.isValidCabinLayout(List.filled(6, const [3])), isFalse);
  });

  test('baselineOf kayıtlı düzeni orderNumber sırasıyla verir', () {
    expect(UpdateMobileCabinLayoutUseCase.baselineOf(slots), [
      [3, 3],
      [3, 3],
    ]);
    expect(
      UpdateMobileCabinLayoutUseCase.sameLayout(UpdateMobileCabinLayoutUseCase.baselineOf(slots), [
        [3, 3],
        [3, 3],
      ]),
      isTrue,
    );
  });
}
