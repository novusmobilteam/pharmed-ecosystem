import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// PrescriptionItem ↔ PrescriptionItemDTO dönüşümleri.
///
/// [SWREQ-CORE-MED-RX-001] Ölçü birimli ilaçta backend dozu ml tutar; entity
/// ölçü birimi adedi taşır (40 ml, 20 ml ölçü → 2) (#301).
class PrescriptionItemMapper {
  const PrescriptionItemMapper();

  PrescriptionItem toEntity(PrescriptionItemDto dto) {
    final medicine = const MedicineMapper().toEntityOrNull(dto.medicine);
    num? units(num? v) => v == null ? null : (medicine?.prescriptionUnitsOf(v) ?? v);
    return PrescriptionItem(
      id: dto.id,
      prescriptionId: dto.prescriptionId,
      patientRegistrationId: dto.hospitalizationId,
      physicalServiceId: dto.physicalServiceId,
      inpatientServiceId: dto.inpatientServiceId,
      doctorId: dto.doctorId,
      medicineId: dto.medicineId,
      dosePiece: units(dto.dosePiece),
      receiveDosePiece: units(dto.receiveDosePiece),
      firstDoseEmergency: dto.firstDoseEmergency,
      askDoctor: dto.askDoctor,
      inCaseOfNecessity: dto.inCaseOfNecessity,
      times: dto.times,
      time: dto.time,
      description: dto.description,
      deleteDescription: dto.deleteDescription,
      removed: dto.removed,
      barcode: dto.barcode,
      sutCode: dto.sutCode,
      ubbCode: dto.ubbCode,
      atcCode: dto.atcCode,
      isQrCode: dto.isQrCode,
      qrCode: dto.qrCode,
      prescriptionDate: dto.prescriptionDate,
      protocolNo: dto.protocolNo,
      patientName: _parsePatientName(dto),
      rfidTag: dto.rfidTag,
      applicationDate: dto.applicationDate,
      applicationUser: const UserMapper().toEntityOrNull(dto.applicationUser),
      qrCodeCount: dto.qrCodeCount,
      missingQrCodeCount: dto.missingQrCodeCount,
      warning: dto.warning,

      // Enum Dönüşümleri
      requestType: RequestType.fromId(dto.requestType),

      // Alt Mapperlar
      physicalService: const ServiceMapper().toEntityOrNull(dto.physicalService),
      inpatientService: const ServiceMapper().toEntityOrNull(dto.inpatientService),
      medicine: medicine,
      prescription: const PrescriptionMapper().toEntityOrNull(dto.prescription),
      doctor: User.fromIdAndFullName(id: dto.doctorId, fullName: dto.doctor),
      hospitalization: HospitalizationMapper().toEntityOrNull(dto.hospitalization),

      // Son Hareket
      lastMovement: PrescriptionItemMovementMapper().toEntityOrNull(dto.lastMovement),
    );
  }

  PrescriptionItemDto toDto(PrescriptionItem entity) {
    final dose = entity.dosePiece;
    return PrescriptionItemDto(
      id: entity.id,
      prescriptionId: entity.prescriptionId,
      hospitalizationId: entity.patientRegistrationId,
      physicalServiceId: entity.physicalServiceId,
      inpatientServiceId: entity.inpatientServiceId,
      doctorId: entity.doctorId,
      doctor: entity.doctor?.fullName,
      medicineId: entity.medicineId,
      dosePiece: dose == null ? null : (entity.medicine?.prescriptionAmountOf(dose) ?? dose),
      requestType: entity.requestType?.id,
      firstDoseEmergency: entity.firstDoseEmergency,
      askDoctor: entity.askDoctor,
      inCaseOfNecessity: entity.inCaseOfNecessity,
      times: entity.times,
      time: entity.time,
      description: entity.description,
      deleteDescription: entity.deleteDescription,
      removed: entity.removed,
      barcode: entity.barcode,
      sutCode: entity.sutCode,
      ubbCode: entity.ubbCode,
      atcCode: entity.atcCode,
      isQrCode: entity.isQrCode,
      qrCode: entity.qrCode,
      prescriptionDate: entity.prescriptionDate,
      protocolNo: entity.protocolNo,
      patientName: entity.patientName,
      rfidTag: entity.rfidTag,
      qrCodeCount: entity.qrCodeCount,
      missingQrCodeCount: entity.missingQrCodeCount,
      warning: entity.warning,

      // Alt DTO Dönüşümleri
      physicalService: const ServiceMapper().toDtoOrNull(entity.physicalService),
      inpatientService: const ServiceMapper().toDtoOrNull(entity.inpatientService),
      medicine: const MedicineMapper().toDtoOrNull(entity.medicine),
      prescription: const PrescriptionMapper().toDtoOrNull(entity.prescription),
    );
  }

  String? _parsePatientName(PrescriptionItemDto dto) {
    if (dto.patientName != null) return dto.patientName;
    final namePart = [dto.name, dto.surname].whereType<String>().join(' ').trim();
    return namePart.isEmpty ? null : namePart;
  }

  List<PrescriptionItem> toEntityList(List<PrescriptionItemDto> dtos) => dtos.map(toEntity).toList();
  List<PrescriptionItemDto> toDtoList(List<PrescriptionItem> entities) => entities.map(toDto).toList();
  PrescriptionItem? toEntityOrNull(PrescriptionItemDto? dto) => dto == null ? null : toEntity(dto);
  PrescriptionItemDto? toDtoOrNull(PrescriptionItem? entity) => entity == null ? null : toDto(entity);
}
