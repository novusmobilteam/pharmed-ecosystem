import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedKeyCap
// [SWREQ-UI-ORG-KB-001] [SWREQ-UI-INPUT-NUMPAD-001]
//
// Ekran klavyesi (Bileşen-07) ve sayısal tuş takımı (Bileşen-08) için
// ortak tuş. Tasarım: 1.5 px kenar, 10 px köşe, alt gölge
// 0 2 0 rgba(30,50,90,.10). Basılıyken açık mavi zemin, mavi kenar ve
// %95 ölçek.
//
// Sınıf: Class A (görsel girdi)
// ─────────────────────────────────────────────────────────────────

/// Tuşun görünüm türü.
enum MedKeyCapStyle {
  /// Harf ve rakam: beyaz zemin.
  char,

  /// Shift, silme, mod değiştirme, kapat: gri zemin (surface3).
  special,

  /// Enter: mavi zemin, beyaz yazı.
  action,

  /// Kullanılmayan yer tutucu: soluk zemin, gölge yok, dokunulamaz.
  inert,
}

class MedKeyCap extends StatefulWidget {
  const MedKeyCap({
    super.key,
    this.label,
    this.icon,
    this.onTap,
    this.onDoubleTap,
    this.style = MedKeyCapStyle.char,
    this.height = 64,
    this.fontSize = 24,
    this.fontFamily,
    this.fontWeight = FontWeight.w500,
    this.hint,
    this.active = false,
    this.semanticLabel,
  });

  final String? label;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final MedKeyCapStyle style;
  final double height;
  final double fontSize;
  final String? fontFamily;
  final FontWeight fontWeight;

  /// Sağ üstte küçük ikincil karakter (ör. harf tuşundaki rakam).
  final String? hint;

  /// Kalıcı vurgulu durum (ör. açık shift).
  final bool active;

  final String? semanticLabel;

  @override
  State<MedKeyCap> createState() => _MedKeyCapState();
}

class _MedKeyCapState extends State<MedKeyCap> {
  bool _pressed = false;

  bool get _enabled => widget.style != MedKeyCapStyle.inert && widget.onTap != null;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = _pressed || widget.active;
    final isAction = widget.style == MedKeyCapStyle.action;

    final Color bg;
    final Color border;
    final Color fg;
    List<BoxShadow>? shadow = const [BoxShadow(color: Color(0x1A1E325A), offset: Offset(0, 2))];

    switch (widget.style) {
      case MedKeyCapStyle.action:
        bg = _pressed ? MedColors.blueDark : MedColors.blue;
        border = bg;
        fg = Colors.white;
        shadow = _pressed ? null : const [BoxShadow(color: Color(0x4D1A6FD8), blurRadius: 8, offset: Offset(0, 2))];
      case MedKeyCapStyle.inert:
        bg = MedColors.surface2;
        border = MedColors.border;
        fg = MedColors.text4;
        shadow = null;
      case MedKeyCapStyle.char:
      case MedKeyCapStyle.special:
        bg = highlighted
            ? MedColors.blueLight
            : (widget.style == MedKeyCapStyle.special ? MedColors.surface3 : MedColors.surface);
        border = highlighted ? MedColors.blue : MedColors.border;
        fg = highlighted && widget.style == MedKeyCapStyle.special ? MedColors.blueText : MedColors.text;
    }

    final Widget content = widget.icon != null
        ? Icon(widget.icon, size: 24, color: isAction ? Colors.white : fg)
        : Text(
            widget.label ?? '',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(
              fontFamily: widget.fontFamily ?? MedFonts.sans,
              fontSize: widget.fontSize,
              fontWeight: widget.fontWeight,
              color: fg,
            ),
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? widget.onTap : null,
        onDoubleTap: _enabled ? widget.onDoubleTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1,
          duration: MedMotion.instant,
          child: AnimatedContainer(
            duration: MedMotion.instant,
            height: widget.height,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: MedRadius.midAll,
              border: Border.all(color: border, width: 1.5),
              boxShadow: shadow,
            ),
            child: Stack(
              children: [
                Center(child: content),
                if (widget.hint != null)
                  Positioned(
                    top: 6,
                    right: 9,
                    child: Text(
                      widget.hint!,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text4),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
