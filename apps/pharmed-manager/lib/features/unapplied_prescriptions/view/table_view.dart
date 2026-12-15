part of 'unapplied_prescriptions_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final UnappliedPrescriptionsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<UnappliedHospitalization>(
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (u) => u.id ?? u.hospitalizationId ?? identityHashCode(u),
      filters: [
        UnappliedViewSwitch(showOverdue: false, onChanged: (_) => notifier.toggleOverdue()),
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
      // Satır, bekleyen kalemleri gösteren detay panelini açar.
      activeRowKey: notifier.isPanelOpen ? notifier.selectedHospitalization?.id : null,
      onRowTap: notifier.openPanel,
      onOpenDetail: notifier.openPanel,
      rowActions: [
        TableActionItem<UnappliedHospitalization>(
          icon: PhosphorIcons.receipt(),
          tooltip: context.l10n.unappliedPrescription_viewDetailsTooltip,
          onPressed: notifier.openPanel,
        ),
      ],
    );
  }
}

/// Uygulanmayanlar / Geciken uygulamalar görünüm seçimi (iki tablo da kullanır).
class UnappliedViewSwitch extends StatelessWidget {
  const UnappliedViewSwitch({super.key, required this.showOverdue, required this.onChanged});

  final bool showOverdue;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MedSegmentedButton(
      labels: [context.l10n.unapplied_tabUnapplied, context.l10n.unapplied_tabOverdue],
      selectedIndex: showOverdue ? 1 : 0,
      onChanged: (i) {
        if ((i == 1) != showOverdue) onChanged(i == 1);
      },
    );
  }
}

List<TableColumnDef<UnappliedHospitalization>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_serviceColumn,
    displayValue: (item) => item.hospitalization?.physicalService?.name,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_roomColumn,
    displayValue: (item) => item.hospitalization?.bed?.room?.name ?? item.hospitalization?.room?.name,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_bedColumn,
    displayValue: (item) => item.hospitalization?.bed?.name,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_patientCodeColumn,
    displayValue: (item) => item.hospitalization?.patient?.protocolNo,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_patientColumn,
    displayValue: (item) => item.hospitalization?.patient?.fullName,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_hospitalizationCodeColumn,
    displayValue: (item) => (item.hospitalization?.code ?? item.hospitalizationId)?.toCustomString(),
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_admissionDateColumn,
    displayValue: (item) => item.hospitalizationDate?.formattedDate,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_prescriptionDateColumn,
    displayValue: (item) => item.lastPrescriptionDate?.formattedDate,
    sortValue: (item) => item.lastPrescriptionDate?.millisecondsSinceEpoch ?? 0,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_medicinesColumn,
    displayValue: (item) => item.materialNames,
  ),
  TableColumnDef(
    title: context.l10n.unappliedPrescription_table_pendingCountColumn,
    numeric: true,
    displayValue: (item) => item.remainingCount?.toCustomString(),
    sortValue: (item) => item.remainingCount ?? 0,
  ),
];
