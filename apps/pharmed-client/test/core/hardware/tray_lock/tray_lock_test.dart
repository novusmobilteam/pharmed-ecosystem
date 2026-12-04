// [SWTEST-HW-TRAY-001..] Serum avadanlık kilit kartı — cihaz gerektirmeyen testler.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/services/tray_lock/mock_tray_lock_service.dart';
import 'package:pharmed_client/core/services/tray_lock/tray_lock_service.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// Gönderilen komutları kaydeder, yanıtları sırayla [replies]'dan verir.
class _ScriptedSerial extends Fake implements ISerialCommunicationService {
  _ScriptedSerial(this.replies);

  final List<String?> replies;
  final List<String> sent = [];

  @override
  bool get isConnected => true;

  @override
  Future<String?> sendAndReceive(String command, {Duration? timeout}) async {
    sent.add(command);
    return replies.isEmpty ? null : replies.removeAt(0);
  }
}

class _UnusedCabinOps extends Fake implements ICabinOperationService {}

TrayLockService _service(_ScriptedSerial serial) =>
    TrayLockService(serialService: serial, cabinOperationService: _UnusedCabinOps());

TrayLockFailure? _failureOf(TrayLockResponse r) => r is TrayLockErrorResponse ? r.failure : null;

Future<TrayLockFailure?> _thrown(Future<void> Function() f) async {
  try {
    await f();
    return null;
  } on TrayLockException catch (e) {
    return e.failure;
  }
}

