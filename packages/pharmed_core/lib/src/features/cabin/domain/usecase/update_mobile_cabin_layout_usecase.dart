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
// Katman kuralı: core yalnız utils'e bağlıdır — loglama ve kullanıcı mesajı
// çağıran tarafta (CabinDesignNotifier), mobil cache temizliği repository'de.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

class UpdateMobileCabinLayoutUseCase {
  const UpdateMobileCabinLayoutUseCase(this._cabinRepository);

  final ICabinRepository _cabinRepository;

  static const String invalidLayoutRuleCode = 'MOBILE_LAYOUT_INVALID';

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
      // Notifier yalnız geçerli düzeni kabul ettiği için normalde ulaşılmaz;
      // kullanıcı mesajı çağıran tarafta ruleCode'a göre verilir.
      return const Result.error(
        BusinessRuleException(message: 'Invalid mobile drawer layout', ruleCode: invalidLayoutRuleCode),
      );
    }

    final dtos = buildRequest(cabinId: cabinId, slots: slots, rowColumnsBySlotId: rowColumnsBySlotId);
    return _cabinRepository.updateMobileDrawerSlots(dtos);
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
