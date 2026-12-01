import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

// [#309] Kilitsiz raftaki avadanlıkların önden arkaya bölmeleri.
void main() {
  const unlocked = SerumShelfLayout(
    id: 1,
    orderNo: 1,
    trays: [SerumTray(id: 10, size: SerumTraySize.small), SerumTray(id: 11, size: SerumTraySize.large)],
  );

  group('Bölme sayısı', () {
    test('varsayılan 1 bölme — bölmesiz', () {
      const tray = SerumTray(size: SerumTraySize.medium);
      expect(tray.compartmentCount, 1);
      expect(tray.hasCompartments, isFalse);
      expect(tray.compartmentNos, [1]);
    });

    test('sınırlar içinde kalır', () {
      const tray = SerumTray(size: SerumTraySize.medium);
      expect(tray.withCompartments(0).compartmentCount, SerumTray.minCompartments);
      expect(tray.withCompartments(99).compartmentCount, SerumTray.maxCompartments);
      expect(tray.withCompartments(3).compartmentNos, [1, 2, 3]);
    });

    test('yalnız kilitsiz, avadanlıklı rafta bölme olur', () {
      expect(unlocked.supportsCompartments, isTrue);
      expect(unlocked.withLock(true).supportsCompartments, isFalse);
      expect(unlocked.toOpenShelf().supportsCompartments, isFalse);
    });

    test('avadanlığın bölme sayısı değişir; kilitli rafta değişmez', () {
      final split = unlocked.withTrayCompartments(1, 3);
      expect(split.trays[1].compartmentCount, 3);
      expect(split.trays[0].compartmentCount, 1);
      expect(split.trays[1].id, 11);

      final locked = unlocked.withLock(true);
      expect(locked.withTrayCompartments(1, 3), same(locked));
    });

    test('raf kilitlenince bölmeler kalkar, Al-Ver kilit açılınca kapanır', () {
      final split = unlocked.withTrayCompartments(0, 2).withTrayCompartments(1, 4);
      final locked = split.withLock(true).copyWith(isTakeGiveEnabled: true);
      expect(locked.trays.map((t) => t.compartmentCount), [1, 1]);
      expect(locked.isTakeGiveVerified, isTrue);

      final unlockedAgain = locked.withLock(false);
      expect(unlockedAgain.isTakeGiveEnabled, isFalse);
      expect(unlockedAgain.trays.map((t) => t.compartmentCount), [1, 1]);
    });
  });

  group('Yerleşim kaydı', () {
    test('kilitli rafta bölme her zaman 1 gönderilir', () {
      final shelves = [
        unlocked.withTrayCompartments(1, 3),
        const SerumShelfLayout(
          id: 2,
          orderNo: 2,
          lockType: SerumShelfLockType.locked,
          trays: [SerumTray(id: 20, size: SerumTraySize.medium, compartmentCount: 3)],
        ),
        const SerumShelfLayout(id: 3, orderNo: 3),
      ];
      final dto = const SerumLayoutMapper().toDto(slotId: 5, shelves: shelves);
      expect(dto.shelves[0].trays.map((t) => t.compartmentCount), [1, 3]);
      expect(dto.shelves[1].trays.single.compartmentCount, 1);
    });

    test('servis hazır değilken bölme JSON\'a yazılmaz', () {
      const dto = SerumTrayDTO(stepNo: 1, toolSize: 1, compartmentCount: 3);
      expect(dto.toJson().containsKey('compartmentCount'), SerumTrayDTO.compartmentApiReady);
    });
  });
}
