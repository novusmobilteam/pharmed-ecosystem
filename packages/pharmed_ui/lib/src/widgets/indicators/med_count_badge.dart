import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedCountBadge
// [SWREQ-UI-ATOM-STATUS-002]
// Okunmamış / bekleyen sayısı rozeti (app bar uyarıları, menü öğeleri).
// Kırmızı zemin, beyaz mono rakam, en az 24×24 (manager 18×18).
// 99'dan büyük sayılar "99+" gösterilir. 0 ise hiçbir şey çizilmez.
// Görsel kaynak: Claude Design "02" (#496).
// ─────────────────────────────────────────────────────────────────
class MedCountBadge extends StatelessWidget {
  const MedCountBadge({super.key, required this.count, this.tone = MedTone.error, this.semanticLabel});

  final int count;

  /// error → kırmızı (varsayılan), info → mavi, warning → amber (koyu metin).
  final MedTone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final compact = MedDensity.of(context).isCompact;
    final h = compact ? 18.0 : 24.0;
    final (bg, fg) = switch (tone) {
      MedTone.info => (MedColors.blue, Colors.white),
      MedTone.warning => (MedColors.amber, MedColors.text),
      MedTone.success => (MedColors.green, Colors.white),
      MedTone.neutral => (MedColors.text3, Colors.white),
      MedTone.error => (MedColors.red, Colors.white),
    };
    final text = count > 99 ? '99+' : '$count';
    return Semantics(
      label: semanticLabel ?? text,
      child: Container(
        constraints: BoxConstraints(minWidth: h),
        height: h,
        padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(h / 2)),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: compact ? 11 : 13,
            fontWeight: FontWeight.w500,
            color: fg,
            height: 1,
          ),
        ),
      ),
    );
  }
}
