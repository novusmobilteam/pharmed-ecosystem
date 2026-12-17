import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/master_intake_selection_notifier.dart';
import '../view/master_intake_view.dart';
import '../../../../widgets/patient_operation_item_card.dart';

class IntakeOrderlessItemCard extends StatelessWidget {
  const IntakeOrderlessItemCard({super.key, required this.notifier, required this.item});

  final MasterIntakeSelectionNotifier notifier;
  final IntakeItem item;

  @override
  Widget build(BuildContext context) {
    final bool isSelected = notifier.isSelected(item.id);
    final bool hasNoStock = item.hasNoStock || notifier.isStockInsufficient(item.id);
    final bool isRedirected = item.isRedirected;
    final witnessContext = notifier.witnessContextOf(item);
    final needsWitness = notifier.needsWitness(item);
    final missingWitness = needsWitness && witnessContext.witness == null;
    final canInteract = !hasNoStock && !missingWitness && !isRedirected;

    final l10n = context.l10n;
    final subtitle = [
      item.medicine?.barcode,
      if (item.medicine?.dailyMax != null) l10n.intake_label_dailyMax('${item.medicine?.dailyMax}'),
      item.medicine?.collectNote,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    final Widget? status = isRedirected
        ? OperationStatusStrip(
            icon: PhosphorIcons.lockSimple(),
            text: item.lastMovement?.type.label(context) ?? l10n.intake_hint_redirected,
            tone: MedTone.neutral,
          )
        : hasNoStock
        ? OperationStatusStrip(
            icon: PhosphorIcons.xCircle(),
            text: item.hasNoStock ? l10n.intake_hint_noStock : l10n.intake_hint_insufficientStock,
            tone: MedTone.error,
          )
        : missingWitness
        ? OperationStatusStrip(
            icon: PhosphorIcons.warning(),
            text: l10n.intake_hint_witnessRequired,
            tone: MedTone.warning,
            action: MedButton(
              label: l10n.intake_action_enterWitness,
              prefixIcon: Icon(PhosphorIcons.user(), size: 16),
              variant: MedButtonVariant.secondary,
              size: MedButtonSize.sm,
              onPressed: () => openIntakeWitnessDialog(context, notifier, item),
            ),
          )
        : witnessContext.witness != null
        ? OperationStatusStrip(
            icon: PhosphorIcons.checkCircle(),
            text: l10n.intake_label_witnessName(witnessContext.witness!.fullName),
            tone: MedTone.success,
          )
        : null;

    return PatientOperationItemCard(
      title: item.medicine?.name ?? '',
      isSelected: isSelected,
      isEnabled: canInteract,
      onToggle: () => notifier.selectItem(item.id),
      subtitle: subtitle,
      status: status,
      trailing: canInteract
          ? SizedBox(
              width: 160,
              child: MedDoseStepper(
                type: DoseStepperType.compact,
                value: item.dosePiece ?? 0,
                min: notifier.doseBoundsFor(item.id).min,
                max: notifier.doseBoundsFor(item.id).max,
                onChanged: (v) => notifier.updateDose(item.id, v),
                unit: item.medicine?.prescriptionUnitLocalized(context) ?? '',
              ),
            )
          : null,
    );
  }
}
