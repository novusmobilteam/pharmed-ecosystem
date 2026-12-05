// [SWREQ-DATA-REPORT-001] İstasyon Isı Listesi raporu yanıtının parse edilmesi (#416).
//
// Backend sayısal alanları decimal tutar; aynı alan JSON'da `0.0000000000`
// (double) ya da `15` (int) gelebilir. Önceden `outsideTemperature` `int?`
// olarak doğrudan atandığı için TypeError fırlıyor ve tüm liste düşüyordu.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// Sahadan alınan gerçek `/Report/stationTemperatureList` yanıtı (kısaltılmış).
const _response = '''
{
  "isSuccess": true,
  "statusCode": 200,
  "totalCount": 2,
  "data": [
    {
      "id": 20230,
      "dateTime": "2026-12-05T11:52:03.327479",
      "stationId": 4,
      "stationName": "FAS ARABA 4",
      "cabinId": 10003,
      "cabinName": "Fas servis 4",
      "insideTemperature": 26.0000000000,
      "outsideTemperature": 0.0000000000,
      "humidity": 38.7000000000,
      "bottomTemperatureInside": 15,
      "topTemperatureInside": 28,
      "bottomTemperatureOutside": 15,
      "topTemperatureOutside": 28,
      "bottomLimitHumidity": 50,
      "topLimitHumidity": 60,
      "isInsideTemperatureOutOfRange": false,
      "isOutsideTemperatureOutOfRange": true,
      "isHumidityOutOfRange": true,
      "isOutOfRange": true
    },
    {
      "id": 20229,
      "dateTime": "2026-12-05T11:46:58.9948772",
      "stationId": 4,
      "stationName": "FAS ARABA 4",
      "cabinId": 10003,
      "cabinName": "Fas servis 4",
      "insideTemperature": 26,
      "outsideTemperature": 0,
      "humidity": 38.7,
      "bottomTemperatureInside": 15.0,
      "topTemperatureInside": 28.0,
      "bottomTemperatureOutside": 15.0,
      "topTemperatureOutside": 28.0,
      "bottomLimitHumidity": 50.0,
      "topLimitHumidity": 60.0,
      "isInsideTemperatureOutOfRange": false,
      "isOutsideTemperatureOutOfRange": true,
      "isHumidityOutOfRange": true,
      "isOutOfRange": true
    }
  ]
}
''';

void main() {
  group('CabinTemperatureValueDto.fromJson', () {
    final items = (jsonDecode(_response)['data'] as List).cast<Map<String, dynamic>>();

    test('double gelen ölçüm alanlarını okur (dış sıcaklık 0.0000000000)', () {
      final dto = CabinTemperatureValueDto.fromJson(items[0]);

      expect(dto.id, 20230);
      expect(dto.insideTemperature, 26.0);
      expect(dto.outsideTemperature, 0.0);
      expect(dto.humidity, 38.7);
      expect(dto.bottomTemperatureInside, 15);
      expect(dto.topLimitHumidity, 60);
      expect(dto.isOutOfRange, isTrue);
    });

    test('ölçümler int, limitler double gelse de patlamaz', () {
      final dto = CabinTemperatureValueDto.fromJson(items[1]);

      expect(dto.insideTemperature, 26.0);
      expect(dto.outsideTemperature, 0.0);
      expect(dto.bottomTemperatureInside, 15);
      expect(dto.topTemperatureOutside, 28);
      expect(dto.bottomLimitHumidity, 50);
    });

    test('7 haneli kesirli saniyeli tarihi parse eder', () {
      final dto = CabinTemperatureValueDto.fromJson(items[1]);

      expect(dto.createdDate, DateTime(2026, 12, 5, 11, 46, 58, 994, 877));
    });

    test('eksik / null alanlarda hata vermez', () {
      final dto = CabinTemperatureValueDto.fromJson({'id': 1, 'outsideTemperature': null});

      expect(dto.id, 1);
      expect(dto.outsideTemperature, isNull);
      expect(dto.createdDate, isNull);
    });
  });

  test('apiResponseListParser tüm sayfayı entity listesine çevirir', () {
    final parser = BaseRemoteDataSource.apiResponseListParser(CabinTemperatureValueDto.fromJson);
    final response = parser(jsonDecode(_response))!;

    expect(response.isSuccess, isTrue);
    expect(response.totalCount, 2);
    expect(response.data, hasLength(2));

    final entities = const CabinTemperatureValueMapper().toEntityList(response.data!);
    expect(entities.first.outsideTemperature, 0.0);
    expect(entities.first.createdDate, isNotNull);
  });

  test('mapper toDto ölçüm ve tarih alanlarını korur', () {
    final dto = CabinTemperatureValueDto.fromJson(
      (jsonDecode(_response)['data'] as List).first as Map<String, dynamic>,
    );
    const mapper = CabinTemperatureValueMapper();
    final roundTrip = mapper.toDto(mapper.toEntity(dto));

    expect(roundTrip.createdDate, dto.createdDate);
    expect(roundTrip.insideTemperature, dto.insideTemperature);
    expect(roundTrip.outsideTemperature, dto.outsideTemperature);
    expect(roundTrip.humidity, dto.humidity);
  });
}
