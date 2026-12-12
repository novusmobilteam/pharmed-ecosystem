import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedCardHeader / MedSectionCard
// [SWREQ-UI-ATOM-CARD-003]
// Bölüm kartı: başlık satırı (ikon kutusu + başlık + sağ öğe) ve serbest
// içerik. Beyaz zemin, ince kenarlık, 16 px köşe (manager 12), hafif gölge.
// Görsel kaynak: Claude Design "03 · Kartlar ve veri" (#498).
// ─────────────────────────────────────────────────────────────────
class MedCardHeader extends StatelessWidget {
  const MedCardHeader({super.key, required this.title, this.icon, this.iconTone = MedTone.neutral, this.trailing});

  final String title;
  final IconData? icon;
  final MedTone iconTone;

  /// Sağ öğe: durum rozeti, buton, sayaç…
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Row(
      children: [
        if (icon != null) ...[MedIconTile(icon: icon!, tone: iconTone), SizedBox(width: compact ? 10 : 14)],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: compact ? 14 : 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text2,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class MedSectionCard extends StatelessWidget {
  const MedSectionCard({
    super.key,
    this.title,
    this.icon,
    this.iconTone = MedTone.neutral,
    this.trailing,
    required this.child,
    this.padding,
  });

  /// null → başlık satırı çizilmez.
  final String? title;
  final IconData? icon;
  final MedTone iconTone;
  final Widget? trailing;
  final Widget child;

  /// null → kiosk 22×24, manager 16.
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Container(
      padding: padding ?? (compact ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 24, vertical: 22)),
      decoration: medCardDecoration(compact: compact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            MedCardHeader(title: title!, icon: icon, iconTone: iconTone, trailing: trailing),
            SizedBox(height: compact ? 12 : 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Kart zemini: beyaz, ince kenarlık, 16 (manager 12) köşe, hafif gölge.
BoxDecoration medCardDecoration({required bool compact}) => BoxDecoration(
  color: MedColors.surface,
  border: Border.all(color: MedColors.border),
  borderRadius: BorderRadius.circular(compact ? 12 : 16),
  boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
);
