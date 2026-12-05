// [SWREQ-DATA-ASSIGNMENT-001] Mobil kabin göz → hasta atamalarının kabin bazlı
// sorgusu (`GET /CabinMobileDrawrQuantity/cabin/{cabinId}`) — Manager İstasyon
// Stok Veri ekranı (#418).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// Test ortamından alınan yanıt; kişisel alanlar sahte değerlerle değiştirildi.
const _response = r'''
{
  "statusCode": 200,
  "isSuccess": true,
  "data": [
    {
      "filledMaterials": [
        {
          "id": 25,
          "name": "Arvales",
          "barcode": "8699542420982",
          "institutionCode": null,
          "sutCode": null,
          "ubbCode": null,
          "firmId": 13,
          "materialTypeId": null,
          "countTypeId": 2,
          "dailyMaxUsage": null,
          "returnFormId": 1,
          "definition": "Arvales",
          "code": "1235612",
          "prescriptionTypeId": 1,
          "purchaseFormId": 1,
          "collectNote": "çoklu hasta erişimi var",
          "returnNote": "ECZANEYE İADE",
          "destructionNote": "ÇÖPE AT",
          "dose": 1,
          "doseUnitId": 10,
          "drugTypeId": 38,
          "isQrCode": true,
          "isTakeGiveButtonActive": false,
          "piece": 5,
          "drugClassId": 1,
          "isMeasureUnit": false,
          "doseMeasureUnit": 10,
          "unitMeasureId": 10,
          "volume": 500,
          "unitVolumeId": 9,
          "dosageFormUnitId": 2,
          "atcCode": "123456",
          "isActive": true,
          "isMultiplePatientAccess": true,
          "isCanLowerDose": true,
          "isSingleUse": true,
          "isCameraRecording": true,
          "isWastagePharmacyApproval": true,
          "isWastageOrderRenewed": true,
          "isWitnessedPurchase": true,
          "isWastageWitnessedPurchase": true,
          "isDestroyable": true,
          "isIndependentMaterial": true,
          "equivalentCode": "",
          "isMaterial": true,
          "isNotSerumCabinetMaxValue": false,
          "isNotCubicDrawrMaxValue": false,
          "isRfidCard": false,
          "doseUnit": {
            "id": 10,
            "name": "ML",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:40.060803"
          },
          "unitMeasure": {
            "id": 10,
            "name": "ML",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:40.060803"
          },
          "unitVolume": {
            "id": 9,
            "name": "MG",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:34.055274"
          },
          "dosageFormUnit": {
            "id": 2,
            "name": "Şişe",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2026-02-09T15:51:52.664768"
          },
          "firm": {
            "id": 13,
            "name": "adasfasf",
            "taxOffice": "asdasfasda",
            "taxNo": 1000000000,
            "firmTypeId": 3,
            "operationId": null,
            "isDeleted": true,
            "createdDate": "2025-07-04T11:20:24.053128"
          },
          "drugType": {
            "id": 38,
            "name": "TABLET",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2026-03-02T20:02:40.995617"
          },
          "drugClass": {
            "id": 1,
            "name": "Ağrı Kesici",
            "isActive": false,
            "operationId": null,
            "isDeleted": true,
            "createdDate": "2025-04-16T14:33:57.204498"
          },
          "materialType": null,
          "operationId": 18494,
          "isDeleted": false,
          "createdDate": "2026-02-10T15:56:20.599648"
        },
        {
          "id": 28,
          "name": "PARTEMOL 10 MG",
          "barcode": "1242151",
          "institutionCode": null,
          "sutCode": null,
          "ubbCode": null,
          "firmId": 12,
          "materialTypeId": null,
          "countTypeId": 2,
          "dailyMaxUsage": null,
          "returnFormId": 1,
          "definition": "PARTEMOL",
          "code": "243242",
          "prescriptionTypeId": 1,
          "purchaseFormId": 2,
          "collectNote": "ÇOKLU DOZ ÇOKLU HASTA ERİŞİM",
          "returnNote": "İADE ECZNEYE",
          "destructionNote": "ŞAHİTLİ İMHA VE ECZANE ONAYI",
          "dose": 100,
          "doseUnitId": 10,
          "drugTypeId": 38,
          "isQrCode": true,
          "isTakeGiveButtonActive": false,
          "piece": 0,
          "drugClassId": 5,
          "isMeasureUnit": true,
          "doseMeasureUnit": 100,
          "unitMeasureId": 10,
          "volume": 5,
          "unitVolumeId": 10,
          "dosageFormUnitId": 2,
          "atcCode": "2424243",
          "isActive": true,
          "isMultiplePatientAccess": false,
          "isCanLowerDose": true,
          "isSingleUse": false,
          "isCameraRecording": false,
          "isWastagePharmacyApproval": false,
          "isWastageOrderRenewed": false,
          "isWitnessedPurchase": false,
          "isWastageWitnessedPurchase": false,
          "isDestroyable": true,
          "isIndependentMaterial": false,
          "equivalentCode": "12345",
          "isMaterial": true,
          "isNotSerumCabinetMaxValue": false,
          "isNotCubicDrawrMaxValue": false,
          "isRfidCard": false,
          "doseUnit": {
            "id": 10,
            "name": "ML",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:40.060803"
          },
          "unitMeasure": {
            "id": 10,
            "name": "ML",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:40.060803"
          },
          "unitVolume": {
            "id": 10,
            "name": "ML",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-29T15:10:40.060803"
          },
          "dosageFormUnit": {
            "id": 2,
            "name": "Şişe",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2026-02-09T15:51:52.664768"
          },
          "firm": {
            "id": 12,
            "name": "Deneme",
            "taxOffice": "Daire",
            "taxNo": 1000000000,
            "firmTypeId": 1,
            "operationId": null,
            "isDeleted": true,
            "createdDate": "2025-07-04T11:20:06.757754"
          },
          "drugType": {
            "id": 38,
            "name": "TABLET",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2026-03-02T20:02:40.995617"
          },
          "drugClass": {
            "id": 5,
            "name": "Ateş Düşürücü",
            "isActive": true,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2025-08-18T10:24:39.304837"
          },
          "materialType": null,
          "operationId": 8363,
          "isDeleted": false,
          "createdDate": "2026-02-24T14:37:52.763218"
        }
      ],
      "id": 145,
      "cabinId": 116,
      "cabinDrawrDetailId": 9721,
      "cabinDrawrDetail": {
        "id": 9721,
        "cabinDrawrId": 2367,
        "stepNo": 4,
        "toolSize": null,
        "parentDetailId": null,
        "cabinDrawr": {
          "id": 2367,
          "cabinDesignId": 496,
          "compartmentNo": 4,
          "orderNo": 1,
          "toolType": null,
          "isTakeGiveButtonActive": null,
          "cabinDesign": {
            "id": 496,
            "drawrDetailId": 41,
            "cabinId": 116,
            "orderNumber": 1,
            "address": "1",
            "isReturnDrawerHere": false,
            "drawrDetail": {
              "id": 41,
              "drawrId": 15,
              "numberOfSteps": 1,
              "no": 1001,
              "stepMultiplier": 1,
              "drawr": {
                "id": 15,
                "name": "MB",
                "compartmentCount": 1,
                "isMultipleMaterialInput": true,
                "isKubik": false,
                "isMobileDrawr": true,
                "isActive": true,
                "operationId": null,
                "isDeleted": false,
                "createdDate": "2025-09-23T10:28:10.427002"
              },
              "operationId": null,
              "isDeleted": false,
              "createdDate": "2025-09-23T10:28:10.427002"
            },
            "cabin": {
              "id": 116,
              "stationId": 63,
              "no": null,
              "name": "antalya mobil",
              "isActive": true,
              "type": 5,
              "comPortsId": 3,
              "baudRatesId": null,
              "paritiesId": null,
              "dataBits": null,
              "stopBits": null,
              "colorHexCode": null,
              "sequenceNo": null,
              "cameraNo": null,
              "dvrIp": "",
              "isRfidEnabled": null,
              "rfidIp": null,
              "rfidPort": null,
              "station": null,
              "operationId": 37737,
              "isDeleted": false,
              "createdDate": "2026-12-04T15:35:58.176585"
            },
            "operationId": 38674,
            "isDeleted": false,
            "createdDate": "2026-12-05T12:22:45.642752"
          },
          "operationId": 38674,
          "isDeleted": false,
          "createdDate": "2026-12-05T12:22:45.695584"
        },
        "operationId": 38674,
        "isDeleted": false,
        "createdDate": "2026-12-05T12:22:45.774466"
      },
      "bedId": 114,
      "bed": {
        "id": 114,
        "name": "K124-4",
        "roomId": 30,
        "room": {
          "id": 30,
          "name": "K124",
          "serviceId": 3,
          "service": {
            "id": 3,
            "name": "Kardiyoloji",
            "branchId": 36,
            "userId": 6,
            "isActive": true,
            "user": null,
            "branch": null,
            "operationId": null,
            "isDeleted": false,
            "createdDate": "2026-04-09T12:01:54.635461"
          },
          "operationId": null,
          "isDeleted": false,
          "createdDate": "2026-09-30T11:07:59.954526"
        },
        "operationId": null,
        "isDeleted": false,
        "createdDate": "2026-09-30T11:07:59.960089"
      },
      "patientHospitalization": {
        "id": 388,
        "code": 860509578,
        "patientId": 165,
        "physicalServiceId": 3,
        "inpatientServiceId": 3,
        "doctorId": 6,
        "roomId": 30,
        "bedId": 114,
        "hbysRoomNo": null,
        "hbysBedNo": null,
        "description": null,
        "admissionDate": "2026-12-03T21:19:44.4123",
        "exitDate": null,
        "isUrgent": false,
        "isBaby": false,
        "mergePatientHospitalizationId": null,
        "isMergedWithUrgentPatient": null,
        "patient": {
          "id": 165,
          "tcNo": "11111111111",
          "weigh": 89,
          "name": "İbrahim",
          "surname": "Yıldız",
          "birtDate": "1965-07-27T00:00:00",
          "genderType": 1,
          "motherName": "Anne",
          "fatherName": "Baba",
          "phone": "05000000000",
          "address": "-",
          "description": null,
          "protocolNo": "118072068",
          "operationId": 37499,
          "isDeleted": false,
          "createdDate": "2026-12-03T21:20:51.844631"
        },
        "physicalService": {
          "id": 3,
          "name": "Kardiyoloji",
          "branchId": 36,
          "userId": 6,
          "isActive": true,
          "user": null,
          "branch": null,
          "operationId": null,
          "isDeleted": false,
          "createdDate": "2026-04-09T12:01:54.635461"
        },
        "inpatientService": {
          "id": 3,
          "name": "Kardiyoloji",
          "branchId": 36,
          "userId": 6,
          "isActive": true,
          "user": null,
          "branch": null,
          "operationId": null,
          "isDeleted": false,
          "createdDate": "2026-04-09T12:01:54.635461"
        },
        "mergePatientHospitalization": null,
        "doctor": null,
        "room": null,
        "bed": null,
        "operationId": 38714,
        "isDeleted": false,
        "createdDate": "2026-12-03T21:20:52.865564"
      }
    }
  ],
  "totalCount": -1,
  "groupCount": -1
}
''';

