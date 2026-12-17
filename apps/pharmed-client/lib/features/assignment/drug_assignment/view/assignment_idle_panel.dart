part of 'drug_assignment_view.dart';

class _AssignmentIdlePanel extends StatelessWidget {
  const _AssignmentIdlePanel({
    required this.assignments,
    required this.groups,
    required this.onEdit,
    required this.onAssignmentSearchChanged,
    this.cabins = const [],
    this.cabinFilter,
    this.onCabinFilterChanged,
    this.cabinLabelOf,
    this.totalCount,
    this.countByCabin,
  });

  /// Kabin filtresi sayaçları.
  final int? totalCount;
  final Map<int, int>? countByCabin;
  final List<MedicineAssignment> assignments;
  final List<DrawerGroup> groups;
  final ValueChanged<MedicineAssignment> onEdit;
  final Function(String? query) onAssignmentSearchChanged;

  /// İstasyon geneli: kabin filtresi ve "Kabin" sütunu.
  final List<Cabin> cabins;
  final int? cabinFilter;
  final ValueChanged<int?>? onCabinFilterChanged;
  final String? Function(MedicineAssignment assignment)? cabinLabelOf;

  @override
  Widget build(BuildContext context) {
    return CabinSelectionContentShell(
      extra: onCabinFilterChanged == null || cabins.length < 2
          ? null
          : Row(
              children: [
                StationCabinFilterBar(
                  cabins: cabins,
                  selectedCabinId: cabinFilter,
                  onChanged: onCabinFilterChanged!,
                  totalCount: totalCount,
                  countByCabin: countByCabin,
                ),
              ],
            ),
      searchQuery: '',
      showSearch: true,
      onSearchQueryChanged: (value) => onAssignmentSearchChanged(value),
      // M01 ile aynı dokunmatik tablo; satıra dokununca atama düzenlenir.
      isEmpty: assignments.where((a) => a.medicine != null).isEmpty,
      content: CabinAssignmentListView(
        items: assignments.where((a) => a.medicine != null).toList(),
        selectedItemIds: const {},
        cabinLabelOf: cabinLabelOf,
        groups: groups,
        onRowTap: onEdit,
        // Atama servisi stok döndürmüyor — stok/seviye gösterilmez.
        showStock: false,
      ),
    );
  }
}
