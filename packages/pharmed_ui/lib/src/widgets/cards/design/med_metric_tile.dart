import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedMetricTile / MedRangeBar
// [SWREQ-UI-ATOM-CARD-005]
// Sensör ve stok değerleri. Aralık dışına çıkan değer kenar rengi, sayı
// rengi VE uyarı ikonuyla birlikte işaretlenir (yalnızca renge dayanılmaz).
// Durumlar: normal (aralıkta) · warning (sınıra yakın) · critical
// (aralık dışı) · noData (sensör okunamadı; değer "—").
// Görsel kaynak: Claude Design "03 · Kartlar ve veri" (#498).
// ─────────────────────────────────────────────────────────────────
enum MedMetricState { normal, warning, critical, noData }

class MedMetricTile extends StatelessWidget {
  const MedMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.caption,
    this.icon,
    this.state = MedMetricState.normal,
  });

  final String label;

  /// Gösterilecek değer. noData'da yok sayılır ve "—" yazılır.
  final String value;
  final String? unit;

  /// Alt satır (aralık, şarj yüzdesi, "Sensör okunamadı").
  final String? caption;
  final IconData? icon;
  final MedMetricState state;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final (border, valueColor, alertIcon) = switch (state) {
      MedMetricState.normal || MedMetricState.noData => (MedColors.border2, MedColors.text, null),
      MedMetricState.warning => (MedColors.amber, MedColors.amberText, Icons.warning_amber_rounded),
      MedMetricState.critical => (MedColors.red, MedColors.redText, Icons.error_outline_rounded),
    };
    final shown = state == MedMetricState.noData ? '—' : value;

    return Semantics(
      label: '$label $shown ${unit ?? ''} ${caption ?? ''}',
      excludeSemantics: true,
      child: Container(
        padding: compact ? const EdgeInsets.all(12) : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: MedColors.surface2,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(compact ? 10 : 12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[Icon(icon, size: compact ? 14 : 16, color: MedColors.text3), const SizedBox(width: 6)],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: compact ? 12 : 14,
                      fontWeight: FontWeight.w500,
                      color: MedColors.text3,
                    ),
                  ),
                ),
                if (alertIcon != null) Icon(alertIcon, size: compact ? 14 : 18, color: valueColor),
              ],
            ),
            SizedBox(height: compact ? 6 : 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  shown,
                  style: TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: compact ? 22 : 30,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: valueColor,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    unit!,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: compact ? 13 : 16,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text3,
                    ),
                  ),
                ],
              ],
            ),
            if (caption != null) ...[
              SizedBox(height: compact ? 4 : 6),
              Text(caption!, style: TextStyle(fontFamily: MedFonts.mono, fontSize: compact ? 11 : 12, color: MedColors.text3)),
            ],
          ],
        ),
      ),
    );
  }
}

/// İnce oran çubuğu (doluluk, şarj). [value] 0..1 arasına sıkıştırılır.
class MedRangeBar extends StatelessWidget {
  const MedRangeBar({super.key, required this.value, this.tone = MedTone.success, this.height = 6});

  final double value;
  final MedTone tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final fill = switch (tone) {
      MedTone.success => MedColors.green,
      MedTone.warning => MedColors.amber,
      MedTone.error => MedColors.red,
      MedTone.info => MedColors.blue,
      MedTone.neutral => MedColors.text4,
    };
    return Semantics(
      value: '%${(v * 100).round()}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: MedColors.track)),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: v,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(height / 2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
