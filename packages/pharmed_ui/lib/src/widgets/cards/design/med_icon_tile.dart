import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedIconTile
// [SWREQ-UI-ATOM-CARD-001]
// Kart başlığındaki renkli ikon kutusu. Ton → açık zemin + koyu ikon.
// Boyut: large 52 (gezinme kartı), regular 40 (bölüm kartı başlığı).
// Görsel kaynak: Claude Design "03 · Kartlar ve veri" (#498).
// ─────────────────────────────────────────────────────────────────
enum MedIconTileSize { regular, large }

class MedIconTile extends StatelessWidget {
  const MedIconTile({super.key, required this.icon, this.tone = MedTone.neutral, this.size = MedIconTileSize.regular});

  final IconData icon;
  final MedTone tone;
  final MedIconTileSize size;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final (box, radius, iconSize) = switch (size) {
      MedIconTileSize.large => compact ? (40.0, 12.0, 20.0) : (52.0, 14.0, 26.0),
      MedIconTileSize.regular => compact ? (32.0, 9.0, 16.0) : (40.0, 12.0, 20.0),
    };
    final colors = tone == MedTone.neutral
        ? const MedSemanticColors(background: MedColors.surface3, foreground: MedColors.text2)
        : MedSemanticColors.of(tone);
    return Container(
      width: box,
      height: box,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(radius)),
      child: Icon(icon, size: iconSize, color: colors.foreground),
    );
  }
}
