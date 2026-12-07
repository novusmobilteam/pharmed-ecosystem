import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/features/intake/master_intake/notifier/intake_take_give.dart';

void main() {
  group('distributeTakeGiveQuantity (#448)', () {
    test('tek kalem, tek detay: doğrudan girilen miktar', () {
      expect(distributeTakeGiveQuantity([
        [3],
      ], 2), [
        [2],
      ]);
      expect(distributeTakeGiveQuantity([
        [3],
      ], 5), [
        [5],
      ]);
    });

    test('eşit miktar planı değiştirmez', () {
      expect(distributeTakeGiveQuantity([
        [1, 2],
        [3],
      ], 6), [
        [1, 2],
        [3],
      ]);
    });

    test('eksik: sondaki detaylar azalır', () {
      expect(distributeTakeGiveQuantity([
        [2],
        [3],
      ], 3), [
        [2],
        [1],
      ]);
      expect(distributeTakeGiveQuantity([
        [2],
        [3],
      ], 1), [
        [1],
        [0],
      ]);
    });

    test('fazla: fark son detaya eklenir', () {
      expect(distributeTakeGiveQuantity([
        [2],
        [3],
      ], 7), [
        [2],
        [5],
      ]);
    });

    test('hiç girilmedi: hepsi 0', () {
      expect(distributeTakeGiveQuantity([
        [2, 1],
      ], 0), [
        [0, 0],
      ]);
    });
  });
}
