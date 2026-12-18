import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum BannerTone {
  error, // kırmızı
  warning, // amber
  info, // mavi
  success; // yeşil

  /// Renk kaynağı artık tek: MedSemanticColors. Eşleme burada değil orada.
  (Color bg, Color fg) get colors {
    final c = MedSemanticColors.of(_tone);
    return (c.background, c.foreground);
  }

  MedTone get _tone => switch (this) {
    BannerTone.error => MedTone.error,
    BannerTone.warning => MedTone.warning,
    BannerTone.info => MedTone.info,
    BannerTone.success => MedTone.success,
  };
}

/// Tüm kabin işlem dialog'larında ortak banner kabuğu.
/// - [title] opsiyonel: verilirse iki satırlı (başlık + mesaj), yoksa tek satır.
/// - [epcs] opsiyonel: verilirse altında etiket listesi gösterilir (MedChip fullWidth).
class OperationBanner extends StatelessWidget {
  const OperationBanner({
    super.key,
    required this.tone,
    required this.icon,
    required this.message,
    this.title,
    this.epcs,
    this.child,
    this.blocking,
  });

  /// true → sağ üstte "● Engeller", false → "Engellemez", null → etiket yok (B04/B05).
  final bool? blocking;

  final BannerTone tone;
  final IconData icon;
  final String message;
  final String? title;
  final Set<String>? epcs;
  final Widget? child;

  // Claude Design B04/B05: açık zeminli bant — ikon, başlık + mesaj, sağda
  // engelleme etiketi; etiket listesi bandın içinde beyaz satırlar.
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tone.colors;
    final l10n = context.l10n;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (title != null)
                            Text(
                              title!,
                              style: const TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: MedColors.text,
                              ),
                            ),
                          Text(
                            message,
                            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
                          ),
                        ],
                      ),
                    ),
                    if (blocking case final isBlocking?) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isBlocking ? Colors.transparent : MedColors.surface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 5,
                          children: [
                            if (isBlocking)
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(color: MedColors.red, shape: BoxShape.circle),
                              ),
                            Text(
                              isBlocking ? l10n.operationBanner_blocking : l10n.operationBanner_nonBlocking,
                              style: TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isBlocking ? MedColors.red : MedColors.text2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (epcs != null && epcs!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final epc in epcs!)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        formatEpc(epc),
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text2),
                      ),
                    ),
                ],
                if (child != null) ...[const SizedBox(height: 8), child!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
