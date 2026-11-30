import 'package:pharmed_core/pharmed_core.dart';

/// PrescriptionTemplateItem ↔ PrescriptionTemplateItemDTO dönüşümleri.
class PrescriptionTemplateItemMapper {
  const PrescriptionTemplateItemMapper();

  /// Ölçü birimli ilaçta backend dozu ml tutar; entity ölçü birimi adedi
  /// taşır — reçete kalemiyle aynı kural (#301).
  PrescriptionTemplateItem toEntity(PrescriptionTemplateItemDto dto) {
    final medicine = dto.medicine?.toEntity();
    final dose = dto.dosePiece;
    return PrescriptionTemplateItem(
      id: dto.id,
      templateId: dto.templateId,
      medicineId: dto.medicineId,
      medicine: medicine,
      dosePiece: dose == null ? null : (medicine?.prescriptionUnitsOf(dose) ?? dose),
      times: dto.times,
      requestType: RequestType.fromId(dto.requestTypeId),
      firstDoseEmergency: dto.firstDoseEmergency,
      askDoctor: dto.askDoctor,
      inCaseOfNecessity: dto.inCaseOfNecessity,
      description: dto.description,
    );
  }

  PrescriptionTemplateItemDto toDto(PrescriptionTemplateItem entity) {
    final dose = entity.dosePiece;
    return PrescriptionTemplateItemDto(
      id: entity.id,
      templateId: entity.templateId,
      medicineId: entity.medicineId,
      dosePiece: dose == null ? null : (entity.medicine?.prescriptionAmountOf(dose) ?? dose),
      times: entity.times,
      requestTypeId: entity.requestType?.id,
      firstDoseEmergency: entity.firstDoseEmergency,
      askDoctor: entity.askDoctor,
      inCaseOfNecessity: entity.inCaseOfNecessity,
      description: entity.description,
    );
  }

  List<PrescriptionTemplateItem> toEntityList(List<PrescriptionTemplateItemDto> dtos) => dtos.map(toEntity).toList();

  List<PrescriptionTemplateItemDto> toDtoList(List<PrescriptionTemplateItem> entities) => entities.map(toDto).toList();

  PrescriptionTemplateItem? toEntityOrNull(PrescriptionTemplateItemDto? dto) => dto == null ? null : toEntity(dto);

  PrescriptionTemplateItemDto? toDtoOrNull(PrescriptionTemplateItem? entity) => entity == null ? null : toDto(entity);
}
