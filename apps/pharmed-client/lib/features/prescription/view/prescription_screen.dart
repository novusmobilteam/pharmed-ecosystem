import 'package:pharmed_client/widgets/hospitalization_panel/patient_detail_header.dart';
import 'package:flutter/material.dart';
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
            spacing: 12.0,
            children: [
              Expanded(flex: 2, child: _LeftPanel(notifier)),
              Expanded(flex: 7, child: _RightPanel(notifier)),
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
          if (notifier.selectedHospitalization != null && notifier.items.isEmpty) {
            return Center(
              child: NoDataView(
                title: context.l10n.emptyState_noPrescriptionTitle,
                subtitle: context.l10n.emptyState_noPrescriptionDescription,
                iconData: PhosphorIcons.receiptX(),
              ),
            );
          }

          return Column(
            spacing: 4.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PatientDetailHeader(hospitalization: notifier.selectedHospitalization),

              // C07: tarih aralığı + durum çipleri, altında güne göre gruplar.
              Expanded(child: _FilteredRxList(items: notifier.items)),
            ],
          );
        },
      ),
    );
  }
}

enum _RxRange { all, today, last3, last7 }

enum _RxStatusFilter { all, pending, overdue }

/// Bekleyen = henüz uygulanmamış/kapanmamış kalem (hareketi yok ya da onay,
/// alım, dolum, ikmal bekliyor). Gecikmiş = bekleyen ve saati geçmiş.
bool _isPending(PrescriptionItem i) => switch (i.status) {
  null ||
  PrescriptionMovementType.pendingApproval ||
  PrescriptionMovementType.purchasePending ||
  PrescriptionMovementType.filledWaiting ||
  PrescriptionMovementType.shortageReported ||
  PrescriptionMovementType.replenishmentPending => true,
  _ => false,
};

class _FilteredRxList extends StatefulWidget {
  const _FilteredRxList({required this.items});

  final List<PrescriptionItem> items;

  @override
  State<_FilteredRxList> createState() => _FilteredRxListState();
}

class _FilteredRxListState extends State<_FilteredRxList> {
  _RxRange _range = _RxRange.all;
  _RxStatusFilter _status = _RxStatusFilter.all;

  DateTime? _when(PrescriptionItem i) => i.time ?? i.prescription?.prescriptionDate ?? i.prescriptionDate;

  bool _inRange(PrescriptionItem i) {
    if (_range == _RxRange.all) return true;
    final t = _when(i);
    if (t == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = switch (_range) {
      _RxRange.today => today,
      _RxRange.last3 => today.subtract(const Duration(days: 2)),
      _RxRange.last7 => today.subtract(const Duration(days: 6)),
      _RxRange.all => today,
    };
    return !t.isBefore(from) && t.isBefore(today.add(const Duration(days: 1)));
  }

  bool _overdue(PrescriptionItem i) => _isPending(i) && (i.time?.isBefore(DateTime.now()) ?? false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ranged = widget.items.where(_inRange).toList();
    final pending = ranged.where(_isPending).length;
    final overdue = ranged.where(_overdue).length;
    final visible = switch (_status) {
      _RxStatusFilter.all => ranged,
      _RxStatusFilter.pending => ranged.where(_isPending).toList(),
      _RxStatusFilter.overdue => ranged.where(_overdue).toList(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
          child: Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              MedSegmentedButton(
                selectedIndex: _range.index,
                labels: [
                  l10n.rxReview_rangeAll,
                  l10n.rxReview_rangeToday,
                  l10n.rxReview_rangeLast3,
                  l10n.rxReview_rangeLast7,
                ],
                onChanged: (i) => setState(() => _range = _RxRange.values[i]),
              ),
              MedSegmentedButton(
                selectedIndex: _status.index,
                labels: [l10n.rxReview_statusAll, l10n.rxReview_statusPending, l10n.rxReview_statusOverdue],
                counts: [ranged.length, pending, overdue],
                onChanged: (i) => setState(() => _status = _RxStatusFilter.values[i]),
              ),
            ],
          ),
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
              : Padding(
                  padding: MedSpacing.insetMd,
                  child: RxCarousel(
                    key: ValueKey('${_range.name}|${_status.name}'),
                    items: visible,
                    groupBy: RxGroupBy.day,
                  ),
                ),
        ),
      ],
    );
  }
}
