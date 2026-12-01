import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_client/widgets/cabin_shell_widgets/selection/serum_location_label.dart';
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
          trays: [
            SerumTray(
              id: 20,
              size: SerumTraySize.medium,
              compartments: [SerumTrayCompartment(id: 1), SerumTrayCompartment(id: 2)],
            ),
          ],
        ),
        const SerumShelfLayout(id: 3, orderNo: 3),
      ];
      final dto = const SerumLayoutMapper().toDto(slotId: 5, shelves: shelves);
      expect(dto.shelves[0].trays.map((t) => t.compartments.length), [1, 3]);
      // Kilitli raf: tek bölme, mevcut id korunur.
      expect(dto.shelves[1].trays.single.compartments.map((c) => c.toJson()), [
        {'id': 1, 'stepNo': 1},
      ]);
    });

    test('POST: yeni bölmeler id 0 ve sıra no ile gider', () {
      final dto = const SerumLayoutMapper().toDto(
        slotId: 5,
        shelves: [
          const SerumShelfLayout(orderNo: 1, trays: [SerumTray(size: SerumTraySize.small)]).withTrayCompartments(0, 3),
        ],
      );
      final json = dto.shelves.single.trays.single.toJson();
      expect(json.containsKey('id'), isFalse);
      expect(json['compartments'], [
        {'id': 0, 'stepNo': 1},
        {'id': 0, 'stepNo': 2},
        {'id': 0, 'stepNo': 3},
      ]);
    });

    test('PUT: mevcut bölmeler gerçek id ile, eklenen bölme 0 ile gider', () {
      const tray = SerumTray(
        id: 11,
        size: SerumTraySize.large,
        compartments: [SerumTrayCompartment(id: 70), SerumTrayCompartment(id: 71)],
      );
      final shelf = const SerumShelfLayout(id: 1, orderNo: 1, trays: [tray]).withTrayCompartments(0, 3);
      final json = const SerumLayoutMapper().toDto(slotId: 5, shelves: [shelf]).shelves.single.trays.single.toJson();
      expect(json['id'], 11);
      expect(json['compartments'], [
        {'id': 70, 'stepNo': 1},
        {'id': 71, 'stepNo': 2},
        {'id': 0, 'stepNo': 3},
      ]);
    });

    test('bölme azalınca arkadakiler silinir, öndekiler id ile kalır', () {
      const tray = SerumTray(
        id: 11,
        size: SerumTraySize.large,
        compartments: [SerumTrayCompartment(id: 70), SerumTrayCompartment(id: 71), SerumTrayCompartment(id: 72)],
      );
      expect(tray.withCompartments(1).compartments, const [SerumTrayCompartment(id: 70)]);
    });

    test('GET: bölmeler stepNo sırasıyla okunur', () {
      final dto = SerumLayoutDTO.fromJson({
        'cabinDesignId': 5,
        'cabinDrawrs': [
          for (var o = 1; o <= 3; o++)
            {
              'id': o,
              'orderNo': o,
              'compartmentNo': o,
              'toolType': 2,
              'cabinDrawrDetails': [
                if (o == 1)
                  {
                    'id': 11,
                    'stepNo': 1,
                    'toolSize': 2,
                    'compartments': [
                      {'id': 81, 'stepNo': 2},
                      {'id': 80, 'stepNo': 1},
                    ],
                  },
              ],
            },
        ],
      });
      final tray = const SerumLayoutMapper().toShelves(dto).first.trays.single;
      expect(tray.compartments, const [SerumTrayCompartment(id: 80), SerumTrayCompartment(id: 81)]);
    });

    test('bölmesiz avadanlık tek bölme sayılır', () {
      const a = SerumTray(id: 1, size: SerumTraySize.small);
      expect(a.compartmentCount, 1);
      expect(a, const SerumTray(id: 1, size: SerumTraySize.small, compartments: [SerumTrayCompartment()]));
    });
  });

  group('Göz atama hücreleri', () {
    const split = SerumTray(
      id: 9063,
      size: SerumTraySize.large,
      compartments: [SerumTrayCompartment(id: 9075), SerumTrayCompartment(id: 9076), SerumTrayCompartment(id: 9077)],
    );
    const single = SerumTray(id: 9064, size: SerumTraySize.medium, compartments: [SerumTrayCompartment(id: 9087)]);
    const legacy = SerumTray(id: 9070, size: SerumTraySize.large);
    final group = DrawerGroup(
      slot: const DrawerSlot(
        id: 5,
        drawerConfig: DrawerConfig(drawerTypeId: 14, numberOfSteps: 1, deviceTypeNo: 250),
      ),
      units: const [],
      serumShelves: const [
        SerumShelfLayout(id: 1, orderNo: 1, trays: [single, split]),
        SerumShelfLayout(id: 2, orderNo: 2, lockType: SerumShelfLockType.locked, trays: [legacy]),
        SerumShelfLayout(id: 3, orderNo: 3),
      ],
    );

    test('göz id\'si atama hücresidir; avadanlık ve gözleri ona aittir', () {
      expect(split.cellIdOf(1), 9075);
      expect(split.cellIdOf(3), 9077);
      expect(split.cellIdOf(4), isNull);
      expect(split.cellIds, {9063, 9075, 9076, 9077});
      expect(split.ownsCell(9076), isTrue);
      expect(split.compartmentNoOf(9076), 2);
      expect(split.compartmentNoOf(9063), isNull);
    });

    test('gözü kayıtsız tek gözlü avadanlıkta avadanlık id\'sine düşer', () {
      expect(legacy.cellIdOf(1), 9070);
      expect(single.cellIdOf(1), 9087);
    });

    test('göz id\'sinden avadanlığın yeri ve göz numarası bulunur', () {
      final location = group.serumTrayLocation(9076);
      expect(location?.shelf.id, 1);
      expect(location?.stepNo, 2);
      expect(location?.compartmentNo, 2);
      expect(group.serumTrayLocation(9063)?.compartmentNo, isNull);
      expect(group.serumTrayIds, containsAll([9063, 9075, 9076, 9077, 9064, 9087, 9070]));
    });

    test('kilitli raftaki tek göz, avadanlığın kilit adresine çözülür', () {
      const lockedTray = SerumTray(id: 30, size: SerumTraySize.small, compartments: [SerumTrayCompartment(id: 31)]);
      const shelves = [SerumShelfLayout(id: 2, orderNo: 2, lockType: SerumShelfLockType.locked, trays: [lockedTray])];
      final address = SerumTrayAddress.resolve(shelves: shelves, cellId: 31);
      expect(address?.deviceId, 2);
      expect(address?.port, 1);
    });

    test('avadanlığın tüm gözlerindeki atamalar toplanır', () {
      final all = [
        MedicineAssignment(id: 1, cabinDrawerDetailId: 9075),
        MedicineAssignment(id: 2, cabinDrawerDetailId: 9077),
        MedicineAssignment(id: 3, cabinDrawerDetailId: 9087),
      ];
      expect(AssignmentSelection.trayAssignments(split, all).map((a) => a.id), [1, 2]);
    });
  });

  group('İşlem ekranları — atamanın konumu', () {
    const split = SerumTray(
      id: 9072,
      size: SerumTraySize.medium,
      compartments: [SerumTrayCompartment(id: 9080), SerumTrayCompartment(id: 9081), SerumTrayCompartment(id: 9082)],
    );
    final groups = [
      DrawerGroup(
        slot: const DrawerSlot(
          id: 469,
          drawerConfig: DrawerConfig(drawerTypeId: 14, numberOfSteps: 1, deviceTypeNo: 250),
        ),
        units: const [],
        serumShelves: const [
          SerumShelfLayout(id: 2239, orderNo: 1, trays: [SerumTray(id: 9063, size: SerumTraySize.large), split]),
          SerumShelfLayout(id: 2240, orderNo: 2),
          SerumShelfLayout(id: 2241, orderNo: 3),
        ],
      ),
    ];

    test('göze yapılmış atama avadanlığın sırası ve göz numarasıyla çözülür', () {
      // Atamanın kendi cabinDrawerDetail[].stepNo'su gözün sırasıdır (3) —
      // avadanlığın raftaki sırası (2) yerleşimden gelir.
      final a = MedicineAssignment(
        id: 1,
        cabinDrawerDetailId: 9082,
        cabinDrawerDetail: const [DrawerCell(id: 9082, stepNo: 3)],
      );
      final location = serumAssignmentLocation(groups, a);
      expect(location?.shelf.orderNo, 1);
      expect(location?.stepNo, 2);
      expect(location?.compartmentNo, 3);
    });

    test('yerleşimde olmayan atama çözülmez', () {
      expect(serumAssignmentLocation(groups, MedicineAssignment(id: 2, cabinDrawerDetailId: 1)), isNull);
    });
  });
}
