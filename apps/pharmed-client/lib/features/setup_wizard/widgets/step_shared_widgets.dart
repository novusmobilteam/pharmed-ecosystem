// [SWREQ-SETUP-UI-011]
// Adımlar arası ortak header / footer bileşenleri.
// Sınıf: Class A

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// C11 adım başlığı: "ADIM 1 / 5" (mono), büyük başlık, açıklama.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.badge, required this.title, required this.subtitle});

  final String badge;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            badge.toUpperCase(),
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, letterSpacing: 0.6, color: MedColors.text3),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2)),
        ],
      ),
    );
  }
}

/// C11 adım alt çubuğu: çizgiyle ayrılmış, solda "Geri" (ilk adımda pasif),
/// sağda birincil eylem.
class StepFooter extends StatelessWidget {
  const StepFooter({super.key, this.note, this.onBack, this.onNext, this.nextLabel, this.nextIcon});

  final String? note;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String? nextLabel;
  final Widget? nextIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 16),
          Row(
            children: [
              MedButton(
                label: context.l10n.wizard_backButton,
                size: MedButtonSize.lg,
                variant: MedButtonVariant.secondary,
                prefixIcon: Icon(PhosphorIcons.caretLeft()),
                onPressed: onBack,
              ),
              if (note != null) ...[
                const SizedBox(width: 16),
                Expanded(child: Text(note!, style: MedTextStyles.bodySm(color: MedColors.text3))),
              ] else
                const Spacer(),
              const SizedBox(width: 16),
              MedButton(
                  label: nextLabel ?? context.l10n.session_timeout_continueButton,
                  size: MedButtonSize.lg,
                  onPressed: onNext,
                  prefixIcon: nextIcon ?? Icon(PhosphorIcons.caretRight()),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: MedColors.text3,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: MedColors.border2)),
      ],
    );
  }
}
