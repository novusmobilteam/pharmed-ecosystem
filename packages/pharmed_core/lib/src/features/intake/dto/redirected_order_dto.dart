import 'package:pharmed_core/pharmed_core.dart';

class RedirectedOrderDto {
  final int? id;
  final int? materialId;
  final num? quantity;
  final bool? isEquivalent;
  final String? materialName;
  final PrescriptionItemDto? prescriptionItem;
  final int? hospitalizationId;
  final int? patientId;
  final int? stationId;
  final String? stationName;
  final int? serviceId;
  final String? serviceName;
  final int? sendStationId;
  final String? sendStationName;
  final int? sendServiceId;
  final String? sendServiceName;
  final int? sendUserId;
  final String? sendUserName;
  final DateTime? receivedDate;
  final int? receivedUserId;
  final String? receivedUserName;
  final bool? isCancel;
  final int? cancelUserId;
  final String? cancelUserName;
  final String? tcNo;
  final String? patientName;
  final String? patientSurname;
  final List<CabinStockDTO>? cabinStocks;

  RedirectedOrderDto({
    this.id,
    this.materialId,
    this.quantity,
    this.isEquivalent,
    this.materialName,
    this.prescriptionItem,
    this.hospitalizationId,
    this.patientId,
    this.stationId,
    this.stationName,
    this.serviceId,
    this.serviceName,
    this.sendStationId,
    this.sendStationName,
    this.sendServiceId,
    this.sendServiceName,
    this.sendUserId,
    this.sendUserName,
    this.receivedDate,
    this.receivedUserId,
    this.receivedUserName,
    this.isCancel,
    this.cancelUserId,
    this.cancelUserName,
    this.tcNo,
    this.patientName,
    this.patientSurname,
    this.cabinStocks,
  });

  factory RedirectedOrderDto.fromJson(Map<String, dynamic> json) {
    // Hastaneye yatış bilgisi gövdede iki yerde olabiliyor: üst seviyede
    // `patientHospitalization` ve `prescriptionDetail.prescription.patientHospitalization`.
    // PrescriptionItemDto yalnızca prescriptionDetail'in DOĞRUDAN altındaki
    // `patientHospitalization`'ı okuduğu için (RedirectedIntakeOrderDTO ile aynı
    // yaklaşım) bulduğumuzu oraya aktarıyoruz.
    final hospitalizationJson = _asMap(json['patientHospitalization']) ??
        _asMap(_asMap(_asMap(json['prescriptionDetail'])?['prescription'])?['patientHospitalization']);
    final prescriptionDetailJson = _asMap(json['prescriptionDetail']);
    final patchedDetailJson = prescriptionDetailJson == null
        ? null
        : {
            ...prescriptionDetailJson,
            if (prescriptionDetailJson['patientHospitalization'] == null && hospitalizationJson != null)
              'patientHospitalization': hospitalizationJson,
          };

    // Hasta adı/soyadı üst seviyede boş gelirse `patient` ya da yatıştaki hastadan al.
    final patientJson = _asMap(json['patient']) ?? _asMap(hospitalizationJson?['patient']);

    return RedirectedOrderDto(
      id: json['id'] as int?,
      materialId: json['materialId'] as int?,
      quantity: json['quantity'] as num?,
      isEquivalent: json['isEquivalent'] as bool?,
      materialName: _asString(json['material']),
      prescriptionItem: patchedDetailJson == null ? null : PrescriptionItemDto.fromJson(patchedDetailJson),
      hospitalizationId: (json['patientHospitalizationId'] ?? hospitalizationJson?['id']) as int?,
      patientId: (json['patientId'] ?? patientJson?['id']) as int?,
      stationId: json['stationId'] as int?,
      stationName: _asString(json['station']),
      serviceId: json['serviceId'] as int?,
      serviceName: _asString(json['service']),
      sendStationId: json['sendStationId'] as int?,
      sendStationName: _asString(json['sendStation']),
      sendServiceId: json['sendServiceId'] as int?,
      sendServiceName: _asString(json['sendService']),
      sendUserId: json['sendUserId'] as int?,
      sendUserName: _asString(json['sendUser']),
      receivedDate: json['receiveDate'] is String ? DateTime.tryParse(json['receiveDate'] as String) : null,
      receivedUserId: json['receiveUserId'] as int?,
      receivedUserName: _asString(json['receiveUser']),
      isCancel: json['isCancel'] as bool?,
      cancelUserId: json['cancelUserId'] as int?,
      cancelUserName: _asString(json['cancelUser']),
      tcNo: _nonEmpty(json['tcNo']) ?? _nonEmpty(patientJson?['tcNo']),
      patientName: _nonEmpty(json['name']) ?? _nonEmpty(patientJson?['name']),
      patientSurname: _nonEmpty(json['surname']) ?? _nonEmpty(patientJson?['surname']),
      cabinStocks: (json['cabinDrawrStocks'] as List<dynamic>?)
          ?.whereType<Map<String, dynamic>>()
          .map(CabinStockDTO.fromJson)
          .toList(),
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) => value is Map<String, dynamic> ? value : null;

  /// Bazı alanlar (station/service/sendUser…) backend'de navigation property;
  /// String gelirse al, nesne gelirse `name` (+ `surname`) birleştir.
  static String? _asString(dynamic value) {
    if (value is String) return value;
    if (value is Map) {
      final fullName = [value['name'], value['surname']]
          .whereType<String>()
          .where((part) => part.trim().isNotEmpty)
          .join(' ');
      return fullName.isEmpty ? null : fullName;
    }
    return null;
  }

  static String? _nonEmpty(dynamic value) => value is String && value.trim().isNotEmpty ? value : null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'materialId': materialId,
      'quantity': quantity,
      'isEquivalent': isEquivalent,
      'materialName': materialName,
      'prescriptionItem': prescriptionItem?.toJson(),
      'hospitalizationId': hospitalizationId,
      'patientId': patientId,
      'stationId': stationId,
      'stationName': stationName,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'sendStationId': sendStationId,
      'sendStationName': sendStationName,
      'sendServiceId': sendServiceId,
      'sendServiceName': sendServiceName,
      'sendUserId': sendUserId,
      'sendUserName': sendUserName,
      'receivedDate': receivedDate?.toIso8601String(),
      'receivedUserId': receivedUserId,
      'receivedUserName': receivedUserName,
      'isCancel': isCancel,
      'cancelUserId': cancelUserId,
      'cancelUserName': cancelUserName,
      'tcNo': tcNo,
      'patientName': patientName,
      'patientSurname': patientSurname,
      'cabinStocks': cabinStocks?.map((e) => e.toJson()).toList(),
    };
  }
}