void main() {
  group('TrayLockProtocol.build', () {
    // v1.r1 (#403): <iSS:PHHX>
    test('o maskeyi büyük harf hex yazar', () {
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 2, mask: 0x03), '<i01:203o>');
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 5, mask: 0xF0), '<i01:5F0o>');
      expect(TrayLockProtocol.build(deviceId: 7, action: TrayLockAction.open, port: 1, mask: 0xff), '<i07:1FFo>');
    });

    test('diğer port komutlarında HH = 00, maske yok sayılır', () {
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.cancel, port: 2), '<i01:200c>');
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.status, port: 2, mask: 0x03), '<i01:200s>');
      expect(TrayLockProtocol.build(deviceId: 12, action: TrayLockAction.keypadValue, port: 8), '<i12:800t>');
    });

    test('kart geneli komutlarda port 0, HH 00', () {
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.lockAll), '<i01:000k>');
      expect(TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.unlockAll, port: 5), '<i01:000x>');
    });

    test('maskFor: avadanlığın kapladığı alanlar', () {
      expect(TrayLockProtocol.maskFor(firstArea: 1, areaSize: 1), 0x01);
      expect(TrayLockProtocol.maskFor(firstArea: 1, areaSize: 4), 0x0F);
      expect(TrayLockProtocol.maskFor(firstArea: 5, areaSize: 2), 0x30);
      expect(TrayLockProtocol.maskFor(firstArea: 5, areaSize: 4), 0xF0);
      expect(TrayLockProtocol.maskFor(firstArea: 8, areaSize: 1), 0x80);
      expect(() => TrayLockProtocol.maskFor(firstArea: 6, areaSize: 4), throwsArgumentError);
      expect(() => TrayLockProtocol.maskFor(firstArea: 0, areaSize: 1), throwsArgumentError);
    });

    test('geçersiz parametre', () {
      expect(() => TrayLockProtocol.build(deviceId: 0, action: TrayLockAction.status, port: 1), throwsArgumentError);
      expect(() => TrayLockProtocol.build(deviceId: 100, action: TrayLockAction.status, port: 1), throwsArgumentError);
      expect(
        () => TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 9, mask: 1),
        throwsArgumentError,
      );
      expect(() => TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, mask: 1), throwsArgumentError);
      // o maskesiz ya da 00 / 0xFF üstü maskeyle gönderilmez.
      expect(() => TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 1), throwsArgumentError);
      expect(
        () => TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 1, mask: 0),
        throwsArgumentError,
      );
      expect(
        () => TrayLockProtocol.build(deviceId: 1, action: TrayLockAction.open, port: 1, mask: 0x100),
        throwsArgumentError,
      );
    });
  });

  group('TrayLockProtocol.parse', () {
    test('başarı ve durumlar', () {
      expect(TrayLockProtocol.parse(r'/okkk\'), isA<TrayLockOk>());
      expect((TrayLockProtocol.parse(r'/s:01\') as TrayLockStatusResponse).status, TrayLockStatus.unlocked);
      expect((TrayLockProtocol.parse(r'/s:02\') as TrayLockStatusResponse).status, TrayLockStatus.pulled);
      // #277: yeni firmware — 03 = itildi (close bekleniyor), 00 = boşta.
      expect((TrayLockProtocol.parse(r'/s:03\') as TrayLockStatusResponse).status, TrayLockStatus.pushed);
      expect((TrayLockProtocol.parse(r'/s:00\') as TrayLockStatusResponse).status, TrayLockStatus.idle);
      expect((TrayLockProtocol.parse(r'/t:07\') as TrayLockKeypadResponse).value, 7);
    });

    test('hata kodları', () {
      expect(_failureOf(TrayLockProtocol.parse(r'/noo1\')), TrayLockFailure.invalidDeviceId);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo2\')), TrayLockFailure.trayOpen);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo3\')), TrayLockFailure.invalidPort);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo4\')), TrayLockFailure.busy);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo5\')), TrayLockFailure.alreadyPulled);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo6\')), TrayLockFailure.unknownCommand);
      expect(_failureOf(TrayLockProtocol.parse(r'/noo7\')), TrayLockFailure.invalidMask);
    });

    test('açılış satırı (master_on) çerçeve sayılmaz', () {
      expect(_failureOf(TrayLockProtocol.parse('master_on id:01')), TrayLockFailure.protocolError);
      expect(TrayLockProtocol.parse('master_on id:01\r\n' r'/okkk\'), isA<TrayLockOk>());
    });

    test('yanıt yok / tanınmayan / gürültülü', () {
      expect(_failureOf(TrayLockProtocol.parse(null)), TrayLockFailure.noResponse);
      expect(_failureOf(TrayLockProtocol.parse('  ')), TrayLockFailure.noResponse);
      expect(_failureOf(TrayLockProtocol.parse('+ok-')), TrayLockFailure.protocolError);
      expect(_failureOf(TrayLockProtocol.parse(r'/nooo\')), TrayLockFailure.protocolError);
      expect(TrayLockProtocol.parse('\x00' r'/okkk\' '\r\n'), isA<TrayLockOk>());
    });
  });

  group('MockTrayLockService durum makinesi', () {
    late MockTrayLockService svc;
    setUp(() => svc = MockTrayLockService(autoSimulate: false, commandDelay: Duration.zero));

    test('aç → çek → geri it → c ile kapat', () async {
      await svc.lockAll(deviceId: 1);
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.unlocked);
      expect(await svc.getStatus(deviceId: 1, port: 4), TrayLockStatus.idle);

      svc.simulatePull(deviceId: 1);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.pulled);

      svc.simulateReturn(deviceId: 1);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.pushed);
      // #279: kapatılmadan yeni açma reddedilir.
      expect(await _thrown(() => svc.unlock(deviceId: 1, port: 5, alverMask: 0x10)), TrayLockFailure.busy);

      await svc.closePort(deviceId: 1, port: 3);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.idle);
      await svc.unlock(deviceId: 1, port: 5, alverMask: 0x10);
      expect(await svc.getStatus(deviceId: 1, port: 5), TrayLockStatus.unlocked);
    });

    test('açıkken başka port → busy', () async {
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      expect(await _thrown(() => svc.unlock(deviceId: 1, port: 5, alverMask: 0x10)), TrayLockFailure.busy);
    });

    test('00 maske → invalidMask', () async {
      expect(await _thrown(() => svc.unlock(deviceId: 1, port: 3, alverMask: 0)), TrayLockFailure.invalidMask);
    });

    test('çekiliyken k / x / c reddedilir', () async {
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      svc.simulatePull(deviceId: 1);
      expect(await _thrown(() => svc.lockAll(deviceId: 1)), TrayLockFailure.trayOpen);
      expect(await _thrown(() => svc.unlockAll(deviceId: 1)), TrayLockFailure.trayOpen);
      expect(await _thrown(() => svc.cancelUnlock(deviceId: 1, port: 3)), TrayLockFailure.alreadyPulled);
    });

    test('çekilmeden iptal → idle', () async {
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      await svc.cancelUnlock(deviceId: 1, port: 3);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.idle);
    });

    test('kartlar birbirinden bağımsız', () async {
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      await svc.unlock(deviceId: 2, port: 3, alverMask: 0x04);
      expect(await svc.getStatus(deviceId: 2, port: 3), TrayLockStatus.unlocked);
    });

    test('Al-Ver sayacı: yalnızca çekiliyken sayar, itmede silinir', () async {
      await svc.unlock(deviceId: 1, port: 2, alverMask: 0x02);
      svc.simulateKeypad(deviceId: 1, port: 2, value: 5); // flash — tuşlar kilitli
      expect(await svc.getKeypadValue(deviceId: 1, port: 2), 0);

      svc.simulatePull(deviceId: 1);
      svc.simulateKeypad(deviceId: 1, port: 2, value: 12);
      expect(await svc.getKeypadValue(deviceId: 1, port: 2), 12);

      svc.simulateReturn(deviceId: 1);
      expect(await svc.getKeypadValue(deviceId: 1, port: 2), 0);
    });

    test('Al-Ver sayacı yeni açmada sıfırlanır', () async {
      await svc.unlock(deviceId: 1, port: 2, alverMask: 0x02);
      svc.simulatePull(deviceId: 1);
      svc.simulateKeypad(deviceId: 1, port: 2, value: 4);
      svc.simulateReturn(deviceId: 1);
      await svc.closePort(deviceId: 1, port: 2);
      await svc.unlock(deviceId: 1, port: 3, alverMask: 0x04);
      svc.simulatePull(deviceId: 1);
      expect(await svc.getKeypadValue(deviceId: 1, port: 3), 0);
    });
  });

  group('TrayLockService (v1.r1)', () {
    test('unlock maskeyi o komutuna yazar', () async {
      final serial = _ScriptedSerial([r'/okkk\']);
      await _service(serial).unlock(deviceId: 2, port: 5, alverMask: 0x30);
      expect(serial.sent, ['<i02:530o>']);
    });

    test('closePort: okkk + s:00 → başarılı', () async {
      final serial = _ScriptedSerial([r'/okkk\', r'/s:00\']);
      await _service(serial).closePort(deviceId: 1, port: 3);
      expect(serial.sent, ['<i01:300c>', '<i01:300s>']);
    });

    test('closePort: okkk ama port boşa dönmüyor → closeNotConfirmed', () async {
      // Yanlış porta giden c de okkk döner (#404) — s ile doğrulanır.
      final serial = _ScriptedSerial([r'/okkk\', r'/s:03\', r'/s:03\', r'/s:03\']);
      expect(
        await _thrown(() => _service(serial).closePort(deviceId: 1, port: 3)),
        TrayLockFailure.closeNotConfirmed,
      );
      expect(serial.sent.where((c) => c.endsWith('s>')), hasLength(3));
    });

    test('cancelUnlock: ikinci durum okumasında boşa döndü → başarılı', () async {
      final serial = _ScriptedSerial([r'/okkk\', r'/s:01\', r'/s:00\']);
      await _service(serial).cancelUnlock(deviceId: 1, port: 3);
    });

    test('cancelUnlock: çekildiyse alreadyPulled, durum sorulmaz', () async {
      final serial = _ScriptedSerial([r'/noo5\']);
      expect(await _thrown(() => _service(serial).cancelUnlock(deviceId: 1, port: 3)), TrayLockFailure.alreadyPulled);
      expect(serial.sent, ['<i01:300c>']);
    });
  });

  group('SerumTrayAddress.resolve', () {
    // Raf 2 kilitli: sağdan sola [büyük(4), orta(2), küçük(1)] → port 1, 5, 7.
    final shelves = [
      const SerumShelfLayout(orderNo: 1, trays: [SerumTray(id: 10, size: SerumTraySize.small)]),
      const SerumShelfLayout(
        orderNo: 2,
        lockType: SerumShelfLockType.locked,
        trays: [
          SerumTray(id: 20, size: SerumTraySize.large),
          SerumTray(id: 21, size: SerumTraySize.medium),
          SerumTray(id: 22, size: SerumTraySize.small),
        ],
      ),
      const SerumShelfLayout(orderNo: 3),
    ];

    test('port = avadanlık sırası, cihaz = raf sırası, maske = kapladığı alanlar', () {
      expect(
        SerumTrayAddress.resolve(shelves: shelves, cellId: 20),
        const SerumTrayAddress(deviceId: 2, port: 1, cellId: 20, alverMask: 0x0F),
      );
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 21)?.port, 2);
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 21)?.alverMask, 0x30);
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 22)?.port, 3);
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 22)?.alverMask, 0x40);
    });

    test('portlar boyuttan bağımsız sıralı: 2 orta + 4 küçük → 1-6', () {
      final shelf = SerumShelfLayout(
        orderNo: 1,
        lockType: SerumShelfLockType.locked,
        trays: [
          const SerumTray(id: 1, size: SerumTraySize.medium),
          const SerumTray(id: 2, size: SerumTraySize.medium),
          for (var id = 3; id <= 6; id++) SerumTray(id: id, size: SerumTraySize.small),
        ],
      );
      final addresses = [for (var id = 1; id <= 6; id++) SerumTrayAddress.resolve(shelves: [shelf], cellId: id)!];
      expect(addresses.map((a) => a.port), [1, 2, 3, 4, 5, 6]);
      expect(addresses.map((a) => a.alverMask), [0x03, 0x0C, 0x10, 0x20, 0x40, 0x80]);
    });

    test('4 orta → portlar 1-4', () {
      final shelf = SerumShelfLayout(
        orderNo: 1,
        lockType: SerumShelfLockType.locked,
        trays: [for (var id = 1; id <= 4; id++) SerumTray(id: id, size: SerumTraySize.medium)],
      );
      final addresses = [for (var id = 1; id <= 4; id++) SerumTrayAddress.resolve(shelves: [shelf], cellId: id)!];
      expect(addresses.map((a) => a.port), [1, 2, 3, 4]);
      expect(addresses.map((a) => a.alverMask), [0x03, 0x0C, 0x30, 0xC0]);
    });

    test('kilitsiz raf ya da bilinmeyen avadanlık → null', () {
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 10), isNull);
      expect(SerumTrayAddress.resolve(shelves: shelves, cellId: 999), isNull);
    });
  });

  group('OpenSerumTrayUseCase', () {
    const address = SerumTrayAddress(deviceId: 1, port: 3, cellId: 1, alverMask: 0x04);

    test('tümünü kilitler, hedefi açar', () async {
      final svc = MockTrayLockService(autoSimulate: false, commandDelay: Duration.zero);
      await OpenSerumTrayUseCase(svc)(address: address);
      expect(await svc.getStatus(deviceId: 1, port: 3), TrayLockStatus.unlocked);
    });

    test('rafta başka avadanlık çekiliyse trayBusy', () async {
      final svc = MockTrayLockService(autoSimulate: false, commandDelay: Duration.zero);
      await svc.unlock(deviceId: 1, port: 5, alverMask: 0x10);
      svc.simulatePull(deviceId: 1);

      MasterDrawerFailure? failure;
      try {
        await OpenSerumTrayUseCase(svc)(address: address);
      } on MasterDrawerException catch (e) {
        failure = e.failure;
      }
      expect(failure, MasterDrawerFailure.trayBusy);
    });
  });

  group('Serum kuyruğu', () {
    const slot = DrawerSlot(
      id: 346,
      orderNumber: 4,
      drawerConfig: DrawerConfig(drawerTypeId: 1, numberOfSteps: 1, deviceTypeNo: 250),
    );
    const shelf1 = DrawerUnit(id: 1701, orderNo: 1, drawerSlot: slot);
    const shelf2 = DrawerUnit(id: 1702, orderNo: 2, drawerSlot: slot);
    final groups = [
      DrawerGroup(
        slot: slot,
        units: const [shelf1, shelf2],
        serumShelves: const [
          SerumShelfLayout(id: 1701, orderNo: 1, trays: [SerumTray(id: 10, size: SerumTraySize.small)]),
          SerumShelfLayout(
            id: 1702,
            orderNo: 2,
            lockType: SerumShelfLockType.locked,
            trays: [
              SerumTray(id: 20, size: SerumTraySize.large),
              SerumTray(id: 21, size: SerumTraySize.medium),
            ],
          ),
          SerumShelfLayout(orderNo: 3),
        ],
      ),
    ];

    MedicineAssignment trayAssignment(int cellId, DrawerUnit shelf, int stepNo) => MedicineAssignment(
      cabinDrawerId: shelf.id,
      cabinDrawerDetailId: cellId,
      drawerUnit: shelf,
      cabinDrawerDetail: [DrawerCell(id: cellId, stepNo: stepNo)],
    );

    final locked21 = trayAssignment(21, shelf2, 2);
    final locked20 = trayAssignment(20, shelf2, 1);
    final unlocked10 = trayAssignment(10, shelf1, 1);

    test('forAssignment yalnızca kilitli raftaki avadanlığı çözer', () {
      expect(
        SerumTrayAddress.forAssignment(locked21, groups),
        const SerumTrayAddress(deviceId: 2, port: 2, cellId: 21, alverMask: 0x30),
      );
      expect(SerumTrayAddress.forAssignment(unlocked10, groups), isNull);
      expect(SerumTrayAddress.forAssignment(MedicineAssignment(cabinDrawerId: 1701), groups), isNull);
    });

    test('kilitli ve kilitsiz avadanlıklar tek job, raf ve avadanlık sırasıyla', () {
      final result = CabinOperationQueueBuilder.build(
        items: [locked21, unlocked10, locked20],
        assignmentOf: (a) => a,
        targetOf: (_, a) => CabinOperationTarget.fromAssignment(a, CabinOperationMode.refill),
        groups: groups,
      );

      expect(result.skipped, isEmpty);
      expect(result.jobs, hasLength(1));

      final job = result.jobs.single;
      expect(job.isSerumTrayJob, isTrue);
      expect(job.staysOpenAcrossTargets, isTrue);
      expect(job.targets.map((t) => t.assignment.cabinDrawerDetailId), [10, 20, 21]);
      expect(job.targets.map((t) => t.serumTray?.port), [null, 1, 5]);
    });

    test('seçim: serum avadanlığı raf değil avadanlık bazında', () {
      final normal = MedicineAssignment(cabinDrawerId: 1701);
      final all = [locked20, locked21, unlocked10, normal];
      final selection = AssignmentSelection()..add(locked20);

      expect(selection.contains(locked20), isTrue);
      expect(selection.contains(locked21), isFalse); // aynı raf, farklı avadanlık
      expect(selection.contains(normal), isFalse); // raf id'si normal göz sayılmaz
      expect(selection.selectedFrom(all), [locked20]);

      expect(AssignmentSelection.inGroup(groups.single, all).toSet(), {locked20, locked21, unlocked10});
      selection.toggleAll(AssignmentSelection.inGroup(groups.single, all));
      expect(selection.serumCellIds, {10, 20, 21});
      expect(selection.unitIds, isEmpty);
    });

    test('serum kapak adresi raftan bağımsız (raf no port sanılmaz)', () {
      const slotWithAddress = DrawerSlot(
        id: 346,
        address: '05',
        drawerConfig: DrawerConfig(drawerTypeId: 14, numberOfSteps: 1, deviceTypeNo: 250),
      );
      for (final shelfNo in [1, 2, 3]) {
        final address = calculateAddressFromAssignment(
          MedicineAssignment(
            drawerUnit: DrawerUnit(id: 1700 + shelfNo, compartmentNo: shelfNo, orderNo: shelfNo, drawerSlot: slotWithAddress),
          ),
        );
        expect(address.row, 5);
        expect(address.port, 1);
      }
    });

    test('avadanlık hedefi tek girişli, kayıt avadanlık göz kaydına gider', () {
      final target = CabinOperationTarget.fromAssignment(
        locked21,
        CabinOperationMode.refill,
      ).withCubicSecondary(5).withCubicMiad(DateTime.now().add(const Duration(days: 365)));

      expect(target.isKubik, isTrue);
      final rows = CabinOperationParamsMapper.cellRows(target);
      expect(rows, hasLength(1));
      expect(rows.single.detailId, 21);
      expect(rows.single.shelfNo, 2);
      expect(rows.single.compartmentNo, 2);
    });
  });

  group('Al-Ver doğrulaması', () {
    test('v1.r1: referans 0 — ilk okuma 0 değilse değişmiş sayılır', () {
      var reading = TrayKeypadReading.fresh(0);
      expect(reading.baseline, 0);
      expect(reading.matches(0), isFalse); // dokunulmadan eşleşmez
      expect(reading.matches(3), isFalse);

      reading = reading.withValue(3);
      expect(reading.matches(3), isTrue);

      // Kullanıcı ilk okumadan önce tuşlara basmış.
      expect(TrayKeypadReading.fresh(3).matches(3), isTrue);
    });

    test('beklenen adet yalnızca raf + ilaç açıkken ve alım/iadede', () {
      const slot = DrawerSlot(
        id: 346,
        drawerConfig: DrawerConfig(drawerTypeId: 14, numberOfSteps: 1, deviceTypeNo: 250),
      );
      const shelf = DrawerUnit(id: 1698, orderNo: 1, drawerSlot: slot);

      CabinOperationTarget targetFor({
        required bool drugFlag,
        required bool shelfFlag,
        CabinOperationMode mode = CabinOperationMode.intake,
      }) {
        final assignment = MedicineAssignment(
          cabinDrawerDetailId: 6836,
          drawerUnit: shelf,
          medicine: Drug(isTakeGiveButtonActive: drugFlag),
          cabinDrawerDetail: const [DrawerCell(id: 6836, stepNo: 2)],
        );
        return CabinOperationTarget.fromAssignment(assignment, mode)
            .withSerumTray(
              SerumTrayAddress(deviceId: 1, port: 2, cellId: 6836, alverMask: 0x02, isTakeGiveEnabled: shelfFlag),
            )
            .withCubicSecondary(3);
      }

      expect(targetFor(drugFlag: true, shelfFlag: true).takeGiveExpectedQuantity, 3);
      expect(targetFor(drugFlag: true, shelfFlag: true, mode: CabinOperationMode.refund).takeGiveExpectedQuantity, 3);
      expect(targetFor(drugFlag: false, shelfFlag: true).takeGiveExpectedQuantity, isNull);
      expect(targetFor(drugFlag: true, shelfFlag: false).takeGiveExpectedQuantity, isNull);
      expect(
        targetFor(drugFlag: true, shelfFlag: true, mode: CabinOperationMode.refill).takeGiveExpectedQuantity,
        isNull,
      );
    });

    test('Al-Ver yalnızca kilitli rafta geçerli', () {
      const unlocked = SerumShelfLayout(orderNo: 1, isTakeGiveEnabled: true);
      const locked = SerumShelfLayout(orderNo: 1, lockType: SerumShelfLockType.locked, isTakeGiveEnabled: true);
      expect(unlocked.isTakeGiveVerified, isFalse);
      expect(locked.isTakeGiveVerified, isTrue);
    });
  });
}
