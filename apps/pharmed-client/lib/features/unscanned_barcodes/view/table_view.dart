part of 'unscanned_barcodes_screen.dart';

class _UnscannedTable extends StatelessWidget {
  const _UnscannedTable({
    required this.notifier,
    required this.sort,
    required this.onSortChanged,
    required this.selected,
    required this.onSelectionChanged,
    required this.onScan,
  });

  final UnscannedBarcodesNotifier notifier;
  final MedSort sort;
  final ValueChanged<MedSort> onSortChanged;
  final Set<Object> selected;
  final ValueChanged<Set<Object>> onSelectionChanged;
  final ValueChanged<PrescriptionItem> onScan;

  static String _patientName(PrescriptionItem i) =>
      (i.prescription?.hospitalization ?? i.hospitalization)?.patient?.fullName ?? i.patientName ?? '—';

  /// Yüklenen sayfalar içinde sıralama (sıralama alanları sunucuya gitmiyor).
  List<PrescriptionItem> _sorted() {
    final rows = [...notifier.items];
    int cmp(PrescriptionItem a, PrescriptionItem b) => switch (sort.columnId) {
      'medicine' => (a.medicine?.name ?? '').compareTo(b.medicine?.name ?? ''),
      'patient' => _patientName(a).compareTo(_patientName(b)),
      _ => (a.applicationDate ?? DateTime(0)).compareTo(b.applicationDate ?? DateTime(0)),
    };
    rows.sort((a, b) => sort.descending ? cmp(b, a) : cmp(a, b));
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MedTouchTable<PrescriptionItem>(
      columns: _columns(context),
      rows: _sorted(),
      rowKey: (item) => item.id ?? identityHashCode(item),
      sort: sort,
      onSortChanged: onSortChanged,
      selectable: true,
      selectedKeys: selected,
      onSelectionChanged: onSelectionChanged,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isLoading(notifier.fetchOp),
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      emptyTitle: l10n.unscannedBarcodes_alertEmptyTitle,
    );
  }

  List<MedColumn<PrescriptionItem>> _columns(BuildContext context) {
    final l10n = context.l10n;
    return [
      MedColumn(
        id: 'medicine',
        title: l10n.unscannedQr_header_medicine,
        flex: 3,
        sortable: true,
        cellBuilder: (_, item) => MedTableCell.twoLine(item.medicine?.name ?? '—', item.medicine?.barcode),
      ),
      MedColumn(
        id: 'patient',
        title: l10n.unscannedQr_header_patient,
        flex: 2.5,
        sortable: true,
        cellBuilder: (_, item) {
          final h = item.prescription?.hospitalization ?? item.hospitalization;
          final room = h?.bed?.room?.name ?? h?.room?.name;
          final secondary = [
            h?.patient?.protocolNo ?? item.protocolNo,
            if (room != null && room.isNotEmpty) l10n.patientCard_room(room),
          ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
          return MedTableCell.twoLine(_patientName(item), secondary.isEmpty ? null : secondary);
        },
      ),
      MedColumn(
        id: 'intake',
        title: l10n.unscannedQr_header_intake,
        width: 170,
        sortable: true,
        defaultDescending: true,
        cellBuilder: (_, item) => MedTableCell.mono(
          item.applicationDate == null ? null : DateFormat('dd.MM · HH:mm').format(item.applicationDate!),
        ),
      ),
      MedColumn(
        id: 'missing',
        title: l10n.unscannedQr_header_missing,
        width: 120,
        align: MedColumnAlign.end,
        cellBuilder: (_, item) => MedTableCell.number(
          '${notifier.requiredQrCountOf(item)} / ${notifier.totalQrCountOf(item)}',
          tone: MedTone.warning,
        ),
      ),
      MedColumn(
        id: 'action',
        title: '',
        width: 120,
        align: MedColumnAlign.end,
        cellBuilder: (_, item) =>
            MedTableCell.action(l10n.unscannedQr_scan, icon: PhosphorIcons.scan(), onPressed: () => onScan(item)),
      ),
    ];
  }
}
