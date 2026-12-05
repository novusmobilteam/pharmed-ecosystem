// pharmed_core/src/features/cabin/domain/usecase/update_mobile_cabin_layout_usecase.dart
//
// [SWREQ-CABIN-UC-008] [IEC 62304 §5.5]
// Kayıtlı bir mobil kabinin çekmece düzenini günceller — çekmece sayısı
// (1–5) ve her çekmecenin satır/göz sayıları (Kabin Dizayn ekranı, #408, #410).
//
// Sözleşme: PUT /CabinDesign/mobileBulk, body oluşturmadaki gibi
// [MobileDrawerRequestDTO] listesi — kabinin hedef düzenindeki TÜM çekmeceler
// (id yok; çekmece orderNumber/address, satır orderNumber/columnsCount).
// Kaldırılan çekmeceler listede yer almaz.
//
// Çekmeceler yalnızca sondan eklenir/kaldırılır: fiziksel çekmece → kart
// portu eşlemesi sıraya bağlıdır (bkz. MobileSlotVisual.portForDrawer).
//
// Body'de id olmadığı için gözlerin kimliği korunmayabilir: düzeni değişen ya
// da kaldırılan çekmecede yatak ataması varsa kayıt engellenir
// ([blockedSlots], çağıran tarafta).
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
  static const int minDrawers = 1;
  static const int maxDrawers = MobileSlotVisual.totalDrawers;
  static const int maxRows = 8;
  static const int maxColumns = 8;

  /// [layout] kabinin hedef düzeni: i. eleman i. çekmecenin satırları (her
  /// eleman o satırın göz sayısı). [slots] kayıtlı çekmeceler.
  Future<Result<void>> call({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required List<List<int>> layout,
  }) async {
    if (!isValidCabinLayout(layout)) {
      // Notifier yalnız geçerli düzeni kabul ettiği için normalde ulaşılmaz;
      // kullanıcı mesajı çağıran tarafta ruleCode'a göre verilir.
      return const Result.error(
        BusinessRuleException(message: 'Invalid mobile cabin layout', ruleCode: invalidLayoutRuleCode),
      );
    }
    return _cabinRepository.updateMobileDrawerSlots(buildRequest(cabinId: cabinId, slots: slots, layout: layout));
  }

  static bool isValidDrawerLayout(List<int> rows) =>
      rows.isNotEmpty && rows.length <= maxRows && rows.every((c) => c >= 1 && c <= maxColumns);

  static bool isValidCabinLayout(List<List<int>> layout) =>
      layout.length >= minDrawers && layout.length <= maxDrawers && layout.every(isValidDrawerLayout);

  static List<MobileDrawerSlot> sortedSlots(List<MobileDrawerSlot> slots) =>
      [...slots]..sort((a, b) => a.orderNumber.compareTo(b.orderNumber));

  /// Kayıtlı düzen, [layout] ile aynı biçimde.
  static List<List<int>> baselineOf(List<MobileDrawerSlot> slots) => [
    for (final s in sortedSlots(slots))
      [for (final u in [...s.units]..sort((a, b) => a.orderNo.compareTo(b.orderNo))) u.columnCount],
  ];

  /// PUT body'si. Mevcut çekmeceler orderNumber/address'lerini korur; yeni
  /// çekmeceler son sıranın arkasına eklenir (address = orderNumber, sihirbaz gibi).
  static List<MobileDrawerRequestDTO> buildRequest({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required List<List<int>> layout,
  }) {
    final existing = sortedSlots(slots);
    var nextOrder = existing.isEmpty ? 0 : existing.last.orderNumber;
    final result = <MobileDrawerRequestDTO>[];
    for (final (i, rows) in layout.indexed) {
      final slot = i < existing.length ? existing[i] : null;
      final orderNumber = slot?.orderNumber ?? ++nextOrder;
      result.add(
        MobileDrawerRequestDTO(
          cabinId: cabinId,
          orderNumber: orderNumber,
          address: slot?.address ?? '$orderNumber',
          details: [
            for (final (r, columns) in rows.indexed) MobileDrawerRowDTO(orderNumber: r + 1, columnsCount: columns),
          ],
        ),
      );
    }
    return result;
  }

  /// Düzeni değişen ya da kaldırılan kayıtlı çekmeceler.
  static Set<int> affectedSlotIds(List<MobileDrawerSlot> slots, List<List<int>> layout) {
    final existing = sortedSlots(slots);
    final baseline = baselineOf(slots);
    return {
      for (var i = 0; i < existing.length; i++)
        if (i >= layout.length || !sameRows(layout[i], baseline[i])) existing[i].id,
    };
  }

  /// Düzeni değişen ya da kaldırılan çekmecelerden gözlerinde yatak ataması
  /// olanlar (slotId → atanmış yatak adları). Boşsa kayıt yapılabilir.
  static Map<int, List<String>> blockedSlots({
    required int cabinId,
    required List<MobileDrawerSlot> slots,
    required List<List<int>> layout,
    required List<BedAssignment> assignments,
  }) {
    final affected = affectedSlotIds(slots, layout);
    final slotIdByCellId = {
      for (final s in slots)
        if (affected.contains(s.id))
          for (final u in s.units)
            for (final c in u.cells) c.id: s.id,
    };
    final result = <int, List<String>>{};
    for (final a in assignments) {
      if (a.cabinId != null && a.cabinId != cabinId) continue;
      final cellId = a.cellId ?? a.cell?.id;
      final slotId = cellId == null ? null : slotIdByCellId[cellId];
      if (slotId == null) continue;
      (result[slotId] ??= []).add(a.bed?.name ?? '—');
    }
    return result;
  }

  static bool sameRows(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  static bool sameLayout(List<List<int>> a, List<List<int>> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!sameRows(a[i], b[i])) return false;
    }
    return true;
  }
}
