// pharmed_core/src/features/cabin/domain/usecase/update_mobile_cabin_layout_usecase.dart
//
// [SWREQ-CABIN-UC-008] [IEC 62304 §5.5]
// Kayıtlı bir mobil kabinin çekmece satır/sütun düzenini günceller
// (Kabin Dizayn ekranı, #408).
//
// Sözleşme (master'daki PUT /CabinDesign/bulk ile aynı mantık):
//   - Kabinin TÜM çekmeceleri, GET drawCabinMobile cevabıyla aynı yapıda
//     (çekmece → cabinDrawrs satırlar → details gözler) id'leriyle gönderilir.
//   - Mevcut satır/gözler id'lerini korur → atamaları korunur.
//   - Yeni eklenen satır/gözlerin id'si 0'dır.
//   - Kaldırılan satır/gözler body'de yer almaz.
// Satır sırası korunur: i. satır kayıtlı i. satırdır; bir satırda ilk N göz
// (stepNo sırasıyla) kalır, fazlası eklenir/kaldırılır.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class UpdateMobileCabinLayoutUseCase {
  const UpdateMobileCabinLayoutUseCase({
    required ICabinRepository cabinRepository,
    required ICabinLocalDataSource localDataSource,
  }) : _cabinRepository = cabinRepository,
       _localDataSource = localDataSource;

  final ICabinRepository _cabinRepository;
  final ICabinLocalDataSource _localDataSource;

  static const _swreq = 'SWREQ-CABIN-UC-008';

  /// Mobil sihirbazla aynı sınırlar.
  static const int maxRows = 8;
  static const int maxColumns = 8;

  /// Yeni satır/göz kayıtlarının id'si.
  static const int newRecordId = 0;

  /// [slots] kabinin kayıtlı çekmeceleri, [rowColumnsBySlotId] yalnızca düzeni
  /// değişen çekmecelerin yeni satır listesi (her eleman o satırın sütun sayısı).
  Future<Result<void>> call({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required Map<int, List<int>> rowColumnsBySlotId,
  }) async {
    if (rowColumnsBySlotId.isEmpty) return const Result.ok(null);

    final known = slots.map((s) => s.id).toSet();
    final invalid =
        rowColumnsBySlotId.keys.any((id) => !known.contains(id)) || !rowColumnsBySlotId.values.every(isValidLayout);
    if (invalid) {
      return Result.error(
        BusinessRuleException(
          message: contextlessL10n().cabinDesign_mobile_invalidLayoutError,
          ruleCode: 'MOBILE_LAYOUT_INVALID',
        ),
      );
    }

    final dtos = buildRequest(cabinId: cabinId, slots: slots, rowColumnsBySlotId: rowColumnsBySlotId);

    final result = await _cabinRepository.updateMobileDrawerSlots(dtos);
    return result.when(
      error: Result.error,
      ok: (_) async {
        await _localDataSource.clearMobileDrawers(cabinId);
        MedLogger.info(
          unit: LogUnit.data,
          swreq: _swreq,
          message: 'Mobil kabin düzeni güncellendi',
          context: {
            'cabinId': cabinId,
            'changed': [
              for (final s in slots)
                if (rowColumnsBySlotId.containsKey(s.id)) '${s.address}:${rowColumnsBySlotId[s.id]!.join('-')}',
            ],
          },
        );
        return const Result.ok(null);
      },
    );
  }

  static bool isValidLayout(List<int> rows) =>
      rows.isNotEmpty && rows.length <= maxRows && rows.every((c) => c >= 1 && c <= maxColumns);

  /// PUT body'si: tüm çekmeceler, değişenler yeni düzenle.
  static List<MobileDrawerSlotDTO> buildRequest({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required Map<int, List<int>> rowColumnsBySlotId,
  }) {
    final ordered = [...slots]..sort((a, b) => a.orderNumber.compareTo(b.orderNumber));
    return [
      for (final slot in ordered)
        MobileDrawerSlotDTO(
          id: slot.id,
          orderNumber: slot.orderNumber,
          address: slot.address,
          cabinId: cabinId,
          cabinDrawrs: _rows(slot, rowColumnsBySlotId[slot.id] ?? [for (final u in _sortedUnits(slot)) u.columnCount]),
        ),
    ];
  }

  static List<MobileDrawerUnitDTO> _rows(MobileDrawerSlot slot, List<int> rowColumns) {
    final units = _sortedUnits(slot);
    return [
      for (var r = 0; r < rowColumns.length; r++)
        _row(slot: slot, existing: r < units.length ? units[r] : null, orderNo: r + 1, columns: rowColumns[r]),
    ];
  }

  static MobileDrawerUnitDTO _row({
    required MobileDrawerSlot slot,
    required MobileDrawerUnit? existing,
    required int orderNo,
    required int columns,
  }) {
    final rowId = existing?.id ?? newRecordId;
    final cells = existing == null ? const <MobileDrawerCell>[] : _sortedCells(existing);
    return MobileDrawerUnitDTO(
      id: rowId,
      cabinDesignId: slot.id,
      orderNo: orderNo,
      compartmentNo: columns,
      isDeleted: false,
      details: [
        for (var c = 0; c < columns; c++)
          MobileDrawerCellDto(
            id: c < cells.length ? cells[c].id : newRecordId,
            cabinDrawrId: rowId,
            stepNo: c + 1,
            isDeleted: false,
          ),
      ],
    );
  }

  static List<MobileDrawerUnit> _sortedUnits(MobileDrawerSlot slot) =>
      [...slot.units]..sort((a, b) => a.orderNo.compareTo(b.orderNo));

  static List<MobileDrawerCell> _sortedCells(MobileDrawerUnit unit) =>
      [...unit.cells]..sort((a, b) => a.stepNo.compareTo(b.stepNo));

  /// Yeni düzende kaldırılacak gözlerin id'leri (silinen satırlar + satır
  /// sonundan eksilen gözler).
  static Set<int> removedCellIds(MobileDrawerSlot slot, List<int> rowColumns) {
    final units = _sortedUnits(slot);
    return {
      for (var r = 0; r < units.length; r++)
        for (final (i, cell) in _sortedCells(units[r]).indexed)
          if (r >= rowColumns.length || i >= rowColumns[r]) cell.id,
    };
  }

  /// Kaldırılacak gözlerinde yatak ataması olan çekmeceler (slotId → atanmış
  /// yatak adları). Kalan gözler id'lerini koruduğu için onların atamaları
  /// engel değildir. Boşsa kayıt yapılabilir.
  static Map<int, List<String>> blockedSlots({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required Map<int, List<int>> rowColumnsBySlotId,
    required List<BedAssignment> assignments,
  }) {
    final slotIdByRemovedCell = <int, int>{
      for (final s in slots)
        if (rowColumnsBySlotId.containsKey(s.id))
          for (final cellId in removedCellIds(s, rowColumnsBySlotId[s.id]!)) cellId: s.id,
    };
    final result = <int, List<String>>{};
    for (final a in assignments) {
      if (a.cabinId != null && a.cabinId != cabinId) continue;
      final cellId = a.cellId ?? a.cell?.id;
      final slotId = cellId == null ? null : slotIdByRemovedCell[cellId];
      if (slotId == null) continue;
      (result[slotId] ??= []).add(a.bed?.name ?? '—');
    }
    return result;
  }
}
