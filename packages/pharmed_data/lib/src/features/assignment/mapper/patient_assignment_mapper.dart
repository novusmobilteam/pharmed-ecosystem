// pharmed_data/src/assignment/mapper/patient_assignment_mapper.dart
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class PatientAssignmentMapper {
  const PatientAssignmentMapper({
    this.bedMapper = const BedMapper(),
    this.hospitalizationMapper = const HospitalizationMapper(),
    this.slotMapper = const MobileDrawerSlotMapper(),
    this.medicineMapper = const MedicineMapper(),
  });

  final BedMapper bedMapper;
  final HospitalizationMapper hospitalizationMapper;
  final MobileDrawerSlotMapper slotMapper;
  final MedicineMapper medicineMapper;

  BedAssignment toEntity(BedAssignmentDto dto) {
    return BedAssignment(
      id: dto.id,
      cabinId: dto.cabinId,
      cellId: dto.cabinDrawrDetailId,
      cell: dto.cabinDrawrDetail != null ? _cellToEntity(dto.cabinDrawrDetail!) : null,
      bedId: dto.bedId,
      bed: bedMapper.toEntityOrNull(dto.bed),
      hospitalization: hospitalizationMapper.toEntityOrNull(dto.hospitalization),
      filledMedicines: medicineMapper.toEntityList(dto.filledMaterials),
    );
  }

  BedAssignmentDto toDto(BedAssignment entity) {
    return BedAssignmentDto(
      id: entity.id,
      cabinId: entity.cabinId,
      cabinDrawrDetailId: entity.cellId,
      cabinDrawrDetail: slotMapper.toDto(entity.cell),
      bedId: entity.bedId,
      bed: bedMapper.toDtoOrNull(entity.bed),
      hospitalization: hospitalizationMapper.toDtoOrNull(entity.hospitalization),
    );
  }

  BedAssignment? toEntityOrNull(BedAssignmentDto? dto) => dto == null ? null : toEntity(dto);

  List<BedAssignment> toEntityList(List<BedAssignmentDto> dtos) => dtos.map(toEntity).toList();

  MobileDrawerCell _cellToEntity(MobileDrawerCellDto dto) {
    return MobileDrawerCell(id: dto.id, unitId: dto.cabinDrawrId, stepNo: dto.stepNo);
  }
}
