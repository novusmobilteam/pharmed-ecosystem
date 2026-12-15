part of 'station_transaction_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final StationTransactionReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportView<StationTransaction>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (item) => item.id ?? identityHashCode(item),
      filters: [
        MedToolbarMultiSelect<Station>(
          title: l10n.report_stationLabel,
          options: notifier.stations,
          idOf: (s) => s.id ?? -1,
          labelOf: (s) => s.name ?? '-',
          selectedIds: notifier.selectedStationIds,
          onChanged: (ids) => notifier.onCategorySelectionChanged(ids.map((id) => '$id').toSet()),
        ),
        MedDateRangeField(value: notifier.dateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      onSearch: notifier.search,
      // İşlem türü sütun başındaki huniden (sunucu filtresi).
      serverFilters: notifier.serverFilters,
      onServerFiltersChanged: notifier.onServerFiltersChanged,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.isFailed(InfiniteScrollMixin.firstPageOp),
      onRetry: notifier.reload,
      // İşlemin adımları: göz ikonu, çift tık ya da Enter.
      onOpenDetail: (item) => StationTransactionDetailDialog.show(context, transaction: item),
      menuBuilder: (item) => [
        MedGridMenuItem(
          label: l10n.report_stationTransaction_detailTooltip,
          icon: MedGridIcons.detail,
          shortcutLabel: 'Enter',
          onSelected: () => StationTransactionDetailDialog.show(context, transaction: item),
        ),
        // operationId yoksa (backend değişikliği öncesi kayıtlar) izlenecek kayıt yok.
        if (item.operationId != null)
          MedGridMenuItem(
            label: l10n.inconsistency_watchRecordingTooltip,
            icon: PhosphorIcons.videoCamera(),
            onSelected: () => showOperationRecordingDialog(context, operationId: item.operationId!),
          ),
      ],
    );
  }
}

/// İşlem türü rozet tonu (client Stok Hareket ile aynı gruplar).
MedTone _typeTone(StationTransactionType? type) => switch (type) {
  StationTransactionType.refill => MedTone.info,
  StationTransactionType.materialPurchasing => MedTone.success,
  StationTransactionType.refund || StationTransactionType.refundInward => MedTone.warning,
  StationTransactionType.wastage || StationTransactionType.destruction => MedTone.error,
  _ => MedTone.neutral,
};

String? _typeLabel(BuildContext context, StationTransaction item) =>
    StationTransactionType.fromValue(item.transactionType?.value)?.label(context) ?? item.transaction;

String _qty(StationTransaction item, double? value) =>
    item.medicine?.backendQuantityLabel(value) ?? value.formatFractional;

/// Sıra tasarımdaki gibi: tarih · tür · kabin · ilaç · miktar · hasta · kullanıcı;
/// eski raporda olan ek alanlar (önceki miktar, barkod, RFID) sonda.
List<TableColumnDef<StationTransaction>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionDateColumn,
    flex: 1.2,
    displayValue: (item) => item.transactionDate == null
        ? null
        : '${item.transactionDate!.formattedDate} ${item.transactionDate!.formattedTime}',
    sortValue: (item) => item.transactionDate,
    cellBuilder: (item) => item.transactionDate == null
        ? null
        : MedTableCell.mono('${item.transactionDate!.formattedDate} ${item.transactionDate!.formattedTime}'),
  ),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionTypeColumn,
    displayValue: (item) => _typeLabel(context, item),
    cellBuilder: (item) {
      final label = _typeLabel(context, item);
      return label == null ? null : MedTableCell.badge(label, tone: _typeTone(item.transactionType));
    },
    // Sütun başındaki huni → sunucu filtresi.
    serverFilter: TableServerFilter(
      field: 'transactionId',
      options: [
        for (final type in StationTransactionType.values)
          TableFilterOption(value: type.value, label: type.label(context)),
      ],
    ),
  ),
  TableColumnDef(title: context.l10n.tableCore_stationTransactionCabinColumn, displayValue: (item) => item.cabinName),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionMaterialColumn,
    flex: 2,
    displayValue: (item) => item.material,
    // İlaç adı + altında kod.
    cellBuilder: (item) => item.material == null ? null : MedTableCell.twoLine(item.material!, item.code),
  ),
  TableColumnDef(title: context.l10n.tableCore_stationTransactionCodeColumn, displayValue: (item) => item.code),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionQuantityColumn,
    numeric: true,
    displayValue: (item) => _qty(item, item.quantity),
    sortValue: (item) => item.quantity,
  ),
  TableColumnDef(title: context.l10n.tableCore_stationTransactionPatientColumn, displayValue: (item) => item.patient),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionPerformedByColumn,
    displayValue: (item) => item.performedBy,
  ),
  TableColumnDef(title: context.l10n.tableCore_stationTransactionWitnessColumn, displayValue: (item) => item.witness),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionBeforeQuantityColumn,
    numeric: true,
    displayValue: (item) => item.beforeQuantity == null ? '-' : _qty(item, item.beforeQuantity),
    sortValue: (item) => item.beforeQuantity,
  ),
  TableColumnDef(title: context.l10n.tableCore_stationTransactionBarcodeColumn, displayValue: (item) => item.barcode),
  TableColumnDef(
    title: context.l10n.tableCore_stationTransactionRfidTagColumn,
    displayValue: (item) => item.rfidTagNo ?? '-',
  ),
];
