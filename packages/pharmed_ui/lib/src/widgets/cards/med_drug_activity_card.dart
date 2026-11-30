import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

class MedDrugActivityCard extends StatelessWidget {
  const MedDrugActivityCard({super.key, required this.movement, this.maskPatient = false});

  final PrescriptionItemMovement movement;

  /// true ise hasta adı maskelenir.
  final bool maskPatient;

  String _doseText(BuildContext context) {
    // Hareket miktarı backend'in ham değeri — ölçü birimli ilaçta ml (#301).
    final medicine = movement.prescriptionItem?.medicine;
    if (medicine != null) return medicine.dispensedQuantityLabel(movement.quantity);
    return '${movement.quantity?.formatFractional ?? '-'} ${context.l10n.common_defaultUnitFallback}';
  }

  String get _medicine => movement.prescriptionItem?.medicine?.name ?? '-';
  String get _performedBy => movement.actorName ?? '-';
  String get _dateTime => movement.createdAt?.formattedDateTime ?? '-';
  PrescriptionMovementType get _type => movement.type;

  String get _patient {
    final name = movement.prescriptionItem?.prescription?.hospitalization?.patient?.fullName;
    return maskPatient ? name.maskedPersonName() : (name ?? '-');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: MedSpacing.md, right: MedSpacing.md, left: MedSpacing.md),
      padding: MedSpacing.insetXl,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: MedRadius.mdAll,
        border: Border.all(color: MedColors.border.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // İkon + ilaç adı + doz
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MedRectangleIconButton(
                color: _type.foregroundColor,
                iconColor: _type.backgroundColor,
                iconData: _type.icon,
                borderColor: Colors.transparent,
                dimWhenDisabled: false,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_medicine, style: MedTextStyles.titleSm(), maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              Text(
                _doseText(context),
                style: MedTextStyles.monoSm(color: MedColors.text2, weight: FontWeight.w600),
              ),
            ],
          ),

          // Ayraç
          const SizedBox(height: 12),
          const Divider(height: 1, color: MedColors.border2),
          const SizedBox(height: 12),

          MedInfoRow(label: context.l10n.assignment_patientLabel, value: _patient),
          const SizedBox(height: 6),
          MedInfoRow(label: context.l10n.movement_performedBy, value: _performedBy),
          const SizedBox(height: 6),
          MedInfoRow(label: context.l10n.dashboard_drugActivityDateTimeLabel, value: _dateTime),
          const SizedBox(height: 12),

          // Hareket tipi chip'i — eylem etiketiyle
          MedRxMovementChip(status: _type, useActionLabel: true),
        ],
      ),
    );
  }
}
