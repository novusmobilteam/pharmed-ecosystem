import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/theme.dart';

/// Pharmed işareti: çapraz iki kapsül (tasarım: 56×56 görünüm kutusu).
class PharmedMark extends StatelessWidget {
  const PharmedMark({super.key, this.size = 32, this.color = MedColors.brandMark});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MarkPainter(color));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 56;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * k;
    // SVG: rect(x, y, 16×34, rx 8) rotate(-35 cx cy)
    void capsule(double x, double y, double cx, double cy) {
      canvas.save();
      canvas.translate(cx * k, cy * k);
      canvas.rotate(-35 * math.pi / 180);
      canvas.translate(-cx * k, -cy * k);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x * k, y * k, 16 * k, 34 * k), Radius.circular(8 * k)),
        paint,
      );
      canvas.restore();
    }

    capsule(9, 4, 17, 21);
    capsule(27, 18, 35, 35);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

/// İşaret + "Pharmed" yazısı + uygulama etiketi (ör. MANAGER).
class PharmedLogo extends StatelessWidget {
  const PharmedLogo({super.key, this.label, this.dark = false, this.markSize = 32});

  final String? label;

  /// Koyu zemin (yan menü) için beyaz yazı.
  final bool dark;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PharmedMark(size: markSize),
        const SizedBox(width: 10),
        Text(
          'Pharmed',
          style: TextStyle(
            fontFamily: MedFonts.title,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: dark ? Colors.white : MedColors.text,
          ),
        ),
        if (label != null) ...[
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              label!,
              style: TextStyle(
                fontFamily: MedFonts.mono,
                fontSize: 11,
                color: dark ? MedColors.navMuted : MedColors.text3,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
