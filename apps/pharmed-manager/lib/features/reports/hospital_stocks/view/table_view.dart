part of 'hospital_stocks_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final HospitalStocksReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<HospitalStock>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (item) => identityHashCode(item),
      filters: [
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
      ],
      onSearch: notifier.search,
      needsSelection: notifier.selectedStation == null,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      errorMessage: notifier.statusMessage,
      onRetry: notifier.fetch,
    );
  }
}


List<TableColumnDef<HospitalStock>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.hospitalStock_table_serviceColumn, displayValue: (item) => item.serviceName),
  TableColumnDef(title: context.l10n.hospitalStock_table_codeColumn, displayValue: (item) => item.code),
  TableColumnDef(title: context.l10n.hospitalStock_table_barcodeColumn, displayValue: (item) => item.medicine?.barcode),
  TableColumnDef(
    title: context.l10n.hospitalStock_table_medicineColumn,
    displayValue: (item) => item.medicine?.name ?? item.materialName,
  ),
  TableColumnDef(
    title: context.l10n.hospitalStock_table_quantityColumn,
    displayValue: (item) => '${item.quantity.formatFractional} ${item.medicine?.pieceUnitLabel ?? ''}',
    sortValue: (item) => item.quantity,
  ),
];
