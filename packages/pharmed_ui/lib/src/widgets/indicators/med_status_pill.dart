import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedStatusPill
// [SWREQ-UI-ATOM-STATUS-001]
// Üst bardaki sistem, bağlantı ve oturum durumunu gösteren pasif hap.
// Beyaz zemin, ince kenarlık, tam yuvarlak köşe. Solda nokta ya da ikon,
// sağda etiket. Renk her zaman metin ve ikonla birlikte kullanılır;
// yalnızca renge dayanılmaz. Görsel kaynak: Claude Design "02" (#496).
//
//   MedStatusPill(label: 'Tüm sistemler normal', tone: MedTone.success, pulse: true)
//   MedStatusPill(label: 'Ağ yok', tone: MedTone.error, icon: Icons.wifi_off)
//   MedStatusPill(label: '14:32', icon: Icons.schedule, mono: true)
// ─────────────────────────────────────────────────────────────────
class MedStatusPill extends StatelessWidget {
  const MedStatusPill({
    super.key,
    required this.label,
    this.tone = MedTone.neutral,
    this.icon,
    this.pulse = false,
    this.mono = false,
    this.onTap,
  });

  final String label;
  final MedTone tone;

  /// Verilirse nokta yerine ikon çizilir.
  final IconData? icon;

  /// Nokta nabız atsın mı (yalnızca ikon yokken). Hareket azaltma
  /// tercihinde animasyon çalışmaz.
  final bool pulse;

  /// Etiket monospace mi (saat, kod).
  final bool mono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final height = compact ? 30.0 : 44.0;
    final fg = _labelColor(tone);
    final dotColor = _dotColor(tone);
    final fontSize = compact ? 13.0 : (icon != null ? 15.0 : 16.0);

    final pill = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : (icon != null ? 16 : 18)),
      decoration: BoxDecoration(
        color: MedColors.surface,
        border: Border.all(color: MedColors.border),
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, size: compact ? 16 : 20, color: fg)
          else
            _Dot(color: dotColor, size: compact ? 8 : 10, pulse: pulse),
          SizedBox(width: icon != null ? 8 : 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: mono ? MedFonts.mono : MedFonts.sans,
              fontSize: mono ? fontSize + 2 : fontSize,
              fontWeight: mono ? FontWeight.w500 : (icon != null ? FontWeight.w500 : FontWeight.w600),
              color: mono ? MedColors.text : fg,
              height: 1,
            ),
          ),
        ],
      ),
    );

    final semantic = Semantics(label: label, child: pill);
    if (onTap == null) return semantic;
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: semantic);
  }

  static Color _labelColor(MedTone tone) => switch (tone) {
    MedTone.neutral => MedColors.text2,
    _ => MedSemanticColors.of(tone).foreground,
  };

  static Color _dotColor(MedTone tone) => switch (tone) {
    MedTone.success => MedColors.green,
    MedTone.warning => MedColors.amber,
    MedTone.error => MedColors.red,
    MedTone.info => MedColors.blue,
    MedTone.neutral => MedColors.text4,
  };
}

class _Dot extends StatefulWidget {
  const _Dot({required this.color, required this.size, required this.pulse});

  final Color color;
  final double size;
  final bool pulse;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.pulse && !reduce) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.55).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}
