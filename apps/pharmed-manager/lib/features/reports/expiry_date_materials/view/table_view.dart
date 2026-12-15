part of 'expiry_date_materials_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final ExpiryDateMaterialsReportNotifier notifier;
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
      onRetry: notifier.fetch,
    );
  }
}


/// Kolonlar SKT'si Geçmiş Malzemeler raporuyla aynı (aynı CabinStock modeli,
/// aynı başlık anahtarları).
List<TableColumnDef<CabinStock>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  String qty(CabinStock item, num? value) => '${value.formatFractional} ${item.medicine?.pieceUnitLabel ?? ''}';

  return [
    TableColumnDef(title: l10n.expiredItems_table_barcodeColumn, displayValue: (item) => item.medicine?.barcode),
    TableColumnDef(title: l10n.expiredItems_table_medicineColumn, flex: 2, displayValue: (item) => item.medicine?.name),
    TableColumnDef(
      title: l10n.expiredItems_table_cabinColumn,
      // cabinDrawrQuantity'de kabin boş gelebiliyor; göz → çekmece → kabin yolundan da okunur.
      displayValue: (item) =>
          item.assignment?.cabin?.name ?? item.cabinDrawerDetail?.drawerUnit?.drawerSlot?.cabin?.name,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_locationColumn,
      displayValue: (item) => '${item.shelfNo ?? '-'}/${item.corpartmentNo ?? '-'}',
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_minQuantityColumn,
      numeric: true,
      displayValue: (item) => qty(item, item.assignment?.minQuantity),
      sortValue: (item) => item.assignment?.minQuantity,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_maxQuantityColumn,
      numeric: true,
      displayValue: (item) => qty(item, item.assignment?.maxQuantity),
      sortValue: (item) => item.assignment?.maxQuantity,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_criticalQuantityColumn,
      numeric: true,
      displayValue: (item) => qty(item, item.assignment?.criticalQuantity),
      sortValue: (item) => item.assignment?.criticalQuantity,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_quantityColumn,
      numeric: true,
      displayValue: (item) => item.medicine?.stockLabel(item.quantity) ?? item.quantity.formatFractional,
      sortValue: (item) => item.quantity,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_expiryDateColumn,
      displayValue: (item) => item.miadDate?.formattedDate,
      sortValue: (item) => item.miadDate,
    ),
    TableColumnDef(
      title: l10n.expiredItems_table_remainingDaysColumn,
      displayValue: (item) => item.remainingDayText,
      sortValue: (item) => item.remainingDay,
      cellBuilder: (item) => Align(alignment: Alignment.centerLeft, child: MedRemainingDayChip(days: item.remainingDay ?? 0)),
    ),
  ];
}
