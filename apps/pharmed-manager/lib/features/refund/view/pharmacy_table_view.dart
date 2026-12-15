part of 'pharmacy_refund_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final PharmacyRefundNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<Refund>(
      columnDefs: notifier.showCompleted ? _buildCompletedColumnDefs(context) : _buildColumnDefs(context),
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
          labels: [context.l10n.refund_tabPending, context.l10n.refund_tabCompleted],
          selectedIndex: notifier.showCompleted ? 1 : 0,
          onChanged: (i) {
            if ((i == 1) != notifier.showCompleted) notifier.toggleCompleted();
          },
        ),
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(value: notifier.dateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      // Onay bekleyenlerde: al (onayla) ve gerekçeli sil.
      rowActions: [
        if (!notifier.showCompleted) ...[
          TableActionItem(
            icon: PhosphorIcons.arrowFatDown(),
            tooltip: context.l10n.refund_takeTooltip,
            onPressed: (refund) => notifier.completeRefund(
              refund,
              onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
              onSuccess: (msg) => MessageUtils.showSuccessSnackbar(context, msg),
            ),
          ),
          TableActionItem.delete(context: context, onPressed: (refund) => showDeleteDescriptionView(context, refund)),
        ],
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

List<TableColumnDef<Refund>> _buildCompletedColumnDefs(BuildContext context) => [
  ..._commonColumns(context),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_approvedUserColumn,
    displayValue: (r) => r.approvedUser?.fullName ?? '-',
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_approvedDateColumn,
    displayValue: (r) => r.approvedDate?.formattedDate ?? '-',
    sortValue: (r) => r.approvedDate,
  ),
];

List<TableColumnDef<Refund>> _buildColumnDefs(BuildContext context) => [
  ..._commonColumns(context),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_descriptionColumn,
    flex: 1.4,
    displayValue: (r) => r.description,
  ),
];

/// G26 sütun sırası: Tarih · İlaç · Miktar · Hasta · Hasta kodu · İade eden.
List<TableColumnDef<Refund>> _commonColumns(BuildContext context) => [
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_dateColumn,
    flex: 0.9,
    displayValue: (r) => r.createdDate?.formattedDateTime ?? '-',
    sortValue: (r) => r.createdDate,
    cellBuilder: (r) => MedTableCell.mono(r.createdDate?.formattedDateTime),
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_medicineColumn,
    flex: 1.8,
    displayValue: (r) => r.medicine?.name ?? '-',
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_quantityColumn,
    numeric: true,
    flex: 0.6,
    displayValue: (r) => r.quantity?.formatFractional ?? '-',
    sortValue: (r) => r.quantity,
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_patientColumn, displayValue: (r) => r.patient?.fullName ?? '-'),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_patientCodeColumn,
    flex: 0.7,
    displayValue: (r) => r.patient?.id?.toString() ?? '-',
    cellBuilder: (r) => MedTableCell.mono(r.patient?.id?.toString()),
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_userColumn,
    displayValue: (r) => r.createdUser?.fullName ?? '-',
  ),
];
