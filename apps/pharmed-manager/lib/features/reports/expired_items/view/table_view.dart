part of 'expired_items_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final ExpiredItemsReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<CabinStock>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (item) => item.id ?? identityHashCode(item),
      filters: [
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(value: notifier.activeDateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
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


List<TableColumnDef<CabinStock>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.expiredItems_table_barcodeColumn, displayValue: (item) => item.medicine?.barcode),
  TableColumnDef(title: context.l10n.expiredItems_table_medicineColumn, displayValue: (item) => item.medicine?.name),
  TableColumnDef(
    title: context.l10n.expiredItems_table_cabinColumn,
    displayValue: (item) => item.assignment?.cabin?.name,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_locationColumn,
    displayValue: (item) => '${item.shelfNo}/${item.corpartmentNo}',
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_minQuantityColumn,
    displayValue: (item) => '${(item.assignment?.minQuantity).formatFractional} ${item.medicine?.pieceUnitLabel ?? ''}',
    sortValue: (item) => item.assignment?.minQuantity,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_maxQuantityColumn,
    displayValue: (item) => '${(item.assignment?.maxQuantity).formatFractional} ${item.medicine?.pieceUnitLabel ?? ''}',
    sortValue: (item) => item.assignment?.maxQuantity,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_criticalQuantityColumn,
    displayValue: (item) => '${(item.assignment?.criticalQuantity).formatFractional} ${item.medicine?.pieceUnitLabel ?? ''}',
    sortValue: (item) => item.assignment?.criticalQuantity,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_quantityColumn,
    displayValue: (item) => item.medicine?.stockLabel(item.quantity) ?? item.quantity.formatFractional,
    sortValue: (item) => item.quantity,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_expiryDateColumn,
    displayValue: (item) => item.miadDate?.formattedDate,
  ),
  TableColumnDef(
    title: context.l10n.expiredItems_table_remainingDaysColumn,
    displayValue: (item) => item.remainingDayText,
    sortValue: (item) => item.remainingDay,
    cellBuilder: (item) => RemainingDayChip(days: item.remainingDay ?? 0),
  ),
];
