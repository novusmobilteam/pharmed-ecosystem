part of 'drawer_refund_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final DrawerRefundNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<Refund>(
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (refund) => refund.id ?? identityHashCode(refund),
      onSearch: notifier.search,
      isLoading: notifier.isFetching,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      enablePdf: true,
      filters: [
        MedSegmentedButton(
          labels: [context.l10n.refund_tabDrawer, context.l10n.refund_tabReturnBox],
          selectedIndex: notifier.showReturnBox ? 1 : 0,
          onChanged: (i) {
            if ((i == 1) != notifier.showReturnBox) notifier.toggleView();
          },
        ),
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(value: notifier.dateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      pdfTitle: context.l10n.refund_pdf_title,
      exportFileName: context.l10n.refund_pdf_title,
      pdfHeaderBuilder: PdfReportHeader.build(
        title: context.l10n.refund_pdf_title,
        infoLines: [
          if (notifier.selectedStation != null) context.l10n.refund_pdf_station(notifier.selectedStation!.name ?? ''),
          if (notifier.dateRange != null)
            context.l10n.refund_pdf_dateRange(
              notifier.dateRange!.start.formattedDate,
              notifier.dateRange!.end.formattedDate,
            ),
        ],
      ),
    );
  }
}

/// G27 çekmece iadesi — eczane iadesiyle aynı sıra: Tarih · İlaç · Miktar · Hasta · Hasta kodu · İade eden · Açıklama.
List<TableColumnDef<Refund>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_dateColumn,
    flex: 0.9,
    displayValue: (r) => r.createdDate?.formattedDateTime ?? '-',
    sortValue: (r) => r.createdDate,
    cellBuilder: (r) => MedTableCell.mono(r.createdDate?.formattedDateTime),
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_medicineColumn, flex: 1.8, displayValue: (r) => r.medicine?.name),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_quantityColumn,
    displayValue: (r) => '${r.quantity?.formatFractional ?? '-'} ${r.medicine?.operationUnitLocalized(context) ?? ''}',
    sortValue: (r) => r.quantity,
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_patientColumn, displayValue: (r) => r.patient?.fullName),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_patientCodeColumn,
    flex: 0.7,
    displayValue: (r) => r.patient?.id?.toCustomString(),
    cellBuilder: (r) => MedTableCell.mono(r.patient?.id?.toString()),
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_userColumn, displayValue: (r) => r.createdUser?.fullName),
  TableColumnDef<Refund>(title: context.l10n.refund_table_descriptionColumn, flex: 1.4, displayValue: (r) => r.description),
];
