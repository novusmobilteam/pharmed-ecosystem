import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/empty_widgets/no_data_view.dart';
import '../../../widgets/empty_widgets/empty_selection_view.dart';
import '../../../widgets/hospitalization_panel/hospitalization_panel.dart';
import '../../../widgets/hospitalization_panel/patient_detail_header.dart';
import '../../../widgets/widgets.dart';

import '../../dashboard/dashboard.dart';
import '../unapplied_prescription.dart';

class UnappliedPrescriptionScreen extends ConsumerStatefulWidget {
  const UnappliedPrescriptionScreen({super.key, this.cabinRouteContext});

  final CabinRouteContext? cabinRouteContext;

  @override
  ConsumerState<UnappliedPrescriptionScreen> createState() => UnappliedPrescriptionScreenState();
}

class UnappliedPrescriptionScreenState extends ConsumerState<UnappliedPrescriptionScreen> {
  @override
  Widget build(BuildContext context) {
    final menu = widget.cabinRouteContext?.menu;
    final notifier = ref.watch(unappliedPrescriptionNotifierProvider);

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

  final UnappliedPrescriptionNotifier notifier;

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

  final UnappliedPrescriptionNotifier notifier;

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
                description: context.l10n.unappliedPrescription_selectionEmptyDescription,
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

          // C07 ile aynı gösterim: hasta kartı ve güne göre gruplanmış kalem tablosu.
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              spacing: 14,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PatientDetailHeader(hospitalization: notifier.selectedHospitalization, margin: EdgeInsets.zero),
                Expanded(child: RxDayTable(items: notifier.items)),
              ],
            ),
          );
        },
      ),
    );
  }
}
