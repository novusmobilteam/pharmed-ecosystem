import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedToast
// [SWREQ-UI-FEEDBACK-002]
// Kısa süreli geri bildirim: koyu zemin, tonlu ikon, beyaz metin, isteğe bağlı
// eylem ("Geri al", "Tekrar dene"). Ekranın altında ~4 sn görünür;
// gösterim MessageUtils.showSnackbar üzerinden yapılır.
// Görsel kaynak: Claude Design "05 · Yapı ve geri bildirim" (#502).
// ─────────────────────────────────────────────────────────────────
class MedToast extends StatelessWidget {
  const MedToast({super.key, required this.message, this.tone = MedTone.info, this.actionLabel, this.onAction});

  final String message;
  final MedTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Koyu zemin üstünde okunabilir ikon renkleri.
  static Color iconColor(MedTone tone) => switch (tone) {
    MedTone.success => const Color(0xFF2BB886),
    MedTone.warning => MedColors.amber,
    MedTone.error => const Color(0xFFF08A8F),
    MedTone.info => MedColors.toastAction,
    MedTone.neutral => const Color(0xFFB3BFCD),
  };

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: BoxConstraints(minHeight: compact ? 44 : 56, maxWidth: 640),
        padding: EdgeInsets.only(left: compact ? 14 : 18, right: actionLabel != null ? 8 : (compact ? 14 : 18)),
        decoration: BoxDecoration(
          color: MedColors.toastBg,
          borderRadius: BorderRadius.circular(12),
          boxShadow: MedShadows.lg,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(medToneIcon(tone), size: compact ? 18 : 22, color: iconColor(tone)),
            SizedBox(width: compact ? 10 : 14),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: compact ? 13 : 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(width: compact ? 6 : 14),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: MedColors.toastAction,
                  minimumSize: Size(0, compact ? 34 : 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  textStyle: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 15, fontWeight: FontWeight.w600),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
