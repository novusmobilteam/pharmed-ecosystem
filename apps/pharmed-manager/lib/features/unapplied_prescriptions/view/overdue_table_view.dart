part of 'unapplied_prescriptions_screen.dart';

/// Geciken uygulamalar tablosu — her satır tek bir reçete kalemi (ilaç uygulaması).
/// Açıldığı her seferde veriyi baştan çeker.
class OverdueTableView extends StatefulWidget {
  const OverdueTableView({super.key, required this.notifier, required this.onToggle});

  final OverdueApplicationsNotifier notifier;
  final VoidCallback onToggle;

  @override
  State<OverdueTableView> createState() => _OverdueTableViewState();
}

class _OverdueTableViewState extends State<OverdueTableView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.notifier.resetFilters(notify: false, resetDate: false);
      widget.notifier.fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.notifier,
      builder: (context, _) {
        final notifier = widget.notifier;
        return ManagerTableView<PrescriptionItem>(
          columnDefs: _buildOverdueColumnDefs(context),
          rows: notifier.items,
          rowKey: (item) => item.id ?? identityHashCode(item),
          filters: [
            UnappliedViewSwitch(showOverdue: true, onChanged: (_) => widget.onToggle()),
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
          header: const _DelayLegend(),
        );
      },
    );
  }
}

List<TableColumnDef<PrescriptionItem>> _buildOverdueColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  Hospitalization? hosp(PrescriptionItem item) => item.prescription?.hospitalization ?? item.hospitalization;

  return [
    TableColumnDef(
      title: l10n.unappliedPrescription_table_serviceColumn,
      displayValue: (item) => hosp(item)?.physicalService?.name ?? item.physicalService?.name,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_table_patientCodeColumn,
      displayValue: (item) => hosp(item)?.patient?.protocolNo,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_table_patientColumn,
      displayValue: (item) => hosp(item)?.patient?.fullName,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_medicineColumn,
      displayValue: (item) => item.medicine?.name,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_doseColumn,
      displayValue: (item) => item.dosePiece?.formatFractional,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_scheduledTimeColumn,
      displayValue: (item) => item.time?.formattedDateTime,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_applicationTimeColumn,
      displayValue: (item) => item.applicationDate?.formattedDateTime,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_appliedByColumn,
      displayValue: (item) => item.applicationUser?.fullName,
    ),
    TableColumnDef(
      title: l10n.unappliedPrescription_overdueTable_delayColumn,
      displayValue: (item) => _delayLabel(context, item),
      sortValue: (item) => _delay(item)?.inMinutes,
      // G18 kademeleri: < 30 dk nötr · 30 dk – 2 sa turuncu · > 2 sa kırmızı.
      cellBuilder: (item) {
        final label = _delayLabel(context, item);
        if (label == null) return null;
        return MedTableCell.badge(label, tone: delayTone(_delay(item)!));
      },
    ),
  ];
}

/// Planlanan saat ile uygulama zamanı arasındaki fark. Henüz uygulanmamışsa
/// şu ana kadar geçen süre gösterilir.
Duration? _delay(PrescriptionItem item) {
  final scheduled = item.time;
  if (scheduled == null) return null;
  final diff = (item.applicationDate ?? ServerClock.now()).difference(scheduled);
  return diff.isNegative ? null : diff;
}

String? _delayLabel(BuildContext context, PrescriptionItem item) {
  final diff = _delay(item);
  if (diff == null) return null;
  final hours = diff.inHours;
  final minutes = diff.inMinutes.remainder(60);
  return hours > 0
      ? context.l10n.unappliedPrescription_overdueTable_delayHoursMinutes(hours, minutes)
      : context.l10n.unappliedPrescription_overdueTable_delayMinutes(minutes);
}

/// Gecikme kademesi tonu (G18).
MedTone delayTone(Duration d) {
  final m = d.inMinutes;
  if (m < 30) return MedTone.neutral;
  if (m <= 120) return MedTone.warning;
  return MedTone.error;
}

/// Tablonun üstünde kademe açıklaması.
class _DelayLegend extends StatelessWidget {
  const _DelayLegend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 8,
      children: [
        MedStatusPill(label: l10n.unapplied_delayShort, tone: MedTone.neutral),
        MedStatusPill(label: l10n.unapplied_delayMid, tone: MedTone.warning),
        MedStatusPill(label: l10n.unapplied_delayLong, tone: MedTone.error),
      ],
    );
  }
}
