part of 'hospitalization_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final HospitalizationNotifier notifier;

  void _open(Hospitalization h, HospitalizationPanelMode mode) {
    notifier.selectHospitalization(h);
    notifier.openPanel(mode);
  }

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
      activeRowKey: notifier.selectedHospitalization?.id,
      onOpenDetail: (h) => _open(h, HospitalizationPanelMode.editHospitalization),
      rowActions: [
        TableActionItem(
          icon: PhosphorIcons.pen(),
          tooltip: context.l10n.hospitalization_formTitleEdit,
          onPressed: (h) => _open(h, HospitalizationPanelMode.editHospitalization),
        ),
        TableActionItem(
          icon: PhosphorIcons.user(),
          tooltip: context.l10n.hospitalization_editPatientTooltip,
          onPressed: (h) => _open(h, HospitalizationPanelMode.editPatient),
        ),
        TableActionItem(
          icon: PhosphorIcons.plus(),
          tooltip: context.l10n.hospitalization_formTitleNew,
          onPressed: (h) => _open(h, HospitalizationPanelMode.newHospitalizationWithPatient),
        ),
        // Taburcu yalnız aktif yatışta; onaylı (G17 "Taburcu et…").
        if (!notifier.showDischarged)
          TableActionItem(
            icon: PhosphorIcons.signOut(),
            tooltip: context.l10n.hospitalization_dischargeEllipsis,
            color: Colors.red,
            onPressed: (h) => confirmDischarge(
              context,
              patientName: h.patient?.fullName,
              onConfirm: () => notifier.discharge(
                h,
                onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
                onSuccess: () => MessageUtils.showSuccessSnackbar(context, context.l10n.common_operationSuccessMessage),
              ),
            ),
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
