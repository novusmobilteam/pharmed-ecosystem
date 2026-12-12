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

  const MedSegmentedButton({super.key, required this.selectedIndex, required this.onChanged, required this.labels});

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
                            child: Text(
                              labels[index],
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: fontSize,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? MedColors.text : MedColors.text2,
                              ),
                            ),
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
