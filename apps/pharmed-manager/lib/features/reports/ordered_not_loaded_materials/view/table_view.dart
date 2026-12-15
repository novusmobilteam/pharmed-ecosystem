part of 'ordered_not_loaded_materials_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final OrderedNotLoadedMaterialsReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<OrderedNotLoadedMaterial>(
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


List<TableColumnDef<OrderedNotLoadedMaterial>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialStationColumn,
    displayValue: (item) => item.stationName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialServiceColumn,
    displayValue: (item) => item.serviceName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialBarcodeColumn,
    displayValue: (item) => item.barcode,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialMaterialColumn,
    flex: 2,
    displayValue: (item) => item.medicine?.name ?? item.materialName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialDateColumn,
    displayValue: (item) => item.orderDate?.formattedDateTime,
    sortValue: (item) => item.orderDate,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialProtocolColumn,
    displayValue: (item) => item.protocolNo,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialQuantityColumn,
    numeric: true,
    displayValue: (item) => item.medicine?.backendQuantityLabel(item.quantity) ?? item.quantity.formatFractional,
    sortValue: (item) => item.quantity,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_orderedNotLoadedMaterialPatientColumn,
    flex: 1.5,
    displayValue: (item) => item.patientFullName,
  ),
];
