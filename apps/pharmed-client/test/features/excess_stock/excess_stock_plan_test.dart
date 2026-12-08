// [SWTEST-CLI-EXCESS-002] Fazla stok tutarsızlık çözümü: çekmece planı ve
// kapanış taramasıyla çıkarma doğrulaması (#470).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/features/excess_stock/domain/excess_stock_plan.dart';
import 'package:pharmed_core/pharmed_core.dart';

MobileDrawerSlot _slot(int id, int order, List<int> cellIds) => MobileDrawerSlot(
  id: id,
  orderNumber: order,
  address: '',
  cabinId: 1,
  units: [
    MobileDrawerUnit(
      id: id * 10,
      slotId: id,
      orderNo: 1,
      cells: [for (final (i, c) in cellIds.indexed) MobileDrawerCell(id: c, unitId: id * 10, stepNo: i + 1)],
    ),
  ],
);

MobileExcessStock _item(int id, {int? cell, int? order, String? tag}) =>
    MobileExcessStock(inconsistencyId: id, cabinDrawerDetailId: cell, drawerOrderNo: order, rfidTag: tag);

void main() {
  // Çekmece 1: slot 100 (gözler 11, 12); çekmece 2: slot 200 (gözler 21, 22).
  final data = CabinVisualizerData(
    cabin: Cabin(id: 1),
    slots: const [
      MobileSlotVisual(slotId: 100, rowColumns: [2]),
      MobileSlotVisual(slotId: 200, rowColumns: [2]),
    ],
    mobileSlots: [
      _slot(100, 1, [11, 12]),
      _slot(200, 2, [21, 22]),
    ],
    groups: const [],
    stocks: const [],
  );

  group('buildExcessDrawerPlan', () {
    test('kayıtları çekmeceye göre gruplar, çekmece sırasıyla döner', () {
      final plan = buildExcessDrawerPlan([
        _item(1, cell: 21, tag: 'A'),
        _item(2, cell: 11, tag: 'B'),
        _item(3, cell: 22, tag: 'C'),
      ], data);
      expect(plan.jobs.map((j) => j.slot.slotId), [100, 200]);
      expect(plan.jobs[0].items.map((i) => i.inconsistencyId), [2]);
      expect(plan.jobs[1].items.map((i) => i.inconsistencyId), [1, 3]);
      expect(plan.unlocated, isEmpty);
    });

    test('göz bulunamazsa çekmece sırasına düşer; o da yoksa çekmecesiz kalır', () {
      final plan = buildExcessDrawerPlan([_item(1, cell: 999, order: 2, tag: 'A'), _item(2, cell: 999, tag: 'B')], data);
      expect(plan.jobs.single.slot.slotId, 200);
      expect(plan.unlocated.map((i) => i.inconsistencyId), [2]);
    });
  });

  group('checkExcessRemoved', () {
    final items = [_item(1, tag: 'A'), _item(2, tag: 'B')];

    test('kapanışta okunmayan etiket çıkmış, okunan kabinde sayılır', () {
      final r = checkExcessRemoved(
        items: items,
        before: {'A': -45, 'B': -46, 'X': -44},
        after: {'B': -46, 'X': -44},
        rssiEnabled: false,
      );
      expect(r.removed.map((i) => i.inconsistencyId), [1]);
      expect(r.stillPresent.map((i) => i.inconsistencyId), [2]);
    });

    test('RSSI açıkken kabin dışına inen (elde tutulan) etiket çıkmış sayılır', () {
      final before = {'A': -45, 'B': -46, 'X1': -44, 'X2': -47, 'X3': -45};
      final after = {'A': -75, 'B': -46, 'X1': -44, 'X2': -47, 'X3': -45};
      final r = checkExcessRemoved(items: items, before: before, after: after, rssiEnabled: true);
      expect(r.removed.map((i) => i.inconsistencyId), [1]);
      expect(r.stillPresent.map((i) => i.inconsistencyId), [2]);
    });
  });

  test('etiketsiz kayıt doğrulanamaz', () {
    expect(isExcessVerifiable(_item(1, tag: 'A')), isTrue);
    expect(isExcessVerifiable(_item(2)), isFalse);
  });
}