void main() {
  final data = jsonDecode(_response)['data'] as List<dynamic>;

  test('listParser yanıtı BedAssignmentDto listesine çevirir', () {
    final dtos = BaseRemoteDataSource.listParser(BedAssignmentDto.fromJson)(data)!;

    expect(dtos, hasLength(1));
    final dto = dtos.single;
    expect(dto.id, 145);
    expect(dto.cabinId, 116);
    expect(dto.cabinDrawrDetailId, 9721);
    expect(dto.bedId, 114);
    expect(dto.filledMaterials, hasLength(2));
  });

  test('mapper gözdeki ilaçları, hastayı ve göz kimliğini entity\'ye taşır', () {
    final dto = BedAssignmentDto.fromJson(data.first as Map<String, dynamic>);
    final entity = const PatientAssignmentMapper().toEntity(dto);

    // Tabloyu ve paneli göze bağlayan alan: cabinDrawrDetailId = MobileDrawerCell.id
    expect(entity.cellId, 9721);
    expect(entity.cell?.unitId, 2367);
    expect(entity.filledMedicines.map((m) => m.name), ['Arvales', 'PARTEMOL 10 MG']);
    expect(entity.hospitalization?.patient?.fullName, 'İbrahim Yıldız');
    expect(entity.hospitalization?.patient?.initials, 'İY');
    expect(entity.hospitalization?.patient?.protocolNo, '118072068');
    expect(entity.bed?.name, 'K124-4');
    expect(entity.bed?.room?.name, 'K124');
    expect(entity.bed?.room?.service?.name, 'Kardiyoloji');
  });

  test('filledMaterials olmayan yanıtta (currentStation servisi) boş liste', () {
    final dto = BedAssignmentDto.fromJson({'id': 1, 'cabinDrawrDetailId': 5});
    final entity = const PatientAssignmentMapper().toEntity(dto);

    expect(dto.filledMaterials, isEmpty);
    expect(entity.filledMedicines, isEmpty);
    expect(entity.cellId, 5);
  });
}
