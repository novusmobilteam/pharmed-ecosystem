import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedAlertDialog
// [SWREQ-UI-FEEDBACK-003]
// Onay / uyarı / bilgi dialogu: solda tonlu ikon kutusu, başlık (Sora) ve
// açıklama; altta sağa hizalı en fazla iki eylem (ana eylem sağda).
// Kiosk 560 px, manager 440 px genişlik. Karartma zemini MedColors.scrim.
// MessageUtils.showConfirmDialog ve mesaj dialogları bunu kullanır.
// Görsel kaynak: Claude Design "05 · Yapı ve geri bildirim" (#502).
// ─────────────────────────────────────────────────────────────────
class MedAlertDialog extends StatelessWidget {
  const MedAlertDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.onConfirm,
    this.message,
    this.icon,
    this.tone = MedTone.info,
    this.iconColor,
    this.iconBackground,
    this.confirmVariant = MedButtonVariant.primary,
    this.cancelLabel,
    this.onCancel,
    this.content,
    this.confirmIcon,
    this.cancelEnabled = true,
    this.isConfirmLoading = false,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final MedTone tone;

  /// Ton yerine serbest ikon renkleri (eski `color` parametresi için).
  final Color? iconColor;
  final Color? iconBackground;
  final String confirmLabel;
  final MedButtonVariant confirmVariant;
  /// null → ana eylem pasif (örn. kontrol sürerken).
  final VoidCallback? onConfirm;

  /// Ana eylem butonunun solundaki ikon (M09: "Durdur", "Sonraki Çekmeceye Geç").
  final Widget? confirmIcon;

  /// false → iptal butonu pasif (örn. dialog kapatılamaz durumdayken).
  final bool cancelEnabled;

  final bool isConfirmLoading;

  /// null → tek eylemli dialog.
  final String? cancelLabel;
  final VoidCallback? onCancel;

  /// Açıklamanın altına ek içerik (liste, alan…).
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final colors = tone == MedTone.neutral
        ? const MedSemanticColors(background: MedColors.surface3, foreground: MedColors.text2)
        : MedSemanticColors.of(tone);
    final tileBox = compact ? 40.0 : 52.0;

    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: compact ? 440 : 560,
        padding: EdgeInsets.all(compact ? 20 : 28),
        decoration: BoxDecoration(
          color: MedColors.surface,
          border: Border.all(color: MedColors.border),
          borderRadius: BorderRadius.circular(compact ? 14 : 20),
          boxShadow: MedShadows.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: tileBox,
                  height: tileBox,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBackground ?? colors.background,
                    borderRadius: BorderRadius.circular(compact ? 12 : 14),
                  ),
                  child: Icon(icon ?? medToneIcon(tone), size: compact ? 20 : 26, color: iconColor ?? colors.foreground),
                ),
                SizedBox(width: compact ? 14 : 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: MedFonts.title,
                          fontSize: compact ? 17 : 22,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      if (message != null && message!.isNotEmpty) ...[
                        SizedBox(height: compact ? 6 : 8),
                        Text(
                          message!,
                          style: TextStyle(
                            fontFamily: MedFonts.sans,
                            fontSize: compact ? 13.5 : 16,
                            height: 1.5,
                            color: MedColors.text2,
                          ),
                        ),
                      ],
                      if (content != null) ...[SizedBox(height: compact ? 10 : 14), content!],
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 18 : 24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 8,
              children: [
                if (cancelLabel != null)
                  MedButton(
                    label: cancelLabel!,
                    // M09: ikincil eylem gri, kenarlıklı.
                    variant: MedButtonVariant.secondary,
                    onPressed: !cancelEnabled ? null : (onCancel ?? () => Navigator.of(context).pop()),
                  ),
                MedButton(
                  label: confirmLabel,
                  variant: confirmVariant,
                  prefixIcon: confirmIcon,
                  isLoading: isConfirmLoading,
                  onPressed: onConfirm,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
