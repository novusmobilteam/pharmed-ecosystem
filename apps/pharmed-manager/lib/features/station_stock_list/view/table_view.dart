part of 'station_stock_list_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final StationStockListNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final columnDefs = _buildColumnDefs(context, isMobile: notifier.isMobileStation);

    // Seçim nesne kimliğiyle tutulur (notifier'daki Set<StationStock> ile aynı).
    Object keyOf(StationStock s) => identityHashCode(s);

    return ManagerTableView<StationStock>(
      columnDefs: columnDefs,
      rows: notifier.items,
      rowKey: keyOf,
      filters: [
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
      ],
      // Servis araması yok; yüklü stokta yerel arama.
      isLoading: notifier.isFetching,
      totalCount: notifier.items.length,
      selectable: true,
      selectedKeys: {for (final s in notifier.selectedItems) keyOf(s)},
      onSelectionChanged: (keys) =>
          notifier.onSelectionChanged({for (final s in notifier.items) if (keys.contains(keyOf(s))) s}),
      toolbarActions: [
        // Seçim yokken pasif — nedenini tooltip söyler.
        Tooltip(
          message: notifier.canPrint ? context.l10n.stationStock_printButton : context.l10n.stationStock_printHint,
          child: MedButton(
            label: context.l10n.stationStock_printButton,
            prefixIcon: Icon(PhosphorIcons.printer(), size: 16),
            size: MedButtonSize.sm,
            variant: MedButtonVariant.secondary,
            onPressed: notifier.canPrint ? () => _printSelected(context) : null,
          ),
        ),
      ],
    );
  }

  /// [SWREQ-MGR-STATIONSTOCK-002] Seçili satırları istasyon stok çıktısı
  /// formatında (barkodlu) sistem yazdırma diyaloğuna gönderir.
  Future<void> _printSelected(BuildContext context) async {
    final rows = notifier.selectedItems;
    if (rows.isEmpty) return;

    await printStationStockList(context: context, stationName: notifier.selectedStation?.name, stocks: rows);
  }
}

/// Backend ham miktarı — ölçü birimli ilaçta ml: "360 ml (3.6 Adet)" (#301).
String _qty(num? value, StationStock item) =>
    item.medicine?.backendQuantityLabel(value) ?? (value ?? 0).formatFractional;

/// Mobil kabin servisi yalnızca mevcut miktarı döner — [isMobile] iken
/// max/rezerve/kalan/dolum sütunları "0" göstermesin diye gizlenir.
List<TableColumnDef<StationStock>> _buildColumnDefs(BuildContext context, {required bool isMobile}) => [
  TableColumnDef(title: context.l10n.stationStock_table_cabinNameColumn, displayValue: (item) => item.cabin?.name),
  TableColumnDef(title: context.l10n.stationStock_table_codeColumn, displayValue: StationStockListNotifier.codeOf),
  TableColumnDef(title: context.l10n.stationStock_table_barcodeColumn, displayValue: (item) => item.medicine?.barcode),
  TableColumnDef(title: context.l10n.medicine_fieldName, displayValue: (item) => item.medicine?.name),
  if (!isMobile)
    TableColumnDef(
      title: context.l10n.stationStock_table_maxQuantityColumn,
      displayValue: (item) => _qty(item.maxQuantity, item),
    ),
  TableColumnDef(
    title: context.l10n.stationStock_table_currentQuantityColumn,
    displayValue: (item) => _qty(item.currentQuantity, item),
  ),
  if (!isMobile) ...[
    TableColumnDef(
      title: context.l10n.stationStock_table_reservedColumn,
      displayValue: (item) => _qty(item.reservedQuantity, item),
    ),
    TableColumnDef(
      title: context.l10n.stationStock_table_remainingColumn,
      displayValue: (item) => _qty(item.remainingQuantity, item),
      sortValue: (item) => item.remainingQuantity ?? 0,
    ),
    TableColumnDef(
      title: context.l10n.stationStock_table_fillingColumn,
      displayValue: (item) => _qty(item.fillingQuantity, item),
      sortValue: (item) => item.fillingQuantity ?? 0,
    ),
  ],
];
