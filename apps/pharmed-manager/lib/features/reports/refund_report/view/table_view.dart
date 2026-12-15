part of 'refund_report_screen.dart';

class _TableView extends StatelessWidget {
  const _TableView({required this.notifier, required this.menu});

  final RefundReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    const types = RefundReportType.values;
    return ReportView<RefundReport>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (item) => identityHashCode(item),
      filters: [
        // Rapor türü — sayılı sekmeler; istasyon ve tarih aralığı korunur.
        MedSegmentedButton(
          labels: [for (final t in types) _typeLabel(context, t)],
          counts: [for (final t in types) notifier.countOf(t)],
          selectedIndex: types.indexOf(notifier.type),
          onChanged: (i) => notifier.selectType(types[i]),
        ),
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(
          value: notifier.activeDateRange ?? notifier.dateRange,
          onChanged: notifier.setDateRange,
          now: ServerClock.now,
        ),
      ],
      onSearch: notifier.search,
      needsSelection: notifier.selectedStation == null,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.reloadFromStart,
      exportFileName: _typeTooltip(context, notifier.type),
      pdfTitle: _typeTooltip(context, notifier.type),
    );
  }
}

String _typeLabel(BuildContext context, RefundReportType type) => switch (type) {
  RefundReportType.patient => context.l10n.report_refund_tabPatient,
  RefundReportType.refund => context.l10n.report_refund_tabRefund,
  RefundReportType.missing => context.l10n.report_refund_tabMissing,
  RefundReportType.pharmacy => context.l10n.report_refund_tabPharmacy,
};

/// Dışa aktarılan dosyanın / PDF'in başlığı.
String _typeTooltip(BuildContext context, RefundReportType type) => switch (type) {
  RefundReportType.patient => context.l10n.report_refund_patientTypeTooltip,
  RefundReportType.refund => context.l10n.report_refund_refundTypeTooltip,
  RefundReportType.missing => context.l10n.report_refund_missingTypeTooltip,
  RefundReportType.pharmacy => context.l10n.report_refund_pharmacyTypeTooltip,
};

List<TableColumnDef<RefundReport>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  String? name(RefundReport i) => i.materialName ?? i.medicine?.name;
  String? barcode(RefundReport i) => i.barcode ?? i.medicine?.barcode;
  // Sıra tasarımdaki gibi: tarih · hasta · protokol · ilaç · miktar · kabin ·
  // iade eden; diğer alanlar (tarihler, onaylayanlar, açıklama) sonda.
  return [
    TableColumnDef(
      title: l10n.report_refund_operationDateColumn,
      flex: 1.2,
      displayValue: (item) => item.operationDate?.formattedDateTime,
      sortValue: (item) => item.operationDate,
      cellBuilder: (item) => MedTableCell.mono(item.operationDate?.formattedDateTime),
    ),
    TableColumnDef(title: l10n.report_refund_patientNameColumn, displayValue: (item) => item.patientFullName),
    TableColumnDef(title: l10n.report_refund_patientCodeColumn, displayValue: (item) => item.patientCode?.toString()),
    TableColumnDef(
      title: l10n.report_refund_materialNameColumn,
      flex: 2,
      displayValue: name,
      // İlaç adı + altında barkod.
      cellBuilder: (item) => name(item) == null ? null : MedTableCell.twoLine(name(item)!, barcode(item)),
    ),
    TableColumnDef(title: l10n.report_refund_barcodeColumn, displayValue: barcode),
    TableColumnDef(
      title: l10n.report_refund_quantityColumn,
      numeric: true,
      // Backend ham miktarı — ölçü birimli ilaçta ml (#301).
      displayValue: (item) =>
          item.medicine?.dispensedQuantityLabel(item.returnQuantity) ?? item.returnQuantity.formatFractional,
      sortValue: (item) => item.returnQuantity,
    ),
    TableColumnDef(title: l10n.report_refund_cabinColumn, displayValue: (item) => item.cabin),
    TableColumnDef(title: l10n.report_refund_refundUserColumn, displayValue: (item) => item.refundUserFullName),
    TableColumnDef(title: l10n.report_refund_collectUserColumn, displayValue: (item) => item.cabinCollectUserFullName),
    TableColumnDef(
      title: l10n.report_refund_pharmacyReceiveUserColumn,
      displayValue: (item) => item.pharmacyReceiveUserFullName,
    ),
    TableColumnDef(title: l10n.report_refund_returnFormColumn, displayValue: (item) => item.returnForm),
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
    TableColumnDef(title: l10n.report_refund_descriptionColumn, displayValue: (item) => item.description),
    TableColumnDef(title: l10n.report_refund_patientTcNoColumn, displayValue: (item) => item.patientTcNo),
    TableColumnDef(title: l10n.report_refund_materialCodeColumn, displayValue: (item) => item.materialCode),
  ];
}
