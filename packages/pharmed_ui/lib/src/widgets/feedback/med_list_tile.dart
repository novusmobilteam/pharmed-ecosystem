import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedListTile
// [SWREQ-UI-FEEDBACK-005]
// Seçilebilir liste satırı (hasta, kalem…). Kiosk en az 72 px, manager 48.
// Solda avatar/baş harf, başlık + mono alt satır, sağda öğe ve ok.
// Seçiliyken açık mavi zemin + 1.5 px mavi kenar.
// Görsel kaynak: Claude Design "05 · Yapı ve geri bildirim" (#502).
// ─────────────────────────────────────────────────────────────────
class MedListTile extends StatelessWidget {
  const MedListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.initials,
    this.trailing,
    this.selected = false,
    this.showChevron = true,
    this.onTap,
  });

  final String title;

  /// Mono alt satır (protokol no · oda).
  final String? subtitle;

  /// Özel sol öğe. null ve [initials] verilmişse baş harf dairesi çizilir.
  final Widget? leading;
  final String? initials;
  final Widget? trailing;
  final bool selected;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final avatar = compact ? 32.0 : 44.0;
    Widget? lead = leading;
    if (lead == null && initials != null) {
      lead = Container(
        width: avatar,
        height: avatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: selected ? MedColors.surface : MedColors.surface3, shape: BoxShape.circle),
        child: Text(
          initials!,
          style: TextStyle(
            fontFamily: MedFonts.title,
            fontSize: compact ? 12 : 15,
            fontWeight: FontWeight.w600,
            color: MedColors.text2,
          ),
        ),
      );
    }

    final tile = AnimatedContainer(
      duration: MedMotion.fast,
      constraints: BoxConstraints(minHeight: compact ? 48 : 72),
      padding: EdgeInsets.only(left: compact ? 10 : 14, right: compact ? 10 : 16),
      decoration: BoxDecoration(
        color: selected ? MedColors.blueLight : MedColors.surface,
        border: Border.all(color: selected ? MedColors.blueText : MedColors.border, width: selected ? 1.5 : 1),
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
      ),
      child: Row(
        children: [
          if (lead != null) ...[lead, SizedBox(width: compact ? 10 : 16)],
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: compact ? 6 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: compact ? 13.5 : 17,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: MedFonts.mono, fontSize: compact ? 11 : 13, color: MedColors.text3),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (showChevron && onTap != null) ...[
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: compact ? 18 : 22, color: MedColors.text3),
          ],
        ],
      ),
    );

    if (onTap == null) return tile;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: tile),
    );
  }
}
