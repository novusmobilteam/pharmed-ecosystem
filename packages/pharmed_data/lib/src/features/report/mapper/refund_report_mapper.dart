import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// RefundReportDto → RefundReport (#305).
class RefundReportMapper {
  const RefundReportMapper();

  RefundReport toEntity(RefundReportDto dto) {
    return RefundReport(
      id: dto.id,
      stationId: dto.stationId,
      stationName: dto.stationName,
      cabin: dto.cabin,
      returnFormId: dto.returnFormId,
      returnForm: dto.returnForm,
      materialId: dto.materialId,
      medicine: const MedicineMapper().toEntityOrNull(dto.material),
      materialCode: dto.materialCode,
      barcode: dto.barcode,
      materialName: dto.materialName,
      returnQuantity: dto.returnQuantity,
      description: dto.description,
      patientCode: dto.patientCode,
      patientTcNo: dto.patientTcNo,
      patientFullName: dto.patientFullName,
      operationDate: dto.operationDate,
      refundDate: dto.refundDate,
      refundReceiveDate: dto.refundReceiveDate,
      cabinCollectUserFullName: dto.cabinCollectUserFullName,
      pharmacyReceiveUserFullName: dto.pharmacyReceiveUserFullName,
      refundUserFullName: dto.refundUserFullName,
      prescriptionDetailId: dto.prescriptionDetailId,
      isCancel: dto.isCancel ?? false,
      isApproved: dto.isApproved ?? false,
    );
  }

  List<RefundReport> toEntityList(List<RefundReportDto> dtos) => dtos.map(toEntity).toList();
}
