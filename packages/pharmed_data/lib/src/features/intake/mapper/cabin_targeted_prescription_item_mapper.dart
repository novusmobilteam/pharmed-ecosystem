import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// CabinTargetedPrescriptionItem ↔ CabinTargetedPrescriptionItemDto dönüşümleri.
class CabinTargetedRxItemMapper {
  const CabinTargetedRxItemMapper();

  /// Ölçü birimli ilaçta backend dozu ml tutar; entity ölçü birimi adedi
  /// taşır. Stok kaydında ilaç yoksa kalemin ilacıyla adete çevrilir (#301).
  CabinTargetedPrescriptionItem toEntity(CabinTargetedPrescriptionItemDto dto) {
    final medicine = const MedicineMapper().toEntityOrNull(dto.medicine);
    final assignment = dto.cabinAssignment != null ? const MedicineAssignmentMapper().toEntity(dto.cabinAssignment!) : null;
    final dose = dto.dosePiece ?? 0;
    return CabinTargetedPrescriptionItem(
      id: dto.id ?? 0,
      prescriptionId: dto.prescriptionId ?? 0,
      dosePiece: medicine?.prescriptionUnitsOf(dose) ?? dose,
      firstDoseEmergency: dto.firstDoseEmergency ?? false,
      askDoctor: dto.askDoctor ?? false,
      inCaseOfNecessity: dto.inCaseOfNecessity ?? false,
      time: _parseTime(dto.time),
      lastMovement: const PrescriptionItemMovementMapper().toEntityOrNull(dto.lastMovement),
      hospitalization: const HospitalizationMapper().toEntityOrNull(dto.hospitalization),
      medicine: medicine,
      cabinAssignment: assignment ?? MedicineAssignment.empty(cabinDrawerId: 0),
      stock: dto.cabinDrawerStock != null
          ? const CabinStockMapper().toEntity(dto.cabinDrawerStock!, fallbackMedicine: assignment?.medicine ?? medicine)
          : null,
      collectStationId: dto.collectStationId,
      collectStationName: dto.collectStationName,
      isCollectedAtCurrentStation: dto.isCollectedAtCurrentStation,
      intakeQrCodes: RefundQrCodeMatcher.parseList(dto.qrCode),
    );
  }

  CabinTargetedPrescriptionItemDto toDto(CabinTargetedPrescriptionItem entity) {
    return CabinTargetedPrescriptionItemDto(
      id: entity.id,
      prescriptionId: entity.prescriptionId,
      dosePiece: entity.medicine?.prescriptionAmountOf(entity.dosePiece) ?? entity.dosePiece,
      firstDoseEmergency: entity.firstDoseEmergency,
      askDoctor: entity.askDoctor,
      inCaseOfNecessity: entity.inCaseOfNecessity,
      time: entity.time?.toIso8601String(),
      hospitalization: const HospitalizationMapper().toDtoOrNull(entity.hospitalization),
      medicine: const MedicineMapper().toDtoOrNull(entity.medicine),
      cabinAssignment: const MedicineAssignmentMapper().toDtoOrNull(entity.cabinAssignment),
      cabinDrawerStock: const CabinStockMapper().toDtoOrNull(entity.stock),
    );
  }

  List<CabinTargetedPrescriptionItem> toEntityList(List<CabinTargetedPrescriptionItemDto> dtos) =>
      dtos.map(toEntity).toList();

  List<CabinTargetedPrescriptionItemDto> toDtoList(List<CabinTargetedPrescriptionItem> entities) =>
      entities.map(toDto).toList();

  CabinTargetedPrescriptionItem? toEntityOrNull(CabinTargetedPrescriptionItemDto? dto) =>
      dto == null ? null : toEntity(dto);

  CabinTargetedPrescriptionItemDto? toDtoOrNull(CabinTargetedPrescriptionItem? entity) =>
      entity == null ? null : toDto(entity);

  DateTime? _parseTime(String? raw) => raw == null ? null : DateTime.tryParse(raw);
}
