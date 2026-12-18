// [SWTEST-CORE-007] Sahte RFID: kabindeki etiketlerin elle yönetilmesi.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/hardware/rfid/mock/mock_rfid_controller.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_hardware/pharmed_hardware.dart';

void main() {
  late MockRfidService service;
  late MockRfidController controller;

  setUp(() {
    service = MockRfidService();
    controller = MockRfidController(service);
  });

  tearDown(() => controller.dispose());

  final cabin = {'C1': CabinExpectedEpc(rfidTag: 'C1'), 'C2': CabinExpectedEpc(rfidTag: 'C2')};

  test('dolum: kabin etiketleri kabinde başlar, konacaklar kabinde değil', () {
    controller.report(title: 'Dolum', move: MockRfidMove.place, operationEpcs: {'N1'}, cabinTags: cabin);
    expect(service.tags.value.keys.toSet(), {'C1', 'C2'});

    controller.applyExpectedMove();
    expect(service.tags.value.keys.toSet(), {'C1', 'C2', 'N1'});
  });

  test('alım: işlem etiketi kabinde başlar, beklenen hareket çıkarır', () {
    controller.report(title: 'Alım', move: MockRfidMove.remove, operationEpcs: {'C1'}, cabinTags: cabin);
    expect(service.tags.value.keys.toSet(), {'C1', 'C2'});

    controller.applyExpectedMove();
    expect(service.tags.value.keys.toSet(), {'C2'});
  });

  test('kullanıcının çıkardığı etiket sonraki işlemde geri konmaz', () {
    controller.report(title: 'Sayım', move: MockRfidMove.keep, operationEpcs: const {}, cabinTags: cabin);
    controller.toggle('C2');
    controller.report(title: 'Sayım', move: MockRfidMove.keep, operationEpcs: const {}, cabinTags: cabin);
    expect(service.tags.value.keys.toSet(), {'C1'});

    controller.resetToCabinList();
    expect(service.tags.value.keys.toSet(), {'C1', 'C2'});
  });

  test('yabancı etiket kabine konur ve diğer etiketlerde listelenir', () {
    controller.report(title: 'Sayım', move: MockRfidMove.keep, operationEpcs: const {}, cabinTags: cabin);
    controller.addForeignTag();
    final foreign = service.tags.value.keys.firstWhere((e) => !cabin.containsKey(e));
    expect(controller.labelOf(foreign), 'Yabancı etiket #1');
    expect(controller.otherEpcs, contains(foreign));
  });

  test('inventory okuyucunun gördüğü etiketleri yayar', () async {
    service.putTag('X1');
    await service.connect('mock', 0);
    final first = await service.startInventory().first;
    expect(first.epc, 'X1');
    await service.stopInventory();
  });
}
