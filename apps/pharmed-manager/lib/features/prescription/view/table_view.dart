part of 'prescription_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final PrescriptionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<Hospitalization>(
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (h) => h.id ?? identityHashCode(h),
      filters: [
        // Aktif / taburcu — eski araç çubuğu ikon düğmesinin yerine.
        MedSegmentedButton(
          labels: [context.l10n.hospitalization_tabActive, context.l10n.hospitalization_tabDischarged],
          selectedIndex: notifier.showDischarged ? 1 : 0,
          onChanged: (i) {
            if ((i == 1) != notifier.showDischarged) notifier.toggleDischarged();
          },
        ),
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
      enablePdf: true,
      // Satıra tıklamak reçete detay panelini açar; açık olan satır vurgulu.
      activeRowKey: notifier.isPanelOpen ? notifier.selectedHospitalization?.id : null,
      onRowTap: notifier.openPanel,
      onOpenDetail: notifier.openPanel,
      rowActions: [
        TableActionItem<Hospitalization>(
          icon: PhosphorIcons.receipt(),
          tooltip: context.l10n.prescription_contentTooltip,
          onPressed: notifier.openPanel,
        ),
        TableActionItem<Hospitalization>(
          icon: PhosphorIcons.plus(),
          tooltip: context.l10n.prescription_newTitle,
          onPressed: (hosp) => showPrescriptionFormDialog(context, hospitalization: hosp),
        ),
      ],
    );
  }
}

List<TableColumnDef<Hospitalization>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.tableCore_serviceColumn, displayValue: (item) => item.physicalService?.name),
  TableColumnDef(
    title: context.l10n.tableCore_hospitalizationProtocolNoColumn,
    displayValue: (item) => item.patient?.protocolNo,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_hospitalizationNationalIdColumn,
    displayValue: (item) => item.patient?.tcNo,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_hospitalizationPatientColumn,
    displayValue: (item) => item.patient?.fullName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_admissionDateColumn,
    displayValue: (item) => item.admissionDate?.formattedDate,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_dischargeDateColumn,
    displayValue: (item) => item.exitDate?.formattedDate,
  ),
];
