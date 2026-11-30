part of 'refund_report_screen.dart';

class _TableView extends StatelessWidget {
  const _TableView({required this.notifier});

  final RefundReportNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return MedTable<RefundReport>(
      data: notifier.items,
      isLoading: notifier.isFetching,
      enableExcel: true,
      enableSearch: true,
      enablePDF: true,
      enableDateFilter: true,

      // Pagination
      enablePagination: true,
      pageSize: notifier.pageSize,
      currentPage: notifier.currentPage,
      serverTotalCount: notifier.totalCount,
      onPageChanged: notifier.setPage,

      // Tarih & Search
      initialDateRange: notifier.dateRange,
      onDateRangeChanged: notifier.setDateRange,
      onSearchChanged: notifier.search,

      // İstasyon (tekli seçim)
      categories: notifier.tableCategories,
      selectedCategoryId: notifier.selectedCategoryId,
      onCategoryChanged: (id) => notifier.selectStation(notifier.stations.firstWhere((s) => s.id.toString() == id)),
      categoryTitle: context.l10n.report_stationsCategoryTitle,

      // Rapor türü — her tür için bir ikon buton, aktif olan vurgulu.
      toolbarActions: [
        for (final type in RefundReportType.values)
          MedRectangleIconButton(
            tooltip: _typeTooltip(context, type),
            iconData: _typeIcon(type),
            iconColor: type == notifier.type ? MedColors.blue : MedColors.text3,
            borderColor: type == notifier.type ? MedColors.blue : null,
            onPressed: () => notifier.selectType(type),
          ),
      ],

      columnDefs: _buildColumnDefs(context),
    );
  }
}

String _typeTooltip(BuildContext context, RefundReportType type) => switch (type) {
  RefundReportType.patient => context.l10n.report_refund_patientTypeTooltip,
  RefundReportType.refund => context.l10n.report_refund_refundTypeTooltip,
  RefundReportType.missing => context.l10n.report_refund_missingTypeTooltip,
  RefundReportType.pharmacy => context.l10n.report_refund_pharmacyTypeTooltip,
};

IconData _typeIcon(RefundReportType type) => switch (type) {
  RefundReportType.patient => PhosphorIcons.user(),
  RefundReportType.refund => PhosphorIcons.arrowUUpLeft(),
  RefundReportType.missing => PhosphorIcons.warningCircle(),
  RefundReportType.pharmacy => PhosphorIcons.firstAidKit(),
};

List<TableColumnDef<RefundReport>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  return [
    TableColumnDef(title: l10n.report_refund_cabinColumn, displayValue: (item) => item.cabin),
    TableColumnDef(title: l10n.report_refund_returnFormColumn, displayValue: (item) => item.returnForm),
    TableColumnDef(title: l10n.report_refund_materialCodeColumn, displayValue: (item) => item.materialCode),
    TableColumnDef(title: l10n.report_refund_barcodeColumn, displayValue: (item) => item.barcode ?? item.medicine?.barcode),
    TableColumnDef(
      title: l10n.report_refund_materialNameColumn,
      flex: 2,
      displayValue: (item) => item.materialName ?? item.medicine?.name,
    ),
    TableColumnDef(
      title: l10n.report_refund_quantityColumn,
      numeric: true,
      // Backend ham miktarı — ölçü birimli ilaçta ml (#301).
      displayValue: (item) =>
          item.medicine?.dispensedQuantityLabel(item.returnQuantity) ?? item.returnQuantity.formatFractional,
      sortValue: (item) => item.returnQuantity,
    ),
    TableColumnDef(title: l10n.report_refund_descriptionColumn, displayValue: (item) => item.description),
    TableColumnDef(title: l10n.report_refund_patientCodeColumn, displayValue: (item) => item.patientCode?.toString()),
    TableColumnDef(title: l10n.report_refund_patientTcNoColumn, displayValue: (item) => item.patientTcNo),
    TableColumnDef(title: l10n.report_refund_patientNameColumn, displayValue: (item) => item.patientFullName),
    TableColumnDef(
      title: l10n.report_refund_operationDateColumn,
      displayValue: (item) => item.operationDate?.formattedDateTime,
      sortValue: (item) => item.operationDate,
    ),
    TableColumnDef(
      title: l10n.report_refund_refundDateColumn,
      displayValue: (item) => item.refundDate?.formattedDateTime,
      sortValue: (item) => item.refundDate,
    ),
    TableColumnDef(
      title: l10n.report_refund_refundReceiveDateColumn,
      displayValue: (item) => item.refundReceiveDate?.formattedDateTime,
      sortValue: (item) => item.refundReceiveDate,
    ),
    TableColumnDef(title: l10n.report_refund_collectUserColumn, displayValue: (item) => item.cabinCollectUserFullName),
    TableColumnDef(
      title: l10n.report_refund_pharmacyReceiveUserColumn,
      displayValue: (item) => item.pharmacyReceiveUserFullName,
    ),
    TableColumnDef(title: l10n.report_refund_refundUserColumn, displayValue: (item) => item.refundUserFullName),
  ];
}
