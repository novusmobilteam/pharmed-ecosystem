// Yönlendirilmiş order listesi backend modeli ile DTO parse'ı (#513).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';

void main() {
  late Map<String, dynamic> item;

  setUpAll(() {
    final raw = File('test/features/redirected_orders/fixtures/redirected_orders_response.json').readAsStringSync();
    final body = jsonDecode(raw) as Map<String, dynamic>;
    item = (body['data'] as List).first as Map<String, dynamic>;
  });

  test('backend modelinin tamamı hatasız parse edilir', () {
    expect(() => RedirectedOrderDto.fromJson(item), returnsNormally);
  });

  test('alan adları backend modeline göre okunur', () {
    final dto = RedirectedOrderDto.fromJson(item);

    expect(dto.id, 42);
    expect(dto.hospitalizationId, 7);
    expect(dto.patientId, 9);
    expect(dto.materialName, 'string');
    expect(dto.receivedUserName, 'string');
    expect(dto.cancelUserName, 'string');
    expect(dto.receivedDate, isNull);
    expect(dto.cabinStocks, hasLength(1));
  });

  test('üst seviyede hasta adı boşsa yatıştaki hastadan alınır', () {
    final dto = RedirectedOrderDto.fromJson(item);

    expect(dto.patientName, 'Ayşe');
    expect(dto.patientSurname, 'Yılmaz');
  });

  test('prescriptionDetail: nesne olarak gelen doktor ve yatış bilgisi okunur', () {
    final dto = RedirectedOrderDto.fromJson(item);

    expect(dto.prescriptionItem, isNotNull);
    expect(dto.prescriptionItem!.doctor, 'Mehmet Kaya');
    expect(dto.prescriptionItem!.hospitalization?.id, 7);
    // lastMovement.prescriptionDetail string geliyor; parse düşmemeli.
    expect(dto.prescriptionItem!.lastMovement?.prescriptionItem, isNull);
  });

  test('receiveDate dolu gelirse okunur', () {
    final dto = RedirectedOrderDto.fromJson({...item, 'receiveDate': '2026-12-14T13:26:32.796Z'});

    expect(dto.receivedDate, DateTime.utc(2026, 12, 14, 13, 26, 32, 796));
  });

  test('doctor String gelirse olduğu gibi korunur', () {
    final dto = PrescriptionItemDto.fromJson({'id': 1, 'doctor': 'Dr. Ali Veli'});

    expect(dto.doctor, 'Dr. Ali Veli');
  });
}
