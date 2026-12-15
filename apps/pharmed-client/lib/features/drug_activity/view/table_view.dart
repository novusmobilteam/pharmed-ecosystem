part of 'drug_activity_screen.dart';

class TableView extends ConsumerWidget {
  const TableView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(drugActivityNotifierProvider);
    final selected = notifier.selected;

    return MedTableDetailLayout(
      table: MedTouchTable<PrescriptionItemMovement>(
        columns: _columns(context),
        rows: notifier.items,
        rowKey: (item) => item.id,
        activeRowKey: selected?.id,
        onRowTap: notifier.select,
        totalCount: notifier.totalCount,
        hasMore: notifier.hasMore,
        isLoading: notifier.isLoading(notifier.fetchOp),
        isLoadingMore: notifier.isLoadingMore,
        onLoadMore: notifier.loadMore,
        hasError: notifier.hasLoadError,
        onRetry: notifier.fetch,
      ),
      detail: selected == null
          ? null
          : _DetailPanel(key: ValueKey(selected.id), item: selected, onClose: () => notifier.select(null)),
    );
  }
}

/// "P-0042 · Oda 312" — protokol ve oda.
String? _patientMeta(PrescriptionItemMovement item) {
  final h = item.prescriptionItem?.prescription?.hospitalization;
  final parts = [
    if (h?.code != null) '${h!.code}',
    if ((h?.room?.name ?? '').isNotEmpty) h!.room!.name!,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

String _dose(PrescriptionItemMovement item) =>
    item.prescriptionItem?.medicine?.dispensedQuantityLabel(item.quantity) ?? item.quantity.formatFractional;

List<MedColumn<PrescriptionItemMovement>> _columns(BuildContext context) {
  final l10n = context.l10n;
  return [
    MedColumn(
      id: 'time',
      title: l10n.drugActivity_header_time,
      width: 110,
      cellBuilder: (_, item) => MedTableCell.twoLine(item.createdAt.formattedTime, item.createdAt.formattedDate),
    ),
    MedColumn(
      id: 'patient',
      title: l10n.drugActivity_header_patient,
      flex: 1.2,
      cellBuilder: (_, item) {
        final name = item.prescriptionItem?.prescription?.hospitalization?.patient?.fullName;
        return name == null ? MedTableCell.empty() : MedTableCell.twoLine(name, _patientMeta(item));
      },
    ),
    MedColumn(
      id: 'medicine',
      title: l10n.drugActivity_header_medicine,
      flex: 1.6,
      cellBuilder: (_, item) => MedTableCell.text(item.prescriptionItem?.medicine?.name),
    ),
    MedColumn(
      id: 'dose',
      title: l10n.drugActivity_header_dose,
      width: 120,
      align: MedColumnAlign.end,
      cellBuilder: (_, item) => MedTableCell.text(_dose(item), emphasized: false),
    ),
    MedColumn(
      id: 'status',
      title: l10n.drugActivity_header_status,
      width: 170,
      cellBuilder: (context, item) => MedTableCell.badge(item.type.label(context), tone: item.type.tone),
    ),
    MedColumn(
      id: 'actor',
      title: l10n.drugActivity_header_actor,
      width: 160,
      cellBuilder: (_, item) => MedTableCell.text(item.actorName, emphasized: false),
    ),
  ];
}
