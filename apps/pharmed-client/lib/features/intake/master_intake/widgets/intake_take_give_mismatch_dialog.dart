// [SWREQ-CLI-MINTAKE-004] [IEC 62304 §5.5]
// Al-Ver aktif serum avadanlığından alımda, girilen miktar planlanandan
// farklıyken avadanlık itildiğinde gösterilen onay dialogu (#448). Tek
// aksiyon "Alımı Tamamla": alım girilen miktarla kaydedilir, fark backend'de
// tutarsızlık hareketine düşer. 0 girildiyse kalem alınmamış sayılır, kayıt
// atılmaz; aksiyon "Devam Et" (#465). Dialog kapatılamaz — kuyruk onay bekler.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/mixins/mixins.dart';

/// Dialogu açar; kullanıcı "Alımı Tamamla"ya basınca kapanır ve
/// [onComplete] çağrılır.
Future<void> showIntakeTakeGiveMismatchDialog(
  BuildContext context, {
  required TakeGiveMismatch mismatch,
  required String? medicineName,
  required VoidCallback onComplete,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => IntakeTakeGiveMismatchDialog(
      mismatch: mismatch,
      medicineName: medicineName,
      onComplete: () {
        Navigator.of(dialogContext).pop();
        onComplete();
      },
    ),
  );
}

class IntakeTakeGiveMismatchDialog extends StatelessWidget {
  const IntakeTakeGiveMismatchDialog({
    super.key,
    required this.mismatch,
    required this.medicineName,
    required this.onComplete,
  });

  final TakeGiveMismatch mismatch;
  final String? medicineName;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final difference = mismatch.difference;
    final isZero = mismatch.entered == 0;
    final differenceLabel = difference < 0
        ? l10n.cabinExecution_takeGive_shortage(-difference)
        : l10n.cabinExecution_takeGive_excess(difference);

    return PopScope(
      canPop: false,
      child: Dialog(
        child: Container(
          width: 560,
          padding: MedSpacing.insetXl * 2,
          decoration: MedDecoration.panelDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.fill), size: 28, color: MedColors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.cabinExecution_takeGive_mismatchTitle, style: MedTextStyles.titleMd()),
                        if (medicineName case final name? when name.isNotEmpty)
                          Text(name, style: MedTextStyles.bodyMd(color: MedColors.text2)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                isZero ? l10n.cabinExecution_takeGive_zeroMessage : l10n.cabinExecution_takeGive_mismatchMessage,
                style: MedTextStyles.bodyMd(color: MedColors.text2),
              ),
              const SizedBox(height: 16),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: _QuantityBox(
                      label: l10n.cabinExecution_takeGive_plannedLabel,
                      value: '${mismatch.expected}',
                      color: MedColors.text,
                      background: MedColors.surface2,
                    ),
                  ),
                  Expanded(
                    child: _QuantityBox(
                      label: l10n.cabinExecution_takeGive_enteredLabel,
                      value: '${mismatch.entered}',
                      color: MedColors.red,
                      background: MedColors.redLight,
                    ),
                  ),
                ],
              ),
              if (!mismatch.hasEntry) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.cabinExecution_takeGive_noEntryNote,
                  style: MedTextStyles.bodyMd(color: MedColors.red).copyWith(fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: MedSpacing.insetMd,
                decoration: BoxDecoration(color: MedColors.redLight, borderRadius: MedRadius.mdAll),
                child: Text(
                  differenceLabel,
                  textAlign: TextAlign.center,
                  style: MedTextStyles.titleSm(color: MedColors.red),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: MedButton(
                  label: isZero ? l10n.cabinExecution_takeGive_continueButton : l10n.cabinExecution_takeGive_completeButton,
                  variant: MedButtonVariant.primary,
                  suffixIcon: Icon(PhosphorIcons.check()),
                  onPressed: onComplete,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantityBox extends StatelessWidget {
  const _QuantityBox({required this.label, required this.value, required this.color, required this.background});

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: MedSpacing.insetLg,
      decoration: BoxDecoration(color: background, borderRadius: MedRadius.mdAll),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: MedTextStyles.bodySm(color: MedColors.text2), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(value, style: MedTextStyles.numericXl(color: color)),
        ],
      ),
    );
  }
}
