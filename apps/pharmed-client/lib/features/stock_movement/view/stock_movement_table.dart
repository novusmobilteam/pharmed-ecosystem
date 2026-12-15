part of 'stock_movement_screen.dart';

class _MovementTable extends StatelessWidget {
  const _MovementTable({required this.notifier});
  final StockMovementNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return MedTouchTable<StationTransaction>(
      columns: _columns(context),
      rows: notifier.rows,
      rowKey: (t) => t.id ?? Object.hash(t.transactionDate, t.material, t.quantity, t.operationId),
      sort: notifier.sort,
      onSortChanged: notifier.setSort,
      isLoading: notifier.isFetching,
      hasError: notifier.isFetchFailed,
      errorMessage: notifier.statusMessage,
      onRetry: notifier.refresh,
      emptyTitle: context.l10n.movement_emptyTitle,
      emptyMessage: context.l10n.movement_emptyDescription,
      onClearFilters: notifier.hasFilter ? notifier.clearFilters : null,
    );
  }
}

/// İşlemin stok yönü: dolum ve iade girişi stoğu artırır; alım, fire, imha,
/// boşaltma azaltır. Diğerlerinde (sayım, iade talebi) işaret gösterilmez.
String _signedQuantity(StationTransaction t) {
  final q = (t.quantity ?? 0).formatFractional;
  return switch (t.transactionType) {
    StationTransactionType.refill || StationTransactionType.refundInward => '+$q',
    StationTransactionType.materialPurchasing ||
    StationTransactionType.wastage ||
    StationTransactionType.destruction ||
    StationTransactionType.unloading ||
    StationTransactionType.stockOut => '−$q',
    _ => q,
  };
}

String? _location(StationTransaction t) {
  final parts = [
    if ((t.cabinName ?? '').isNotEmpty) t.cabinName!,
    if (t.order != null) 'Ç${t.order}',
    if (t.compartment != null) '${t.compartment}',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

List<MedColumn<StationTransaction>> _columns(BuildContext context) {
  final l10n = context.l10n;
  final dateFormat = DateFormat('d MMM · HH:mm', Localizations.localeOf(context).toString());
  return [
    MedColumn(
      id: 'date',
      title: l10n.movement_header_date,
      width: 150,
      sortable: true,
      defaultDescending: true,
      cellBuilder: (_, t) => MedTableCell.mono(t.transactionDate == null ? null : dateFormat.format(t.transactionDate!)),
    ),
    MedColumn(
      id: 'type',
      title: l10n.movement_header_type,
      width: 170,
      sortable: true,
      cellBuilder: (context, t) => t.transactionType == null
          ? MedTableCell.empty()
          : MedTableCell.badge(t.transactionType!.label(context), tone: StockMovementGroup.of(t.transactionType).tone),
    ),
    MedColumn(
      id: 'material',
      title: l10n.movement_header_material,
      flex: 2,
      sortable: true,
      cellBuilder: (_, t) => MedTableCell.text(t.material),
    ),
    MedColumn(
      id: 'location',
      title: l10n.movement_header_location,
      width: 200,
      cellBuilder: (_, t) => MedTableCell.mono(_location(t)),
    ),
    MedColumn(
      id: 'quantity',
      title: l10n.movement_header_quantity,
      width: 110,
      align: MedColumnAlign.end,
      sortable: true,
      defaultDescending: true,
      cellBuilder: (_, t) => MedTableCell.number(_signedQuantity(t)),
    ),
    MedColumn(
      id: 'patient',
      title: l10n.movement_header_patient,
      flex: 1,
      cellBuilder: (_, t) => (t.patient ?? '').isEmpty ? MedTableCell.empty() : MedTableCell.twoLine(t.patient!, t.protocolCode),
    ),
    MedColumn(
      id: 'user',
      title: l10n.movement_header_user,
      width: 160,
      cellBuilder: (_, t) => MedTableCell.text(t.performedBy, emphasized: false),
    ),
  ];
}
