part of 'patient_inventory_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final PatientInventoryReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView(
      menu: menu,
      columnDefs: _buildColumnDefs(context, notifier.selectedHospitalization?.patient),
      rows: notifier.items,
      rowKey: identityHashCode,
      filters: [
        MedToolbarSelect<Hospitalization>(
          title: context.l10n.report_patientLabel,
          icon: PhosphorIcons.user(),
          options: notifier.hospitalizations,
          labelOf: (h) => h.patient?.fullName ?? '-',
          value: notifier.selectedHospitalization,
          onChanged: notifier.selectHospitalization,
        ),
        MedDateRangeField(value: notifier.activeDateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      onSearch: notifier.search,
      needsSelection: notifier.selectedHospitalization == null,
      selectionTitle: context.l10n.report_selectPatientTitle,
      selectionMessage: context.l10n.report_selectPatientMessage,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      pdfHeaderBuilder: PdfReportHeader.build(
        title: context.l10n.patientInventory_pdf_title(notifier.selectedHospitalization?.patient?.fullName ?? '-'),
        infoLines: [
          if (notifier.selectedHospitalization?.patient?.id != null)
            context.l10n.patientInventory_pdf_patientCode(notifier.selectedHospitalization!.patient!.id!),
          if (notifier.selectedHospitalization?.physicalService?.name != null)
            context.l10n.patientInventory_pdf_service(notifier.selectedHospitalization!.physicalService!.name!),
          if (notifier.selectedHospitalization?.bed?.name != null)
            context.l10n.patientInventory_pdf_bed(notifier.selectedHospitalization!.bed!.name!),
          context.l10n.patientInventory_pdf_reportDate(DateTime.now().formattedDate),
        ],
        showDate: false,
      ),
    );
  }
}

/// Hasta bilgisi satırın reçetesindeki yatıştan, yoksa seçili yatıştan alınır.
Patient? _patientOf(PrescriptionItem i, Patient? selected) => i.prescription?.hospitalization?.patient ?? selected;

/// İlaç No = ilacın kodu (yalnızca ilaçlarda; tıbbi sarfta yok).
String _medicineCode(Medicine? medicine) => medicine is Drug ? (medicine.code ?? '-') : '-';

List<TableColumnDef<PrescriptionItem>> _buildColumnDefs(BuildContext context, Patient? selectedPatient) => [
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_tcNoColumn,
    displayValue: (i) => _patientOf(i, selectedPatient)?.tcNo ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_genderColumn,
    flex: 0.7,
    displayValue: (i) => _patientOf(i, selectedPatient)?.gender?.label ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_birthDateColumn,
    flex: 0.8,
    displayValue: (i) => _patientOf(i, selectedPatient)?.birthDate?.formattedDate ?? '-',
    sortValue: (i) => _patientOf(i, selectedPatient)?.birthDate,
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_doctorColumn,
    flex: 0.8,
    displayValue: (i) => i.doctor?.fullName ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_departmentColumn,
    flex: 1.2,
    displayValue: (i) => i.prescription?.hospitalization?.physicalService?.name ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_medicineCodeColumn,
    displayValue: (i) => _medicineCode(i.medicine),
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_barcodeColumn,
    displayValue: (i) => i.medicine?.barcode ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_medicineColumn,
    displayValue: (i) => i.medicine?.name ?? '-',
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_requestedQuantityColumn,
    displayValue: (i) => i.medicine?.prescriptionDoseText(context, i.dosePiece) ?? i.dosePiece.formatFractional,
    sortValue: (i) => i.dosePiece,
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_processedQuantityColumn,
    displayValue: (i) => i.medicine?.backendQuantityLabel(i.lastMovement?.quantity) ?? (i.lastMovement?.quantity).formatFractional,
    sortValue: (i) => i.lastMovement?.quantity,
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_requestDateColumn,
    displayValue: (i) => i.prescription?.prescriptionDate?.formattedDate ?? '-',
    sortValue: (i) => i.prescription?.prescriptionDate,
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_processDateColumn,
    displayValue: (i) => i.prescription?.prescriptionDate?.formattedDate ?? '-',
    sortValue: (i) => i.prescription?.prescriptionDate,
  ),
  TableColumnDef<PrescriptionItem>(
    title: context.l10n.patientInventory_table_movementColumn,
    displayValue: (i) => i.lastMovement?.type.label(context) ?? '-',
    cellBuilder: (i) => i.lastMovement != null ? MedRxMovementChip(status: i.lastMovement!.type) : const Text('-'),
  ),
];
