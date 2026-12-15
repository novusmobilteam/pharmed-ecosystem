part of 'unscanned_barcodes_screen.dart';

class _TableView extends StatelessWidget {
  const _TableView({required this.notifier});

  final UnscannedBarcodesNotifier notifier;

  Future<void> _scan(BuildContext context, PrescriptionItem item) async {
    final outcome = await showQrScanDialog(
      context,
      request: QrScanRequest(
        operationLabel: context.l10n.qrScan_operationUnscanned,
        medicineName: item.medicine?.name ?? '—',
        requiredCount: notifier.requiredQrCountOf(item),
        expectedGtin: notifier.expectedGtinOf(item),
        allowPartialSubmit: true,
      ),
      onSubmit: (codes) => notifier.scanQrCode(item, codes),
    );
    if (outcome == QrScanOutcome.submitted) await notifier.fetch();
  }

  @override
  Widget build(BuildContext context) {
    const modes = BarcodeListMode.values;
    final l10n = context.l10n;
    return ManagerTableView<PrescriptionItem>(
      columnDefs: _buildColumnDefs(context, showWarning: notifier.mode == BarcodeListMode.unscanned),
      rows: notifier.items,
      rowKey: (item) => item.id ?? identityHashCode(item),
      filters: [
        MedSegmentedButton(
          labels: [
            for (final m in modes)
              switch (m) {
                BarcodeListMode.unscanned => l10n.unscannedBarcodes_tabUnscanned,
                BarcodeListMode.scanned => l10n.unscannedBarcodes_tabScanned,
                BarcodeListMode.deleted => l10n.unscannedBarcodes_tabDeleted,
              },
          ],
          selectedIndex: modes.indexOf(notifier.mode),
          onChanged: (i) => notifier.setMode(modes[i]),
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
      // Okutulmayanda satır seçilir: başlıktaki "Uyarıyı Aç/Kapat" seçili satıra uygulanır.
      activeRowKey: notifier.canSelectItem ? notifier.selectedItem?.id : null,
      onRowTap: notifier.canSelectItem ? (item) => notifier.selectedItem = item : null,
      onOpenDetail: (item) => BarcodeDetailDialog.show(context, item: item, mode: notifier.mode),
      rowActions: [
        // Tüm modlarda (okutulmayan / okutulan / silinen) detay.
        TableActionItem(
          icon: MedGridIcons.detail,
          tooltip: l10n.unscannedBarcodes_detailTooltip,
          onPressed: (item) => BarcodeDetailDialog.show(context, item: item, mode: notifier.mode),
        ),
        if (notifier.canSelectItem) ...[
          TableActionItem(
            icon: PhosphorIcons.qrCode(),
            tooltip: l10n.qrScan_dialogTitle,
            onPressed: (item) => _scan(context, item),
          ),
          TableActionItem(
            icon: PhosphorIcons.trash(),
            color: MedColors.red,
            tooltip: l10n.common_deleteTooltip,
            onPressed: (data) => showDeleteDescriptionView(context, data),
          ),
        ],
      ],
    );
  }
}

List<TableColumnDef<PrescriptionItem>> _buildColumnDefs(BuildContext context, {required bool showWarning}) => [
  // G25 sütun sırası: Alım · İlaç · Hasta · Kullanıcı · Miktar · Okutulan/Eksik · Uyarı.
  TableColumnDef(
    title: context.l10n.patientInventory_table_processDateColumn,
    flex: 0.9,
    displayValue: (item) => item.applicationDate.formattedDateTime,
    sortValue: (item) => item.applicationDate,
    cellBuilder: (item) => MedTableCell.mono(item.applicationDate.formattedDateTime),
  ),
  TableColumnDef(
    title: context.l10n.enumCore_medicineTypeDrug,
    flex: 1.8,
    displayValue: (item) => item.medicine?.name,
    cellBuilder: (item) => MedTableCell.twoLine(item.medicine?.name ?? '-', item.medicine?.barcode),
  ),
  TableColumnDef(
    title: context.l10n.drugActivity_table_patientColumn,
    displayValue: (item) => item.prescription?.hospitalization?.patient?.fullName,
  ),
  TableColumnDef(title: context.l10n.movement_performedBy, displayValue: (item) => item.applicationUser?.fullName),
  TableColumnDef(
    title: context.l10n.movement_quantityLabel,
    displayValue: (item) => item.medicine?.prescriptionDoseText(context, item.dosePiece) ?? item.dosePiece.formatFractional,
  ),
  TableColumnDef(
    title: context.l10n.unscannedBarcodes_table_scannedCountColumn,
    numeric: true,
    displayValue: (item) => '${item.qrCodeCount ?? 0}',
    sortValue: (item) => item.qrCodeCount ?? 0,
  ),
  TableColumnDef(
    title: context.l10n.unscannedBarcodes_table_missingCountColumn,
    numeric: true,
    displayValue: (item) => item.missingQrCodeCount?.toString() ?? '-',
    sortValue: (item) => item.missingQrCodeCount ?? 0,
    cellBuilder: (item) => MedTableCell.number(
      item.missingQrCodeCount?.toString() ?? '-',
      tone: (item.missingQrCodeCount ?? 0) > 0 ? MedTone.error : null,
    ),
  ),
  // Uyarı yalnızca okutulmayan kayıtlarda anlamlı (client dashboard'a düşer).
  if (showWarning)
    TableColumnDef(
      title: context.l10n.unscannedBarcodes_table_warningColumn,
      displayValue: (item) => item.isWarningOn
          ? context.l10n.unscannedBarcodes_status_warningOn
          : context.l10n.unscannedBarcodes_status_warningOff,
      sortValue: (item) => item.isWarningOn ? 1 : 0,
      cellBuilder: (item) => Align(
        alignment: Alignment.centerLeft,
        child: MedChip(
          label: item.isWarningOn
              ? context.l10n.unscannedBarcodes_status_warningOn
              : context.l10n.unscannedBarcodes_status_warningOff,
          icon: item.isWarningOn ? PhosphorIcons.bellRinging() : PhosphorIcons.bellSlash(),
          style: item.isWarningOn ? MedChipStyle.warning : MedChipStyle.neutral,
          shape: MedChipShape.pill,
          size: MedChipSize.sm,
          showBorder: false,
          mono: false,
        ),
      ),
    ),
];
