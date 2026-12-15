part of 'inconsistency_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final InconsistencyNotifier notifier;

  void _detail(BuildContext context, Inconsistency item) =>
      showDialog(context: context, builder: (context) => InconsistencyDetailDialog(inconsistency: item));

  @override
  Widget build(BuildContext context) {
    // Not: notifier.showSolved == true iken liste ÇÖZÜLMEYENLERİ gösterir
    // (isSolved = !showSolved) — eski düğmenin "sonraki görünüm" anlamından kalma ad.
    final showingUnsolved = notifier.showSolved;
    return ManagerTableView<Inconsistency>(
      columnDefs: _buildColumnDefs(context, notifier),
      rows: notifier.items,
      rowKey: (item) => item.id ?? identityHashCode(item),
      filters: [
        MedSegmentedButton(
          labels: [context.l10n.inconsistency_tabUnsolved, context.l10n.inconsistency_tabSolved],
          selectedIndex: showingUnsolved ? 0 : 1,
          onChanged: (i) {
            if ((i == 0) != showingUnsolved) notifier.toggleSolved();
          },
        ),
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(value: notifier.dateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      onSearch: notifier.search,
      isLoading: notifier.isFetching,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      // Çift tık: çözülmeyende çözüm formu, çözülende detay.
      onOpenDetail: (item) => showingUnsolved ? showSolveInconsistencyView(context, item) : _detail(context, item),
      rowActions: [
        if (showingUnsolved)
          TableActionItem(
            icon: PhosphorIcons.checkCircle(),
            tooltip: context.l10n.enumCore_warningSubjectInconsistencyResolution,
            onPressed: (item) => showSolveInconsistencyView(context, item),
          )
        else
          TableActionItem(
            icon: PhosphorIcons.note(),
            tooltip: context.l10n.unappliedPrescription_viewDetailsTooltip,
            onPressed: (item) => _detail(context, item),
          ),
        TableActionItem(
          icon: PhosphorIcons.videoCamera(),
          tooltip: context.l10n.inconsistency_watchRecordingTooltip,
          // operationId yoksa (backend değişikliği öncesi kayıtlar) izlenecek kayıt yok.
          isVisible: (item) => item.operationId != null,
          onPressed: (item) => showOperationRecordingDialog(context, operationId: item.operationId!),
        ),
      ],
    );
  }
}

List<TableColumnDef<Inconsistency>> _buildColumnDefs(BuildContext context, InconsistencyNotifier notifier) {
  // Backend ham miktarı — ölçü birimli ilaçta ml (#301).
  String dose(Medicine? medicine, num? quantity) => medicine?.backendQuantityLabel(quantity) ?? quantity.formatFractional;
  return [
    TableColumnDef(title: context.l10n.drugActivity_column_material, displayValue: (item) => item.medicine?.name),
    TableColumnDef(
      title: context.l10n.table_inconsistency_currentColumn,
      displayValue: (item) => dose(item.medicine, item.quantity),
    ),
    TableColumnDef(
      title: context.l10n.table_inconsistency_expectedColumn,
      displayValue: (item) => dose(item.medicine, item.requiredQuantity),
    ),
    TableColumnDef(
      title: context.l10n.table_inconsistency_handledByColumn,
      displayValue: (item) => item.user?.fullName ?? '-',
    ),
    TableColumnDef(
      title: context.l10n.drugActivity_column_date,
      displayValue: (item) => item.createdDate.formattedDateTime,
    ),
    if (!notifier.showSolved)
      TableColumnDef(
        title: context.l10n.inconsistency_resolvedByUserLabel,
        displayValue: (item) => item.solvedUser?.fullName,
      ),
    TableColumnDef(
      title: context.l10n.common_statusLabel,
      displayValue: (item) => item.isSolved ? context.l10n.fault_cellValueSolved : context.l10n.fault_cellValueUnsolved,
    ),
  ];
}
