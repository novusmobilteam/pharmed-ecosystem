import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedSegmentedButton (tasarımdaki MedSegmentedControl)
// [SWREQ-UI-ATOM-SEG-001]
// Sekme / filtre seçimi. surface3 kanal, seçili parça beyaz + hafif gölge.
// Kiosk 44 px parça (kanal 52), manager 28 px (kanal 34).
// Görsel kaynak: Claude Design "04 · Form elemanları" (#500).
// ─────────────────────────────────────────────────────────────────
class MedSegmentedButton extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onChanged;
  final List<String> labels;

  /// Etiketlerin yanında gösterilecek sayaçlar (tür sekmeleri, ör. "Dolum 80").
  /// Uzunluğu [labels] ile aynı olmalı; null öğe sayaçsız sekmedir.
  final List<int?>? counts;

  const MedSegmentedButton({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    required this.labels,
    this.counts,
  }) : assert(counts == null || counts.length == labels.length);

  Widget _segmentLabel(int index, {required bool selected, required double fontSize, required bool compact}) {
    final label = Text(
      labels[index],
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: MedFonts.sans,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: selected ? MedColors.text : MedColors.text2,
      ),
    );
    final count = counts?[index];
    if (count == null) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: label),
        SizedBox(width: compact ? 6 : 8),
        Text(
          '$count',
          style: TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: compact ? 11.5 : 13,
            color: selected ? MedColors.blueText : MedColors.text3,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final pad = compact ? 3.0 : 4.0;
    final segH = compact ? 28.0 : 44.0;
    final fontSize = compact ? 13.0 : 15.0;

    return Container(
      height: segH + pad * 2,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(compact ? 9 : 12)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Genişliği sınırsız bir yerde (araç çubuğu satırı) parçalar içeriğe göre boyutlanır.
          if (!constraints.hasBoundedWidth) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(labels.length, (index) {
                final bool isSelected = selectedIndex == index;
                return Semantics(
                  button: true,
                  selected: isSelected,
                  child: GestureDetector(
                    onTap: () => onChanged(index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: MedMotion.medium,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
                      decoration: BoxDecoration(
                        color: isSelected ? MedColors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(compact ? 6 : 9),
                        boxShadow: isSelected
                            ? const [BoxShadow(color: Color(0x1F1E325A), blurRadius: 3, offset: Offset(0, 1))]
                            : null,
                      ),
                      child: _segmentLabel(index, selected: isSelected, fontSize: fontSize, compact: compact),
                    ),
                  ),
                );
              }),
            );
          }
          final double itemWidth = constraints.maxWidth / labels.length;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: MedMotion.medium,
                curve: MedMotion.standard,
                left: selectedIndex * itemWidth,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: MedColors.surface,
                    borderRadius: BorderRadius.circular(compact ? 6 : 9),
                    boxShadow: const [BoxShadow(color: Color(0x1F1E325A), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                ),
              ),
              Row(
                children: List.generate(labels.length, (index) {
                  final bool isSelected = selectedIndex == index;
                  return SizedBox(
                    width: itemWidth,
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      child: GestureDetector(
                        onTap: () => onChanged(index),
                        behavior: HitTestBehavior.opaque,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _segmentLabel(index, selected: isSelected, fontSize: fontSize, compact: compact),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
