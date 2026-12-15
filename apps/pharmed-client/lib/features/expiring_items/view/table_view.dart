part of 'expiring_items_screen.dart';

class TableView extends ConsumerWidget {
  const TableView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(expiringItemsNotifierProvider);

    return MedTouchTable<CabinStock>(
      columns: _columns(context),
      rows: notifier.items,
      rowKey: (item) => item.id ?? Object.hash(item.cabinDrawerDetailId, item.miadDate, item.materialId),
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isLoading(notifier.fetchOp),
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      footerLabel: context.l10n.expiringItems_footer('${notifier.days}', '${notifier.totalCount}'),
    );
  }
}

/// Kalan süre rozeti: geçmiş ve 7 gün içi kırmızı, 30 gün içi amber, ötesi gri.
Widget _remainingBadge(BuildContext context, CabinStock item) {
  final days = item.remainingDay;
  if (item.miadDate == null || days == null) return MedTableCell.empty();
  if (days < 0) return MedTableCell.badge(context.l10n.expiringItems_expired, tone: MedTone.error);
  final tone = days <= 7 ? MedTone.error : (days <= 30 ? MedTone.warning : MedTone.neutral);
  return MedTableCell.badge(context.l10n.expiringItems_remainingDays('$days'), tone: tone);
}

List<MedColumn<CabinStock>> _columns(BuildContext context) {
  final l10n = context.l10n;
  return [
    MedColumn(
      id: 'medicine',
      title: l10n.expiringItems_header_medicine,
      flex: 2,
      cellBuilder: (_, item) => MedTableCell.text(item.medicine?.name),
    ),
    MedColumn(
      id: 'barcode',
      title: l10n.expiringItems_header_barcode,
      width: 190,
      cellBuilder: (_, item) => MedTableCell.mono(item.medicine?.barcode),
    ),
    MedColumn(
      id: 'location',
      title: l10n.expiringItems_header_location,
      width: 200,
      cellBuilder: (_, item) => MedTableCell.text(item.position.trim(), emphasized: false),
    ),
    MedColumn(
      id: 'quantity',
      title: l10n.expiringItems_header_quantity,
      width: 130,
      align: MedColumnAlign.end,
      cellBuilder: (_, item) => MedTableCell.text(
        item.medicine?.stockLabel(item.quantity) ?? item.quantity.formatFractional,
        emphasized: false,
      ),
    ),
    MedColumn(
      id: 'expiry',
      title: l10n.expiringItems_header_expiry,
      width: 150,
      cellBuilder: (_, item) => MedTableCell.mono(item.miadDate.formattedDate),
    ),
    MedColumn(
      id: 'remaining',
      title: l10n.expiringItems_header_remaining,
      width: 170,
      cellBuilder: _remainingBadge,
    ),
  ];
}
