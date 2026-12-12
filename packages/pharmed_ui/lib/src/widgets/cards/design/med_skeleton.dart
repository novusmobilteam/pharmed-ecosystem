import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedSkeleton
// [SWREQ-UI-ATOM-CARD-002]
// Yükleniyor iskeleti: parlayan dolgu kutusu. Hareket azaltma tercihinde
// düz renk kalır. Görsel kaynak: Claude Design "03" (#498).
// ─────────────────────────────────────────────────────────────────
class MedSkeleton extends StatefulWidget {
  const MedSkeleton({super.key, this.width, required this.height, this.radius});

  final double? width;
  final double height;

  /// null → yüksekliğin yarısı (hap).
  final double? radius;

  @override
  State<MedSkeleton> createState() => _MedSkeletonState();
}

class _MedSkeletonState extends State<MedSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.radius ?? widget.height / 2);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 - 1; // -1 → 1
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment(t - 1, 0),
                end: Alignment(t + 1, 0),
                colors: const [MedColors.skeleton, MedColors.skeleton2, MedColors.skeleton],
              ),
            ),
          );
        },
      ),
    );
  }
}
