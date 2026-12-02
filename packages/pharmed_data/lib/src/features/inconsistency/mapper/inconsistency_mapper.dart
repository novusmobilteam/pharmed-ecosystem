import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class InconsistencyMapper {
  final _medicineMapper = MedicineMapper();
  final _drawerCellMapper = DrawerCellMapper();

  Inconsistency toEntity(InconsistencyDTO dto) {
    return Inconsistency(
      id: dto.id,
      operationId: dto.operationId,
      cabinDrawerDetail: dto.drawerCell != null ? _drawerCellMapper.toEntity(dto.drawerCell!) : null,
      medicine: dto.medicine != null ? _medicineMapper.toEntity(dto.medicine!) : null,
      quantity: dto.quantity,
      requiredQuantity: dto.requiredQuantity,
      miadDate: dto.miadDate,
      shelfNo: dto.shelfNo,
      corpartmentNo: dto.corpartmentNo,
      activeIngredients: dto.activeIngredients,
      user: UserMapper().toEntityOrNull(dto.user),
      createdDate: dto.createdDate,
      isSolved: dto.isSolved,
      solvedUser: UserMapper().toEntityOrNull(dto.solvedUser),
      solvedDate: dto.solvedDate,
      description: dto.description,
    );
  }

  List<Inconsistency> toEntityList(List<InconsistencyDTO> dtos) => dtos.map(toEntity).toList();
}
