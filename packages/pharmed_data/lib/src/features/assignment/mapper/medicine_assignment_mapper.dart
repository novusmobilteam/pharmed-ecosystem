import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// CabinAssignment ↔ CabinAssignmentDTO dönüşümleri.
///
/// [SWREQ-CORE-MED-UNIT-001] Ölçü birimli ilaçta backend min/max/kritik ve
/// stok miktarlarını ml tutar; entity ADET taşır (#301). Çevrim burada,
/// ilacın `dose` değeriyle yapılır — ölçü birimsiz ilaçta / sarfta değerler
/// aynen geçer.
class MedicineAssignmentMapper {
  const MedicineAssignmentMapper();

  MedicineAssignment toEntity(MedicineAssignmentDto dto) {
    final medicine = dto.medicine != null ? const MedicineMapper().toEntity(dto.medicine!) : null;
    double pieces(num? v) => medicine?.fromBackendQuantity(v) ?? (v ?? 0).toDouble();
    return MedicineAssignment(
      id: dto.id,
      // Serum avadanlığı ataması cabinDrawrId'siz gelir — rafı (cabinDrawr) taşır.
      cabinDrawerId: dto.cabinDrawerId ?? dto.cabinDrawer?.id,
      cabinDrawerDetailId: dto.cabinDrawerDetailId,
      minQuantity: pieces(dto.minQuantity),
      criticalQuantity: pieces(dto.criticalQuantity),
      maxQuantity: pieces(dto.maxQuantity),
      // Cabin, Medicine ve DrawerUnit için ilgili mapper'ları kullanıyoruz
      // Serum avadanlık atamaları iç içe `cabin` olmadan, yalnız `cabinId` ile
      // gelir. Kabin kimliği kaybolursa donanım komutu yanlış kabinin yönetim
      // kartına gider (#168) — en azından id taşınır, adres sonra çözülür.
      cabin: const CabinMapper().toEntityOrNull(dto.cabin) ?? (dto.cabinId != null ? Cabin(id: dto.cabinId) : null),
      medicine: medicine,
      drawerUnit: const DrawerUnitMapper().toEntityOrNull(dto.cabinDrawer),
      // Listelerin dönüşümü
      cabinDrawerDetail: dto.cabinDrawerDetail != null
          ? const DrawerCellMapper().toEntityList(dto.cabinDrawerDetail!)
          : null,
      stocks: dto.stocks?.map((s) => const CabinStockMapper().toEntity(s, fallbackMedicine: medicine)).toList(),
    );
  }

  MedicineAssignmentDto toDto(MedicineAssignment entity) {
    final medicine = entity.medicine;
    // Atama servisi min/max/kritik için tam sayı bekler (500.0 değil 500).
    int backend(num v) => (medicine?.toBackendQuantity(v) ?? v).round();
    return MedicineAssignmentDto(
      id: entity.id,
      cabinDrawerId: entity.cabinDrawerId,
      cabinDrawerDetailId: entity.cabinDrawerDetailId,
      minQuantity: backend(entity.minQuantity),
      criticalQuantity: backend(entity.criticalQuantity),
      maxQuantity: backend(entity.maxQuantity),
      cabin: const CabinMapper().toDtoOrNull(entity.cabin),
      medicine: const MedicineMapper().toDtoOrNull(entity.medicine),
      cabinDrawer: const DrawerUnitMapper().toDtoOrNull(entity.drawerUnit),
      // Entity içindeki listeleri DTO listesine çeviriyoruz
      cabinDrawerDetail: entity.cabinDrawerDetail != null
          ? const DrawerCellMapper().toDtoList(entity.cabinDrawerDetail!)
          : null,
      stocks: entity.stocks?.map((s) => const CabinStockMapper().toDto(s, fallbackMedicine: medicine)).toList(),
    );
  }

  List<MedicineAssignment> toEntityList(List<MedicineAssignmentDto> dtos) => dtos.map(toEntity).toList();

  List<MedicineAssignmentDto> toDtoList(List<MedicineAssignment> entities) => entities.map(toDto).toList();

  MedicineAssignment? toEntityOrNull(MedicineAssignmentDto? dto) => dto == null ? null : toEntity(dto);

  MedicineAssignmentDto? toDtoOrNull(MedicineAssignment? entity) => entity == null ? null : toDto(entity);
}
