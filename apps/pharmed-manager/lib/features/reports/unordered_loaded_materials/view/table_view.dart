part of 'unordered_loaded_materials_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final UnorderedLoadedMaterialsReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<UnorderedLoadedMaterial>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: identityHashCode,
      filters: [
        MedToolbarMultiSelect<Station>(
          title: context.l10n.report_stationLabel,
          options: notifier.stations,
          idOf: (s) => s.id ?? -1,
          labelOf: (s) => s.name ?? '-',
          selectedIds: notifier.selectedStationIds,
          onChanged: (ids) => notifier.onCategorySelectionChanged(ids.map((id) => '$id').toSet()),
        ),
      ],
      onSearch: notifier.search,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
    );
  }
}


List<TableColumnDef<UnorderedLoadedMaterial>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.tableCore_unorderedLoadedMaterialStationColumn,
    displayValue: (item) => item.stationName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_unorderedLoadedMaterialMedicineCodeColumn,
    displayValue: (item) => switch (item.medicine) {
      Drug d => d.code,
      _ => null,
    },
  ),
  TableColumnDef(
    title: context.l10n.tableCore_unorderedLoadedMaterialBarcodeColumn,
    displayValue: (item) => item.barcode,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_unorderedLoadedMaterialMaterialColumn,
    flex: 2,
    displayValue: (item) => item.medicine?.name ?? item.materialName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_unorderedLoadedMaterialQuantityColumn,
    numeric: true,
    displayValue: (item) => item.medicine?.backendQuantityLabel(item.quantity) ?? item.quantity.formatFractional,
    sortValue: (item) => item.quantity,
  ),
];
