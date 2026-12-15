part of 'medicine_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final MedicineNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<Medicine>(
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (medicine) => medicine.id ?? identityHashCode(medicine),
      onSearch: notifier.search,
      isLoading: notifier.isLoading(notifier.fetchOp) || notifier.isLoading(notifier.deleteOp),
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      onOpenDetail: (medicine) => _openEditor(context, notifier, medicine),
      activeRowKey: notifier.isPanelOpen ? notifier.selectedMedicine?.id : null,
      rowActions: [
        TableActionItem.edit(context: context, onPressed: (medicine) => _openEditor(context, notifier, medicine)),
        TableActionItem.delete(context: context, onPressed: (medicine) => _onDelete(context, notifier, medicine)),
      ],
    );
  }
}

/// İlaç sağ panelde, tıbbi sarf kendi dialogunda düzenlenir. Önceden tıbbi
/// sarf da ilaç paneline gidiyor ve `Drug`'a dönüştürülemediği için hata
/// veriyordu.
Future<void> _openEditor(BuildContext context, MedicineNotifier notifier, Medicine medicine) async {
  if (medicine is MedicalConsumable) {
    final saved = await showMedicalConsumableFormView(context, initial: medicine);
    if (saved) notifier.fetch();
    return;
  }
  notifier.openPanel(medicine: medicine);
}

/// G05 sütunları: ad · barkod · ATC · form · bayraklar · durum.
List<TableColumnDef<Medicine>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.medicine_table_nameColumn, flex: 2.2, displayValue: (item) => item.name),
  TableColumnDef(
    title: context.l10n.medicine_table_barcodeColumn,
    flex: 1.2,
    displayValue: (item) => item.barcode,
    cellBuilder: (item) => MedTableCell.mono(item.barcode),
  ),
  TableColumnDef(
    title: context.l10n.medicine_table_atcCodeColumn,
    displayValue: (item) => item.when(drug: (d) => d.atcCode, consumable: (_) => null),
    cellBuilder: (item) => MedTableCell.mono(item.when(drug: (d) => d.atcCode, consumable: (_) => null)),
  ),
  TableColumnDef(
    title: context.l10n.medicine_table_formColumn,
    displayValue: (item) => item.when(
      drug: (d) => d.dosageForm?.name,
      consumable: (_) => context.l10n.medicine_typeConsumable,
    ),
  ),
  TableColumnDef(
    title: context.l10n.medicine_table_flagsColumn,
    flex: 1.4,
    displayValue: (item) => item.when(drug: (d) => drugFlagLabels(context, d).join(', '), consumable: (_) => ''),
    cellBuilder: (item) {
      final flags = item.when(drug: (d) => drugFlagLabels(context, d), consumable: (_) => const <String>[]);
      if (flags.isEmpty) return null;
      return Row(
        spacing: 4,
        children: [
          Flexible(child: MedTableCell.badge(flags.first, tone: MedTone.info)),
          if (flags.length > 1)
            Text(
              '+${flags.length - 1}',
              style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11.5, color: MedColors.text3),
            ),
        ],
      );
    },
  ),
  TableColumnDef(
    title: context.l10n.common_statusLabel,
    flex: 0.8,
    displayValue: (item) => item.when(drug: (d) => d.status.label, consumable: (c) => c.status.label),
    cellBuilder: (item) {
      final status = item.when(drug: (d) => d.status, consumable: (c) => c.status);
      return MedTableCell.badge(status.label, tone: status == Status.active ? MedTone.success : MedTone.neutral);
    },
  ),
];
