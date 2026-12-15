part of 'station_empty_compartments_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final StationEmptyCompartmentsReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<StationEmptyCompartment>(
      menu: menu,
      columnDefs: _buildColumnDefs(context, notifier),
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
      // Boş göz detayı: göz ikonu, çift tık ya da Enter.
      onOpenDetail: (item) => StationEmptyCompartmentDetailDialog.show(context, item: item),
    );
  }
}

List<TableColumnDef<StationEmptyCompartment>> _buildColumnDefs(
  BuildContext context,
  StationEmptyCompartmentsReportNotifier notifier,
) => [
  TableColumnDef(
    title: context.l10n.tableCore_stationEmptyCompartmentStationColumn,
    displayValue: (item) => item.stationName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_stationEmptyCompartmentCabinColumn,
    flex: 1.5,
    displayValue: (item) => item.cabinName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_stationEmptyCompartmentDrawerColumn,
    displayValue: notifier.drawerLabel,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_stationEmptyCompartmentEmptyColumn,
    numeric: true,
    displayValue: (item) => item.emptyCount?.toString(),
    sortValue: (item) => item.emptyCount,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_stationEmptyCompartmentOccupiedColumn,
    numeric: true,
    displayValue: (item) => item.occupiedCount?.toString(),
    sortValue: (item) => item.occupiedCount,
  ),
];
