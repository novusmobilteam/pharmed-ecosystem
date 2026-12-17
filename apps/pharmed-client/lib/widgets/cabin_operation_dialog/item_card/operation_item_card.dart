// item_card/operation_item_card.dart
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Tüm kabin işlem dialog'larında ortak item kartı kabuğu.
/// - [leading]: solda opsiyonel (checkbox gibi)
/// - [trailing]: sağda opsiyonel (durum rozeti gibi)
/// - [footer]: altta opsiyonel (eksik bildir butonu gibi)
/// - [showEpc]: rfidTag varsa EPC satırı gösterir
class OperationItemCard extends StatelessWidget {
  const OperationItemCard({
    super.key,
    required this.item,
    required this.bg,
    required this.border,
    required this.textColor,
    required this.mutedColor,
    this.leading,
    this.trailing,
    this.footer,
    this.showEpc = true,
  });

  final PrescriptionItem item;
  final Color bg;
  final Color border;
  final Color textColor;
  final Color mutedColor;
  final Widget? leading;
  final Widget? trailing;
  final Widget? footer;
  final bool showEpc;

  // B03: sıkı satır kart — ad, altında saat · barkod; sağda durum.
  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (item.time != null) item.time!.shortRelativeLabelOf(context),
      if (item.medicine?.barcode case final barcode? when barcode.isNotEmpty) barcode,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: MedSpacing.md)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.medicine?.name ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(subtitle, style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: mutedColor)),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          if (showEpc && item.rfidTag != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(PhosphorIcons.tag(), size: 12, color: mutedColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(formatEpc(item.rfidTag!), style: MedTextStyles.monoXs(color: mutedColor)),
                ),
              ],
            ),
          ],
          if (footer != null) ...[const SizedBox(height: 8), footer!],
        ],
      ),
    );
  }
}

/// Item kartı renk paleti. Artık MedSemanticColors'tan türetilir —
/// base renkler tek kaynaktan, alpha'lar (border 0.3 / muted 0.8) burada.
class ItemCardColors {
  const ItemCardColors({required this.bg, required this.border, required this.text, required this.muted});
  final Color bg;
  final Color border;
  final Color text;
  final Color muted;

  /// Semantic tondan palet türet — border 0.3, muted 0.8 alpha (eski değerler).
  factory ItemCardColors.fromTone(MedTone tone) {
    final c = MedSemanticColors.of(tone);
    return ItemCardColors(
      bg: c.background,
      border: c.border(alpha: 0.3),
      text: c.foreground,
      muted: c.muted(alpha: 0.8),
    );
  }

  static ItemCardColors green = ItemCardColors.fromTone(MedTone.success);
  static ItemCardColors blue = ItemCardColors.fromTone(MedTone.info);
  static ItemCardColors amber = ItemCardColors.fromTone(MedTone.warning);
  static ItemCardColors red = ItemCardColors.fromTone(MedTone.error);

  /// Nötr — item kartında zemin `bg` (sayfa arkaplanı), metin koyu.
  /// MedSemanticColors.neutral surface3/text3 verdiği için bunu elle
  /// tutuyoruz (item kartının nötr hali farklı: bg=sayfa, text=koyu).
  static ItemCardColors neutral = ItemCardColors(
    bg: MedColors.surface,
    border: MedColors.border,
    text: MedColors.text,
    muted: MedColors.text3,
  );

  static ItemCardColors mutedNeutral = ItemCardColors(
    bg: MedColors.surface2,
    border: MedColors.border,
    text: MedColors.text3,
    muted: MedColors.text3,
  );
}
