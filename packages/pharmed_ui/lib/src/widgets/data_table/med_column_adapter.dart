import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// TableColumnDef → MedColumn köprüsü
// [SWREQ-UI-TABLE-004]
//
// Eski MedTable sütun tanımlarını (TableColumnDef) yeni tablolara taşımak
// için. Ekranların sütun listeleri değişmeden MedDataGrid'e geçer:
//   - başlık, esnek genişlik, sayısal sütunda sağa yaslama
//   - hücre: cellBuilder varsa o, yoksa displayValue metni
//   - dışa aktarma: displayValue
//   - sıralama: sortValue, yoksa displayValue (istemcide, yüklenmiş satırlar)
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

/// [index] sütun kimliği için kullanılır ("c0", "c1"...).
MedColumn<T> medColumnFromDef<T>(TableColumnDef<T> def, int index) {
  final sortable = def.sortValue != null || def.displayValue != null;
  return MedColumn<T>(
    id: 'c$index',
    title: def.title,
    flex: def.flex,
    minWidth: def.numeric ? 80 : 110,
    align: def.numeric ? MedColumnAlign.end : MedColumnAlign.start,
    sortable: sortable,
    exportValue: def.displayValue == null ? null : (row) => def.displayValue!(row) ?? '',
    // Sunucu tarafı değer filtresi (huni). Seçim alan adına çevrilerek bildirilir.
    filter: def.serverFilter == null
        ? null
        : MedColumnFilter(
            options: [
              for (final o in def.serverFilter!.options) MedColumnFilterOption(value: o.value, label: o.label),
            ],
          ),
    cellBuilder: (context, row) {
      final custom = def.cellBuilder?.call(row);
      if (custom != null) return custom;
      final text = def.displayValue?.call(row);
      return def.numeric ? MedTableCell.number(text ?? '—') : MedTableCell.text(text, emphasized: index == 0);
    },
  );
}

List<MedColumn<T>> medColumnsFromDefs<T>(List<TableColumnDef<T>> defs) => [
  for (var i = 0; i < defs.length; i++) medColumnFromDef(defs[i], i),
];

/// Yüklenmiş satırları [sorts] sırasıyla sıralar (ilk sıralama öncelikli).
/// Boş değerler her yönde sonda kalır.
List<T> medSortRowsByDefs<T>(List<T> rows, List<MedSort> sorts, List<TableColumnDef<T>> defs) {
  if (sorts.isEmpty) return rows;
  Comparable? keyOf(TableColumnDef<T> def, T row) {
    // sortValue tanımlıysa yalnızca o kullanılır (null → boş); karışık tipler karşılaştırılmaz.
    final Comparable? v = def.sortValue != null ? def.sortValue!(row) : def.displayValue?.call(row);
    return v is String ? v.toLowerCase() : v;
  }

  final resolved = [
    for (final s in sorts)
      if (int.tryParse(s.columnId.substring(1)) case final i? when i >= 0 && i < defs.length) (defs[i], s.descending),
  ];
  final out = [...rows];
  out.sort((a, b) {
    for (final (def, desc) in resolved) {
      final ka = keyOf(def, a);
      final kb = keyOf(def, b);
      if (ka == null && kb == null) continue;
      if (ka == null) return 1;
      if (kb == null) return -1;
      final c = ka.compareTo(kb);
      if (c != 0) return desc ? -c : c;
    }
    return 0;
  });
  return out;
}

/// Sütun kimliği ("c3") ↔ sunucu alanı ("transactionId") eşlemesi:
/// MedDataGrid filtreleri sütun kimliğiyle, notifier'lar alan adıyla çalışır.
Map<String, Set<Object>> medGridFiltersFromServer<T>(List<TableColumnDef<T>> defs, Map<String, Set<Object>> byField) => {
  for (var i = 0; i < defs.length; i++)
    if (defs[i].serverFilter case final f? when (byField[f.field] ?? const {}).isNotEmpty) 'c$i': byField[f.field]!,
};

Map<String, Set<Object>> medServerFiltersFromGrid<T>(List<TableColumnDef<T>> defs, Map<String, Set<Object>> byColumn) => {
  for (final e in byColumn.entries)
    if (int.tryParse(e.key.substring(1)) case final i? when i >= 0 && i < defs.length && defs[i].serverFilter != null)
      defs[i].serverFilter!.field: e.value,
};
