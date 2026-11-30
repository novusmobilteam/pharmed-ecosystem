import 'package:pharmed_core/pharmed_core.dart';

/// [SWREQ-MGR-REPORT-REFUND-001] İade raporlarının türü — dört rapor tek
/// ekranda birleşir, her tür kendi servisinden okunur (#305).
enum RefundReportType {
  /// Hasta İade Listesi — hasta bazında ilaç iadeleri.
  patient('patientRefundList'),

  /// İade Listesi.
  refund('refundList'),

  /// Eksik İade Listesi.
  missing('missingRefundList'),

  /// Eczaneye İade Listesi.
  pharmacy('pharmacyRefundList');

  const RefundReportType(this.endpoint);

  /// `/Report/{endpoint}`
  final String endpoint;
}

/// İade raporu satırı — dört rapor türü de aynı alanları taşır.
class RefundReport {
  final int? id;
  final int? stationId;
  final String? stationName;
  final String? cabin;
  final int? returnFormId;

  /// İade şekli (servisin döndüğü metin).
  final String? returnForm;
  final int? materialId;
  final Medicine? medicine;
  final String? materialCode;
  final String? barcode;
  final String? materialName;

  /// İade miktarı — backend'in ham değeri (ölçü birimli ilaçta ml).
  final num? returnQuantity;
  final String? description;
  final int? patientCode;
  final String? patientTcNo;
  final String? patientFullName;
  final DateTime? operationDate;
  final DateTime? refundDate;
  final DateTime? refundReceiveDate;

  /// İlacı kabinden alan kullanıcı.
  final String? cabinCollectUserFullName;

  /// Eczaneye iadeyi alan kullanıcı.
  final String? pharmacyReceiveUserFullName;

  /// İade eden kullanıcı.
  final String? refundUserFullName;
  final int? prescriptionDetailId;
  final bool isCancel;
  final bool isApproved;

  const RefundReport({
    this.id,
    this.stationId,
    this.stationName,
    this.cabin,
    this.returnFormId,
    this.returnForm,
    this.materialId,
    this.medicine,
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
    this.isCancel = false,
    this.isApproved = false,
  });
}
