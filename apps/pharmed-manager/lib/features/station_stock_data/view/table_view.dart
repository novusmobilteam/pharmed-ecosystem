part of 'station_stock_data_screen.dart';


class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final StationStockDataNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final isMobile = notifier.isMobileCabin;

    return Row(
      spacing: 12.0,
      children: [
        Expanded(
          flex: 6,
          // Tablo tipi kabin tipine göre değişir; key ile state'in diğer
          // tipe taşınması engellenir.
          child: isMobile
              ? ManagerTableView<BedAssignment>(
                  key: const ValueKey('station-stock-mobile'),
                  columnDefs: _buildMobileColumnDefs(context, notifier),
                  rows: notifier.tableBedAssignments,
                  rowKey: (item) => identityHashCode(item),
                  filters: [_CabinSelect(notifier: notifier)],
                  totalCount: notifier.tableBedAssignments.length,
                  // Paneldeki seçili göz: satırı listenin başında ve vurgulu.
                  activeRowKey: switch (notifier.tableBedAssignments) {
                    [final first, ...] when notifier.isBedAssignmentSelected(first) => identityHashCode(first),
                    _ => null,
                  },
                )
              : ManagerTableView<MedicineAssignment>(
                  key: const ValueKey('station-stock-master'),
                  columnDefs: _buildColumnDefs(context),
                  rows: notifier.tableAssignments,
                  rowKey: (item) => identityHashCode(item),
                  filters: [_CabinSelect(notifier: notifier)],
                  totalCount: notifier.tableAssignments.length,
                  activeRowKey: switch (notifier.tableAssignments) {
                    [final first, ...] when notifier.isAssignmentSelected(first) => identityHashCode(first),
                    _ => null,
                  },
                ),
        ),
        Expanded(
          flex: 2,
          // Salt-okunur: göz seçimi yalnızca tablodaki kaydı vurgular.
          child: isMobile
              ? MobileCabinMiniPanel(
                  slots: notifier.mobileSlots,
                  assignments: notifier.bedAssignments,
                  slotStatus: notifier.mobileSlotStatus,
                  selectedCellId: notifier.selectedCellId,
                  onCellTap: notifier.selectMobileCell,
                )
              : CabinAssignmentMiniPanel(
                  groups: notifier.groups,
                  assignments: notifier.assignments,
                  selectedUnitId: notifier.selectedUnitId,
                  onCellTap: notifier.selectMasterUnit,
                ),
        ),
      ],
    );
  }
}

List<TableColumnDef<MedicineAssignment>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  // TR: %50, EN: 50%, FR: 50 % — yerel ayara göre biçimlenir.
  final percentFormat = NumberFormat.percentPattern(Localizations.localeOf(context).toString());

  return [
    TableColumnDef(title: l10n.stationStock_drugColumn, displayValue: (item) => item.medicine?.name),
    TableColumnDef(title: l10n.stationStock_stockColumn, displayValue: (item) => item.totalQuantityLabel),
    TableColumnDef(
      title: l10n.stationStock_fillRateColumn,
      displayValue: (item) {
        final ratio = item.fillRatio;
        return ratio == null ? '-' : percentFormat.format(ratio);
      },
    ),
    TableColumnDef(title: l10n.stationStock_minColumn, displayValue: (item) => item.quantityLabel(item.minQuantity)),
    TableColumnDef(
      title: l10n.stationStock_criticalColumn,
      displayValue: (item) => item.quantityLabel(item.criticalQuantity),
    ),
    TableColumnDef(title: l10n.stationStock_maxColumn, displayValue: (item) => item.quantityLabel(item.maxQuantity)),
  ];
}

/// [#418] Mobil kabin: göz → hasta ve gözdeki ilaçlar.
List<TableColumnDef<BedAssignment>> _buildMobileColumnDefs(BuildContext context, StationStockDataNotifier notifier) {
  final l10n = context.l10n;

  String? orDash(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;

  return [
    TableColumnDef(
      title: l10n.stationStock_locationColumn,
      flex: 0.8,
      displayValue: (item) {
        final loc = notifier.cellLocationOf(item.cellId);
        return loc == null ? '-' : l10n.stationStock_mobileCellLabel(loc.drawer, loc.row, loc.column);
      },
      // Konum sıralaması metne göre değil sayısal sıraya göre (Ç1·S10 < Ç2·S1).
      sortValue: (item) {
        final loc = notifier.cellLocationOf(item.cellId);
        return loc == null ? 1 << 30 : loc.drawer * 10000 + loc.row * 100 + loc.column;
      },
    ),
    TableColumnDef(
      title: l10n.stationStock_patientColumn,
      flex: 1.4,
      displayValue: (item) => orDash(item.hospitalization?.patient?.fullName),
    ),
    TableColumnDef(
      title: l10n.stationStock_protocolNoColumn,
      displayValue: (item) => orDash(item.hospitalization?.patient?.protocolNo),
    ),
    TableColumnDef(
      title: l10n.stationStock_bedColumn,
      displayValue: (item) {
        final room = item.bed?.room?.name;
        final bed = item.bed?.name;
        if (room == null && bed == null) return '-';
        return [?room, ?bed].join(' / ');
      },
    ),
    TableColumnDef(
      title: l10n.stationStock_serviceColumn,
      displayValue: (item) => orDash(item.bed?.room?.service?.name ?? item.hospitalization?.inpatientService?.name),
    ),
    TableColumnDef(
      title: l10n.stationStock_medicinesColumn,
      flex: 2,
      displayValue: (item) => orDash(item.filledMedicines.map((m) => m.name).nonNulls.join(', ')),
    ),
  ];
}

/// Kabin seçimi (eski yan paneldeki istasyon → kabin ağacının düz hali).
class _CabinSelect extends StatelessWidget {
  const _CabinSelect({required this.notifier});

  final StationStockDataNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final cabins = [
      for (final station in notifier.sideCategories)
        for (final cabin in station.children ?? const <TableSideCategory>[])
          (id: cabin.id, label: '${station.label} · ${cabin.label}'),
    ];
    final selected = notifier.selectedCategoryId;
    return MedToolbarSelect<({String id, String label})>(
      title: context.l10n.stationStock_table_cabinNameColumn,
      options: cabins,
      labelOf: (c) => c.label,
      value: cabins.where((c) => c.id == selected).firstOrNull,
      onChanged: (c) => notifier.selectCategory(c.id),
    );
  }
}
