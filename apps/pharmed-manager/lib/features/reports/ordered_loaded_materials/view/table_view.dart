part of 'ordered_loaded_materials_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final OrderedLoadedMaterialsReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<OrderedLoadedMaterial>(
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
        MedDateRangeField(value: notifier.activeDateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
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


List<TableColumnDef<OrderedLoadedMaterial>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.tableCore_orderedLoadedMaterialStationColumn,
    displayValue: (item) => item.stationName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedLoadedMaterialCabinColumn,
    displayValue: (item) => item.cabinName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedLoadedMaterialServiceColumn,
    displayValue: (item) => item.serviceName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedLoadedMaterialBarcodeColumn,
    displayValue: (item) => item.barcode,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedLoadedMaterialMaterialColumn,
    flex: 2,
    displayValue: (item) => item.medicine?.name ?? item.materialName,
  ),
];
