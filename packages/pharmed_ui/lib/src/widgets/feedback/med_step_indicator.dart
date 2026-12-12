import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedStepIndicator
// [SWREQ-UI-FEEDBACK-004]
// Sihirbaz adımları: tamamlanan (yeşil + tik), aktif (mavi + halka),
// bekleyen (kenarlı, numara). Adımlar arası çizgi tamamlananlarda yeşil.
// Görsel kaynak: Claude Design "05 · Yapı ve geri bildirim" (#502).
// ─────────────────────────────────────────────────────────────────
class MedStepIndicator extends StatelessWidget {
  const MedStepIndicator({super.key, required this.steps, required this.currentIndex});

  final List<String> steps;

  /// Aktif adım (0 tabanlı). Öncekiler tamamlanmış sayılır.
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final dot = compact ? 28.0 : 36.0;
    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      final done = i < currentIndex;
      final active = i == currentIndex;
      if (i > 0) {
        children.add(
          Padding(
            padding: EdgeInsets.only(top: dot / 2 - 1.5),
            child: Container(
              width: compact ? 40 : 56,
              height: 3,
              decoration: BoxDecoration(
                color: i <= currentIndex ? MedColors.green : MedColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }
      children.add(
        Semantics(
          label: '${i + 1}. ${steps[i]}',
          selected: active,
          child: SizedBox(
            width: compact ? 96 : 120,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: dot,
                  height: dot,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? MedColors.green
                        : active
                        ? MedColors.blue
                        : Colors.transparent,
                    border: done || active ? null : Border.all(color: MedColors.border, width: 2),
                    boxShadow: active ? const [BoxShadow(color: Color(0x241A6FD8), spreadRadius: 4)] : null,
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: compact ? 16 : 20, color: Colors.white)
                      : Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontFamily: MedFonts.title,
                            fontSize: compact ? 13 : 16,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : MedColors.text3,
                          ),
                        ),
                ),
                SizedBox(height: compact ? 6 : 10),
                Text(
                  steps[i],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    color: active
                        ? MedColors.text
                        : done
                        ? MedColors.text2
                        : MedColors.text3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}
