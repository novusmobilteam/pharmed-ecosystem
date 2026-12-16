part of 'redirected_orders_screen.dart';

String _patientName(RedirectedOrder o) {
  final name = [o.patientName, o.patientSurname].where((p) => p != null && p.trim().isNotEmpty).join(' ');
  return name.isEmpty ? '—' : name;
}

/// Bekleyen = iptal edilmemiş ve hedef istasyonda henüz alınmamış.
bool _isPending(RedirectedOrder o) => !(o.isCancel ?? false) && o.receivedDate == null;

DateTime? _orderDate(RedirectedOrder o) => o.prescriptionItem?.time ?? o.receivedDate;

class _RedirectedTable extends StatelessWidget {
  const _RedirectedTable({
    required this.notifier,
    required this.rows,
    required this.sort,
    required this.onSortChanged,
    this.onClearFilters,
  });

  final RedirectedOrdersNotifier notifier;
  final List<RedirectedOrder> rows;
  final MedSort sort;
  final ValueChanged<MedSort> onSortChanged;
  final VoidCallback? onClearFilters;

  List<RedirectedOrder> _sorted() {
    final list = [...rows];
    int cmp(RedirectedOrder a, RedirectedOrder b) => switch (sort.columnId) {
      'patient' => _patientName(a).compareTo(_patientName(b)),
      'medicine' => (a.materialName ?? '').compareTo(b.materialName ?? ''),
      _ => (_orderDate(a) ?? DateTime(0)).compareTo(_orderDate(b) ?? DateTime(0)),
    };
    list.sort((a, b) => sort.descending ? cmp(b, a) : cmp(a, b));
    return list;
  }

  void _confirmCancel(BuildContext context, RedirectedOrder o) {
    final l10n = context.l10n;
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.custom,
      customTitle: l10n.redirectedOrders_cancelTitle,
      customMessage: l10n.redirectedOrders_cancelMessage(
        _patientName(o),
        o.materialName ?? '—',
        o.stationName ?? '—',
      ),
      confirmButtonText: l10n.redirectedOrders_cancelConfirm,
      cancelButtonText: l10n.common_dismissButton,
      color: MedColors.red,
      iconData: PhosphorIcons.arrowsSplit(),
      onConfirm: () => notifier.cancelOrder(
        o.id!,
        onSuccess: () => MessageUtils.showSuccessSnackbar(context, l10n.common_operationSuccessMessage),
        onError: (message) => MessageUtils.showErrorSnackbar(context, message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MedTouchTable<RedirectedOrder>(
      columns: _columns(context),
      rows: _sorted(),
      rowKey: (o) => o.id ?? identityHashCode(o),
      sort: sort,
      onSortChanged: onSortChanged,
      activeRowKey: notifier.cancellingId,
      isLoading: notifier.isFetchingOrders && rows.isEmpty,
      emptyTitle: l10n.redirectedOrders_emptyTitle,
      onClearFilters: onClearFilters,
    );
  }

  Widget _status(BuildContext context, RedirectedOrder o) {
    final l10n = context.l10n;
    if (notifier.cancellingId != null && o.id == notifier.cancellingId) {
      return MedTableCell.badge(l10n.redirectedOrders_statusCancelling, tone: MedTone.warning);
    }
    if (o.isCancel ?? false) return MedTableCell.badge(l10n.redirectedOrders_statusCancelled, tone: MedTone.neutral);
    if (o.receivedDate != null) return MedTableCell.badge(l10n.redirectedOrders_statusReceived, tone: MedTone.success);
    return MedTableCell.badge(l10n.redirectedOrders_statusPending, tone: MedTone.info);
  }

  Widget _action(BuildContext context, RedirectedOrder o) {
    final l10n = context.l10n;
    if (notifier.cancellingId != null && o.id == notifier.cancellingId) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          Text(
            l10n.redirectedOrders_statusCancelling,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
          ),
        ],
      );
    }
    if (!_isPending(o) || o.id == null) return MedTableCell.empty();
    return MedTableCell.action(
      l10n.redirectedOrders_cancelAction,
      icon: PhosphorIcons.x(),
      onPressed: notifier.isCancellingOrder ? null : () => _confirmCancel(context, o),
    );
  }

  List<MedColumn<RedirectedOrder>> _columns(BuildContext context) {
    final l10n = context.l10n;
    return [
      MedColumn(
        id: 'patient',
        title: l10n.directedOrders_table_patientColumn,
        flex: 2,
        sortable: true,
        cellBuilder: (_, o) => MedTableCell.twoLine(_patientName(o), o.prescriptionItem?.protocolNo ?? o.tcNo),
      ),
      MedColumn(
        id: 'medicine',
        title: l10n.directedOrders_table_materialColumn,
        flex: 2.4,
        sortable: true,
        cellBuilder: (_, o) => MedTableCell.text(o.materialName),
      ),
      MedColumn(
        id: 'target',
        title: l10n.directedOrders_table_targetStationColumn,
        flex: 2,
        cellBuilder: (_, o) => MedTableCell.twoLine(o.stationName ?? '—', o.serviceName),
      ),
      MedColumn(
        id: 'date',
        title: l10n.redirectedOrders_header_date,
        width: 170,
        sortable: true,
        defaultDescending: true,
        cellBuilder: (_, o) {
          final t = _orderDate(o);
          return MedTableCell.mono(t == null ? null : DateFormat('dd.MM · HH:mm').format(t));
        },
      ),
      MedColumn(id: 'status', title: l10n.redirectedOrders_header_status, width: 160, cellBuilder: _status),
      MedColumn(id: 'action', title: '', width: 170, align: MedColumnAlign.end, cellBuilder: _action),
    ];
  }
}
