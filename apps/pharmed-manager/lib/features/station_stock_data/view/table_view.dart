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
                  header: notifier.groups.isEmpty ? null : _StockSummary(notifier: notifier),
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

/// G23 stok seviyesi: mevcut ≤ kritik → kritik, ≤ min → düşük, aksi normal.
enum _StockLevel { critical, low, normal }

_StockLevel _levelOf(MedicineAssignment a) {
  final q = a.totalQuantity;
  if (q <= a.criticalQuantity.toDouble()) return _StockLevel.critical;
  if (q <= a.minQuantity.toDouble()) return _StockLevel.low;
  return _StockLevel.normal;
}

String _levelLabel(BuildContext context, _StockLevel level) => switch (level) {
  _StockLevel.critical => context.l10n.stationStock_levelCritical,
  _StockLevel.low => context.l10n.stationStock_levelLow,
  _StockLevel.normal => context.l10n.stationStock_levelNormal,
};

MedTone _levelTone(_StockLevel level) => switch (level) {
  _StockLevel.critical => MedTone.error,
  _StockLevel.low => MedTone.warning,
  _StockLevel.normal => MedTone.success,
};

String _cellOf(MedicineAssignment a) {
  final slot = a.drawerUnit?.drawerSlot?.orderNumber;
  final cell = a.drawerUnit?.compartmentNo;
  if (slot == null && cell == null) return '-';
  return [if (slot != null) 'Ç$slot', if (cell != null) '$cell'].join(' · ');
}

List<TableColumnDef<MedicineAssignment>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;

  return [
    TableColumnDef(
      title: l10n.stationStock_locationColumn,
      flex: 0.7,
      displayValue: _cellOf,
      sortValue: (item) => (item.drawerUnit?.drawerSlot?.orderNumber ?? 0) * 1000 + (item.drawerUnit?.orderNo ?? 0),
      cellBuilder: (item) => MedTableCell.mono(_cellOf(item)),
    ),
    TableColumnDef(title: l10n.stationStock_drugColumn, flex: 2, displayValue: (item) => item.medicine?.name),
    TableColumnDef(
      title: l10n.stationStock_stockColumn,
      displayValue: (item) => item.totalQuantityLabel,
      sortValue: (item) => item.totalQuantity,
    ),
    TableColumnDef(
      title: l10n.assignment_columnThresholds,
      displayValue: (item) => [
        item.quantityLabel(item.minQuantity),
        item.quantityLabel(item.criticalQuantity),
        item.quantityLabel(item.maxQuantity),
      ].join(' / '),
    ),
    TableColumnDef(
      title: l10n.stationStock_levelColumn,
      flex: 0.8,
      displayValue: (item) => _levelLabel(context, _levelOf(item)),
      sortValue: (item) => _levelOf(item).index,
      cellBuilder: (item) {
        final level = _levelOf(item);
        return MedTableCell.badge(_levelLabel(context, level), tone: _levelTone(level));
      },
    ),
  ];
}

/// G23 özet şeridi: atanmış göz / toplam, kritik ve düşük stok sayıları.
class _StockSummary extends StatelessWidget {
  const _StockSummary({required this.notifier});

  final StationStockDataNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totalCells = notifier.groups.fold<int>(0, (sum, g) => sum + g.units.length);
    final assigned = notifier.assignments.length;
    final levels = notifier.assignments.map(_levelOf).toList();
    final critical = levels.where((l) => l == _StockLevel.critical).length;
    final low = levels.where((l) => l == _StockLevel.low).length;

    Widget tile(String label, String value, {MedTone? tone, String? hint}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 11.5, color: MedColors.text3)),
          Text(
            value,
            style: TextStyle(
              fontFamily: MedFonts.mono,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: tone == null ? MedColors.text : MedSemanticColors.of(tone).foreground,
            ),
          ),
          if (hint != null)
            Text(hint, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 11, color: MedColors.text3)),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          tile(
            l10n.stationStock_summaryAssignedCells,
            '$assigned / $totalCells',
            hint: l10n.stationStock_summaryEmptyCells((totalCells - assigned).clamp(0, totalCells).toString()),
          ),
          tile(l10n.stationStock_levelCritical, '$critical', tone: critical > 0 ? MedTone.error : null),
          tile(l10n.stationStock_levelLow, '$low', tone: low > 0 ? MedTone.warning : null),
        ],
      ),
    );
  }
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
  Widget build(BuildContext context) => ManagerTreeSelect(
    title: context.l10n.stationStock_table_cabinNameColumn,
    categories: notifier.sideCategories,
    selectedId: notifier.selectedCategoryId,
    onChanged: notifier.selectCategory,
  );
}
