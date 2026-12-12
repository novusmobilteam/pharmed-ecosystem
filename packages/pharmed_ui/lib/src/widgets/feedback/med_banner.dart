import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedBanner
// [SWREQ-UI-FEEDBACK-001]
// Sayfa içi kalıcı uyarı. Ton zemini (açık), ton ikonu, kalın başlık,
// isteğe bağlı açıklama ve eylem (ikincil buton).
// Görsel kaynak: Claude Design "05 · Yapı ve geri bildirim" (#502).
// ─────────────────────────────────────────────────────────────────
class MedBanner extends StatelessWidget {
  const MedBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = MedTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final MedTone tone;

  /// null → tonun varsayılan ikonu.
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final colors = tone == MedTone.neutral
        ? const MedSemanticColors(background: MedColors.surface3, foreground: MedColors.text2)
        : MedSemanticColors.of(tone);

    return Semantics(
      liveRegion: tone == MedTone.error || tone == MedTone.warning,
      child: Container(
        padding: compact ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10) : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(compact ? 10 : 12)),
        child: Row(
          children: [
            Icon(icon ?? medToneIcon(tone), size: compact ? 18 : 26, color: colors.foreground),
            SizedBox(width: compact ? 10 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: compact ? 13 : 16,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      message!,
                      style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 12 : 15, color: MedColors.text2),
                    ),
                  ],
                ],
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(width: compact ? 10 : 16),
              MedButton(
                label: actionLabel!,
                size: MedButtonSize.sm,
                variant: tone == MedTone.error ? MedButtonVariant.ghost : MedButtonVariant.secondary,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
