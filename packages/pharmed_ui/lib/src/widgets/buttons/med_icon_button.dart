import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedIconButton
// [SWREQ-UI-ATOM-BTN-004]
// Tek ikonlu kare buton. MedButton'la aynı tür, durum ve ölçü tablolarını
// kullanır (kiosk md 48×48, manager md 34×34). Görsel kaynak: Claude Design
// "02 · Butonlar ve durum" (#496).
//
// Tablo satırı gibi yoğun yerlerdeki nötr ikon için MedRectangleIconButton
// kullanılmaya devam edilebilir.
// ─────────────────────────────────────────────────────────────────
class MedIconButton extends StatefulWidget {
  const MedIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.variant = MedButtonVariant.ghost,
    this.size,
    this.isLoading = false,
  });

  final IconData icon;

  /// Erişilebilirlik etiketi ve ipucu. İkon tek başına anlam taşımaz.
  final String tooltip;
  final VoidCallback? onPressed;
  final MedButtonVariant variant;

  /// null → md.
  final MedButtonSize? size;
  final bool isLoading;

  @override
  State<MedIconButton> createState() => _MedIconButtonState();
}

class _MedIconButtonState extends State<MedIconButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final sizing = medButtonSizing(widget.size ?? MedButtonSize.md, compact: compact);
    final disabled = widget.onPressed == null && !widget.isLoading;
    final interactive = !disabled && !widget.isLoading;
    final colors = medButtonColors(widget.variant, pressed: _pressed && interactive, disabled: disabled);
    final iconSize = sizing.iconSize + (compact ? 0 : 2);

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: interactive,
        label: widget.tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: interactive ? (_) => _setPressed(true) : null,
          onTapUp: interactive ? (_) => _setPressed(false) : null,
          onTapCancel: interactive ? () => _setPressed(false) : null,
          onTap: interactive ? widget.onPressed : null,
          child: AnimatedScale(
            scale: _pressed && interactive ? 0.98 : 1,
            duration: MedMotion.instant,
            child: AnimatedContainer(
              duration: MedMotion.instant,
              width: sizing.height,
              height: sizing.height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.background,
                border: colors.border != null ? Border.all(color: colors.border!, width: colors.borderWidth) : null,
                borderRadius: BorderRadius.circular(sizing.radius),
                boxShadow: colors.shadow,
              ),
              child: widget.isLoading
                  ? SizedBox(
                      width: iconSize - 4,
                      height: iconSize - 4,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
                      ),
                    )
                  : Icon(widget.icon, size: iconSize, color: colors.foreground),
            ),
          ),
        ),
      ),
    );
  }
}
