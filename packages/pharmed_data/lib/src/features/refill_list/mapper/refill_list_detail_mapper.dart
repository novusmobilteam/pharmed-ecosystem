import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// [SWREQ-CORE-MED-UNIT-001] Ölçü birimli ilaçta backend planlanan/doldurulan
/// miktarı ve stokları ml tutar; entity ADET taşır (#301).
class RefillListDetailMapper {
  const RefillListDetailMapper();

  RefillListDetail toEntity(RefillListDetailDto dto) {
    final medicine = dto.medicine != null ? MedicineMapper().toEntity(dto.medicine!) : null;
    final assignment = dto.cabinAssignment != null ? MedicineAssignmentMapper().toEntity(dto.cabinAssignment!) : null;
    final unitMedicine = medicine ?? assignment?.medicine;
    num? pieces(num? v) => v == null ? null : (unitMedicine?.fromBackendQuantity(v) ?? v);
    return RefillListDetail(
      id: dto.id,
      fillingListId: dto.fillingListId,
      medicineId: dto.medicineId,
      medicine: medicine,
      cabinDrawer: dto.cabinDrawer != null ? DrawerUnitMapper().toEntity(dto.cabinDrawer!) : null,
      cabinAssignment: assignment,
      quantity: pieces(dto.quantity),
      fillingQuantity: pieces(dto.fillingQuantity),
      fillingDate: dto.fillingDate,
      fillingUserId: dto.fillingUserId,
      fillingUser: dto.fillingUser != null ? UserMapper().toEntity(dto.fillingUser!) : null,
      isEdit: dto.isEdit,
      cabinDrawerDetail: dto.cabinDrawerDetail?.map(DrawerCellMapper().toEntity).toList(),
      stocks: dto.stocks?.map((s) => const CabinStockMapper().toEntity(s, fallbackMedicine: unitMedicine)).toList(),
    );
  }

  RefillListDetailDto toDto(RefillListDetail entity) {
    final unitMedicine = entity.medicine ?? entity.cabinAssignment?.medicine;
    num? backend(num? v) => v == null ? null : (unitMedicine?.toBackendQuantity(v) ?? v);
    return RefillListDetailDto(
      id: entity.id,
      fillingListId: entity.fillingListId,
      medicineId: entity.medicineId,
      medicine: entity.medicine != null ? MedicineMapper().toDto(entity.medicine!) : null,
      cabinDrawer: entity.cabinDrawer != null ? DrawerUnitMapper().toDto(entity.cabinDrawer!) : null,
      cabinAssignment: entity.cabinAssignment != null
          ? MedicineAssignmentMapper().toDto(entity.cabinAssignment!)
          : null,
      quantity: backend(entity.quantity),
      fillingQuantity: backend(entity.fillingQuantity),
      fillingDate: entity.fillingDate,
      fillingUserId: entity.fillingUserId,
      fillingUser: entity.fillingUser != null ? UserMapper().toDto(entity.fillingUser!) : null,
      isEdit: entity.isEdit,
      cabinDrawerDetail: entity.cabinDrawerDetail?.map(DrawerCellMapper().toDto).toList(),
      stocks: entity.stocks?.map((s) => const CabinStockMapper().toDto(s, fallbackMedicine: unitMedicine)).toList(),
    );
  }

  List<RefillListDetail> toEntityList(List<RefillListDetailDto> dtos) => dtos.map(toEntity).toList();
}
