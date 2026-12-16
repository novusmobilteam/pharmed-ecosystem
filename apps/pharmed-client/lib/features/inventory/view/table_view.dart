part of 'inventory_screen.dart';

String _location(MedicineAssignment a) {
  final address = a.drawerUnit?.drawerSlot?.address;
  final order = a.drawerUnit?.orderNo;
  return [address, order].whereType<Object>().map((e) => '$e').where((s) => s.isNotEmpty).join(' / ');
}

class _InventoryTable extends StatelessWidget {
  const _InventoryTable({required this.rows, required this.isLoading, required this.sort, required this.onSortChanged});

  final List<MedicineAssignment> rows;
  final bool isLoading;
  final MedSort sort;
  final ValueChanged<MedSort> onSortChanged;

  List<MedicineAssignment> _sorted() {
    final list = [...rows];
    int cmp(MedicineAssignment a, MedicineAssignment b) => switch (sort.columnId) {
      'cabin' => (a.cabin?.name ?? '').compareTo(b.cabin?.name ?? ''),
      'location' => _location(a).compareTo(_location(b)),
      'quantity' => a.totalQuantity.compareTo(b.totalQuantity),
      _ => (a.medicine?.name ?? '').compareTo(b.medicine?.name ?? ''),
    };
    list.sort((a, b) => sort.descending ? cmp(b, a) : cmp(a, b));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MedTouchTable<MedicineAssignment>(
      columns: [
        MedColumn(
          id: 'medicine',
          title: l10n.stationInventory_header_medicine,
          flex: 3,
          sortable: true,
          cellBuilder: (_, a) => MedTableCell.twoLine(a.medicine?.name ?? '—', a.medicine?.barcode),
        ),
        MedColumn(
          id: 'cabin',
          title: l10n.stationInventory_header_cabin,
          flex: 1.5,
          sortable: true,
          cellBuilder: (_, a) => MedTableCell.text(a.cabin?.name, emphasized: false),
        ),
        MedColumn(
          id: 'location',
          title: l10n.stationInventory_header_location,
          width: 200,
          sortable: true,
          cellBuilder: (_, a) => MedTableCell.mono(_location(a)),
        ),
        MedColumn(
          id: 'quantity',
          title: l10n.stationInventory_header_quantity,
          width: 200,
          align: MedColumnAlign.end,
          sortable: true,
          defaultDescending: true,
          cellBuilder: (_, a) => MedTableCell.text(a.totalQuantityLabel, emphasized: false),
        ),
      ],
      rows: _sorted(),
      rowKey: (a) => a.id ?? identityHashCode(a),
      sort: sort,
      onSortChanged: onSortChanged,
      isLoading: isLoading && rows.isEmpty,
      emptyTitle: l10n.stationInventory_emptyTitle,
    );
  }
}
