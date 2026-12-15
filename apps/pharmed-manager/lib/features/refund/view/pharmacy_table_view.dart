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
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_patientCodeColumn,
    displayValue: (r) => r.patient?.id?.toString() ?? '-',
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_patientColumn,
    displayValue: (r) => r.patient?.fullName ?? '-',
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_userColumn,
    displayValue: (r) => r.createdUser?.fullName ?? '-',
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_medicineColumn, displayValue: (r) => r.medicine?.name ?? '-'),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_quantityColumn,
    numeric: true,
    displayValue: (r) => r.quantity?.formatFractional ?? '-',
    sortValue: (r) => r.quantity,
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_dateColumn,
    displayValue: (r) => r.createdDate?.formattedDate ?? '-',
    sortValue: (r) => r.createdDate,
  ),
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
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_patientCodeColumn,
    displayValue: (r) => r.patient?.id?.toCustomString(),
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_patientColumn, displayValue: (r) => r.patient?.fullName),
  TableColumnDef<Refund>(title: context.l10n.refund_table_userColumn, displayValue: (r) => r.createdUser?.fullName),
  TableColumnDef<Refund>(title: context.l10n.refund_table_medicineColumn, displayValue: (r) => r.medicine?.name),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_quantityColumn,
    displayValue: (r) => r.quantity?.formatFractional,
  ),
  TableColumnDef<Refund>(
    title: context.l10n.refund_table_dateColumn,
    displayValue: (r) => r.createdDate?.formattedDate,
  ),
  TableColumnDef<Refund>(title: context.l10n.refund_table_descriptionColumn, displayValue: (r) => r.description),
];
