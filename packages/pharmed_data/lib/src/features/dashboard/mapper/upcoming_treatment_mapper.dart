import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class UpcomingTreatmentMapper {
  const UpcomingTreatmentMapper();

  UpcomingTreatment toEntity(UpcomingTreatmentDto dto) {
    return UpcomingTreatment(
      patientHospitalizationId: dto.patientHospitalizationId,
      patientId: dto.patientId,
      patientFullName: dto.patientFullName,
      patientName: dto.patientName,
      patientSurname: dto.patientSurname,
      patientCode: dto.patientCode,
      hospitalizationCode: dto.hospitalizationCode,
      serviceId: dto.serviceId,
      serviceName: dto.serviceName,
      roomName: dto.roomName,
      bedName: dto.bedName,
      treatmentCount: dto.treatmentCount,
      prescriptionCount: dto.prescriptionCount,
      firstTreatmentTime: dto.firstTreatmentTime,
      lastTreatmentTime: dto.lastTreatmentTime,
      details: TreatmentDetailMapper().toEntityList(dto.details ?? []),
    );
  }

  List<UpcomingTreatment> toEntityList(List<UpcomingTreatmentDto> dtos) => dtos.map(toEntity).toList();
}

class TreatmentDetailMapper {
  const TreatmentDetailMapper();

  TreatmentDetail toEntity(TreatmentDetailDto dto) {
    final medicine = MedicineMapper().toEntityOrNull(dto.medicine);
    final dose = dto.dosePiece;
    return TreatmentDetail(
      prescriptionDetailId: dto.prescriptionDetailId,
      prescriptionId: dto.prescriptionId,
      materialId: dto.materialId,
      materialName: dto.materialName,
      // Ölçü birimli ilaçta backend ml → ölçü birimi adedi (#301).
      dosePiece: dose == null ? null : (medicine?.prescriptionUnitsOf(dose) ?? dose.toDouble()),
      time: dto.time,
      medicine: medicine,
    );
  }

  List<TreatmentDetail> toEntityList(List<TreatmentDetailDto> dtos) => dtos.map(toEntity).toList();
}
