import 'package:pharmed_core/pharmed_core.dart';

/// GET /Report/{patientRefundList|refundList|missingRefundList|pharmacyRefundList}
/// → liste elemanı. Dört servis de aynı şemayı döner.
class RefundReportDto {
  final int? id;
  final int? stationId;
  final String? stationName;
  final String? cabin;
  final int? returnFormId;
  final String? returnForm;
  final int? materialId;
  final MedicineDto? material;
  final String? materialCode;
  final String? barcode;
  final String? materialName;
  final num? returnQuantity;
  final String? description;
  final int? patientCode;
  final String? patientTcNo;
  final String? patientFullName;
  final DateTime? operationDate;
  final DateTime? refundDate;
  final DateTime? refundReceiveDate;
  final String? cabinCollectUserFullName;
  final String? pharmacyReceiveUserFullName;
  final String? refundUserFullName;
  final int? prescriptionDetailId;
  final int? receiveUserId;
  final int? cancelUserId;
  final bool? isCancel;
  final bool? isDeleted;
  final bool? isApproved;

  const RefundReportDto({
    this.id,
    this.stationId,
    this.stationName,
    this.cabin,
    this.returnFormId,
    this.returnForm,
    this.materialId,
    this.material,
    this.materialCode,
    this.barcode,
    this.materialName,
    this.returnQuantity,
    this.description,
    this.patientCode,
    this.patientTcNo,
    this.patientFullName,
    this.operationDate,
    this.refundDate,
    this.refundReceiveDate,
    this.cabinCollectUserFullName,
    this.pharmacyReceiveUserFullName,
    this.refundUserFullName,
    this.prescriptionDetailId,
    this.receiveUserId,
    this.cancelUserId,
    this.isCancel,
    this.isDeleted,
    this.isApproved,
  });

  static DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

  factory RefundReportDto.fromJson(Map<String, dynamic> json) {
    return RefundReportDto(
      id: json['id'] as int?,
      stationId: json['stationId'] as int?,
      stationName: json['stationName'] as String?,
      cabin: json['cabin'] as String?,
      returnFormId: json['returnFormId'] as int?,
      returnForm: json['returnForm'] as String?,
      materialId: json['materialId'] as int?,
      material: json['material'] is Map<String, dynamic>
          ? MedicineDto.fromJson(json['material'] as Map<String, dynamic>)
          : null,
      materialCode: json['materialCode'] as String?,
      barcode: json['barcode'] as String?,
      materialName: json['materialName'] as String?,
      returnQuantity: json['returnQuantity'] as num?,
      description: json['description'] as String?,
      patientCode: (json['patientCode'] as num?)?.toInt(),
      patientTcNo: json['patientTcNo'] as String?,
      patientFullName: json['patientFullName'] as String?,
      operationDate: _date(json['operationDate']),
      refundDate: _date(json['refundDate']),
      refundReceiveDate: _date(json['refundReceiveDate']),
      cabinCollectUserFullName: json['cabinCollectUserFullName'] as String?,
      pharmacyReceiveUserFullName: json['pharmacyReceiveUserFullName'] as String?,
      refundUserFullName: json['refundUserFullName'] as String?,
      prescriptionDetailId: json['prescriptionDetailId'] as int?,
      receiveUserId: json['receiveUserId'] as int?,
      cancelUserId: json['cancelUserId'] as int?,
      isCancel: json['isCancel'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isApproved: json['isApproved'] as bool?,
    );
  }
}
