import 'package:pharmed_client/widgets/hospitalization_panel/patient_detail_header.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/empty_widgets/empty_selection_view.dart';

import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/empty_widgets/no_data_view.dart';
import '../../../widgets/hospitalization_panel/hospitalization_panel.dart';
import '../../../widgets/widgets.dart';

import '../../dashboard/dashboard.dart';
import '../notifier/prescription_notifier.dart';

class PrescriptionScreen extends ConsumerStatefulWidget {
  const PrescriptionScreen({super.key, required this.cabinRouteContext});

  final CabinRouteContext? cabinRouteContext;

  @override
  ConsumerState<PrescriptionScreen> createState() => PrescriptionScreenState();
}

class PrescriptionScreenState extends ConsumerState<PrescriptionScreen> {
  @override
  Widget build(BuildContext context) {
    final menu = widget.cabinRouteContext?.menu;
    final notifier = ref.watch(prescriptionNotifierProvider);

    if (notifier.isError) {
      return Center(child: EmptyStateWidget(variant: EmptyStateVariant.networkError));
    }

    return Column(
      spacing: 16.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenTitle(menu: menu!),

        Expanded(
          child: Row(
            spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 4, child: _LeftPanel(notifier)),
              Expanded(flex: 11, child: _RightPanel(notifier)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeftPanel extends StatelessWidget {
  const _LeftPanel(this.notifier);

  final PrescriptionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return HospitalizationPanel(
      cellBuilder: (hosp) {
        final hospId = hosp.id;
        bool isSelected = notifier.selectedHospitalization?.id == hospId;
        return PatientSelectionCard(
          hospitalization: hosp,
          onTap: () => notifier.selectHospitalization(hosp),
          showChevron: false,
          isSelected: isSelected,
        );
      },
      onTypeChanged: () => notifier.clearSelection(),
    );
  }
}

class _RightPanel extends StatelessWidget {
  const _RightPanel(this.notifier);

  final PrescriptionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Builder(
        builder: (context) {
          if (notifier.isLoading(notifier.fetchOp)) return Center(child: MedLoadingIndicator());
          if (notifier.selectedHospitalization == null) {
            return Center(
              child: EmptySelectionView(
                title: context.l10n.common_noPatientSelectedEmptyTitle,
                description: context.l10n.prescriptionReview_selectionEmptyDescription,
              ),
            );
          }
          if (notifier.items.isEmpty) {
            return Center(
              child: NoDataView(
                title: context.l10n.emptyState_noPrescriptionTitle,
                subtitle: context.l10n.emptyState_noPrescriptionDescription,
                iconData: PhosphorIcons.receiptX(),
              ),
            );
          }

          // C07: hasta kartı · tarih aralığı + durum çipleri · güne göre tablo.
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              spacing: 14,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PatientDetailHeader(hospitalization: notifier.selectedHospitalization, margin: EdgeInsets.zero),
                Expanded(child: _FilteredRxList(items: notifier.items)),
              ],
            ),
          );
        },
      ),
    );
  }
}

enum _RxRange { today, last3, last7, custom }

enum _RxStatusFilter { all, pending, overdue }

class _FilteredRxList extends StatefulWidget {
  const _FilteredRxList({required this.items});

  final List<PrescriptionItem> items;

  @override
  State<_FilteredRxList> createState() => _FilteredRxListState();
}

class _FilteredRxListState extends State<_FilteredRxList> {
  _RxRange _range = _RxRange.last3;
  DateTimeRange? _custom;
  _RxStatusFilter _status = _RxStatusFilter.all;

  bool _inRange(PrescriptionItem i) {
    final t = rxItemWhen(i);
    if (t == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final (from, to) = switch (_range) {
      _RxRange.today => (today, today),
      _RxRange.last3 => (today.subtract(const Duration(days: 2)), today),
      _RxRange.last7 => (today.subtract(const Duration(days: 6)), today),
      _RxRange.custom => (_custom!.start, _custom!.end),
    };
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day).add(const Duration(days: 1));
    return !t.isBefore(start) && t.isBefore(end);
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _custom,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _custom = picked;
      _range = _RxRange.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ranged = widget.items.where(_inRange).toList();
    final pending = ranged.where(rxItemIsPending).length;
    final overdue = ranged.where(rxItemIsOverdue).length;
    final visible = switch (_status) {
      _RxStatusFilter.all => ranged,
      _RxStatusFilter.pending => ranged.where(rxItemIsPending).toList(),
      _RxStatusFilter.overdue => ranged.where(rxItemIsOverdue).toList(),
    };
    final customLabel = _custom == null
        ? l10n.rxReview_customRange
        : '${DateFormat('dd.MM').format(_custom!.start)} – ${DateFormat('dd.MM').format(_custom!.end)}';

    return Column(
      spacing: 14,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            DsSegment(
              selectedIndex: _range == _RxRange.custom ? -1 : _range.index,
              labels: [l10n.rxReview_rangeToday, l10n.rxReview_rangeLast3, l10n.rxReview_rangeLast7],
              onChanged: (i) => setState(() => _range = _RxRange.values[i]),
            ),
            _DateButton(label: customLabel, active: _range == _RxRange.custom, onTap: _pickRange),
            const Spacer(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                DsFilterChip(
                  label: l10n.rxReview_statusAll,
                  count: ranged.length,
                  selected: _status == _RxStatusFilter.all,
                  onTap: () => setState(() => _status = _RxStatusFilter.all),
                ),
                DsFilterChip(
                  label: l10n.rxReview_statusPending,
                  count: pending,
                  selected: _status == _RxStatusFilter.pending,
                  onTap: () => setState(() => _status = _RxStatusFilter.pending),
                ),
                DsFilterChip(
                  label: l10n.rxReview_statusOverdue,
                  count: overdue,
                  selected: _status == _RxStatusFilter.overdue,
                  onTap: () => setState(() => _status = _RxStatusFilter.overdue),
                ),
              ],
            ),
          ],
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: NoDataView(
                    title: l10n.rxReview_filterEmptyTitle,
                    subtitle: l10n.rxReview_filterEmptyHint,
                    iconData: PhosphorIcons.funnel(),
                  ),
                )
              : RxDayTable(key: ValueKey('${_range.name}|$_custom|${_status.name}'), items: visible),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = active ? MedColors.blueText : MedColors.text;
    return Material(
      color: active ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: active ? MedColors.blueText : MedColors.border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(PhosphorIcons.calendarBlank(), size: 18, color: active ? fg : MedColors.blue),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 15, fontWeight: FontWeight.w600, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
