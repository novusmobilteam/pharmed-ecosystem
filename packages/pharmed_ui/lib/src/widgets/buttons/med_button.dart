import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedButton
// [SWREQ-UI-ATOM-BTN-001]
// Standart buton. Görsel kaynak: Claude Design bileşen kütüphanesi
// "02 · Butonlar ve durum" (#496).
//
// Türler : primary · secondary · ghost · danger · text
//          (+ success; error = danger ile aynı görünüm, geriye uyumluluk)
// Durumlar: varsayılan · basılı (koyu ton + 0.98 ölçek) · devre dışı
//          (soluk zemin + soluk metin; opaklık değil) · yükleniyor
//          (kilitli, etiket yerine spinner + [loadingLabel]).
//
// Boyut: varsayılan md. Ölçüler MedDensity'ye göre iki ayrı tablodan
// gelir (kiosk md 48 px, manager md 34 px; bkz. medButtonSizing).
//
// Sınıf : Class A (görsel eylem, iş kararı notifier'da)
// ─────────────────────────────────────────────────────────────────

enum MedButtonVariant {
  primary,
  secondary,
  ghost,

  /// Geri alınamayan / yıkıcı eylem (imha, sil, kaldır, reddet). Kırmızı.
  danger,

  /// Kenarlıksız metin buton ("Tümünü gör").
  text,
  success,

  /// Eski ad. [danger] ile aynı görünür.
  error,
}

enum MedButtonSize { sm, md, lg }

/// Standart buton.
///
/// ```dart
/// MedButton(label: 'Kaydet', onPressed: _save)
/// MedButton(label: 'İlacı imha et', variant: MedButtonVariant.danger, onPressed: _destroy)
/// ```
class MedButton extends StatefulWidget {
  const MedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = MedButtonVariant.primary,
    this.size,
    this.prefixIcon,
    this.suffixIcon,
    this.fullWidth = false,
    this.isLoading = false,
    this.isActive = true,
    this.loadingLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final MedButtonVariant variant;

  /// null → md. Gerçek piksel ölçüsü yoğunluğa (kiosk / manager) göre değişir.
  final MedButtonSize? size;

  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool fullWidth;
  final bool isLoading;
  final bool isActive;

  /// Yüklenirken gösterilecek etiket (ör. "İşleniyor…"). null → [label].
  final String? loadingLabel;

  @override
  State<MedButton> createState() => _MedButtonState();
}

class _MedButtonState extends State<MedButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final density = MedDensity.of(context);
    final effectiveSize = widget.size ?? MedButtonSize.md;
    final sizing = medButtonSizing(effectiveSize, compact: density.isCompact);

    final isDisabled = (widget.onPressed == null && !widget.isLoading) || !widget.isActive;
    final interactive = !isDisabled && !widget.isLoading;
    final colors = medButtonColors(widget.variant, pressed: _pressed && interactive, disabled: isDisabled);

    final label = widget.isLoading ? (widget.loadingLabel ?? widget.label) : widget.label;

    return Semantics(
      button: true,
      enabled: interactive,
      label: label,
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
            width: widget.fullWidth ? double.infinity : null,
            height: sizing.height,
            padding: EdgeInsets.symmetric(horizontal: sizing.paddingX),
            decoration: BoxDecoration(
              color: colors.background,
              border: colors.border != null ? Border.all(color: colors.border!, width: colors.borderWidth) : null,
              borderRadius: BorderRadius.circular(sizing.radius),
              boxShadow: colors.shadow,
            ),
            child: Row(
              mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: sizing.iconSize - 2,
                    height: sizing.iconSize - 2,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.foreground),
                    ),
                  ),
                  SizedBox(width: sizing.gap),
                ] else if (widget.prefixIcon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: colors.foreground, size: sizing.iconSize),
                    child: widget.prefixIcon!,
                  ),
                  SizedBox(width: sizing.gap),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: sizing.fontSize,
                      fontWeight: FontWeight.w600,
                      color: colors.foreground,
                      height: 1,
                    ),
                  ),
                ),
                if (!widget.isLoading && widget.suffixIcon != null) ...[
                  SizedBox(width: sizing.gap),
                  IconTheme(
                    data: IconThemeData(color: colors.foreground, size: sizing.iconSize),
                    child: widget.suffixIcon!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Renkler ─────────────────────────────────────────────────────

/// Buton renk demeti. [MedIconButton] de aynı tabloyu kullanır.
@immutable
final class MedButtonColors {
  const MedButtonColors({
    required this.background,
    required this.foreground,
    this.border,
    this.borderWidth = 1,
    this.shadow,
  });

  final Color background;
  final Color foreground;
  final Color? border;
  final double borderWidth;
  final List<BoxShadow>? shadow;
}

const _primaryShadow = [BoxShadow(color: Color(0x471A6FD8), blurRadius: 8, offset: Offset(0, 2))];
const _dangerShadow = [BoxShadow(color: Color(0x47C62828), blurRadius: 8, offset: Offset(0, 2))];
const _successShadow = [BoxShadow(color: Color(0x470D9E6C), blurRadius: 8, offset: Offset(0, 2))];

/// Tür + durum → renk. Değerler tasarım kütüphanesindeki tablodan alınmıştır.
MedButtonColors medButtonColors(MedButtonVariant v, {bool pressed = false, bool disabled = false}) {
  if (disabled) {
    return switch (v) {
      MedButtonVariant.primary || MedButtonVariant.danger || MedButtonVariant.error || MedButtonVariant.success =>
        const MedButtonColors(background: MedColors.surface3, foreground: MedColors.text4, border: MedColors.border),
      MedButtonVariant.secondary => const MedButtonColors(
        background: Colors.transparent,
        foreground: MedColors.text4,
        border: MedColors.border,
        borderWidth: 1.5,
      ),
      MedButtonVariant.ghost => const MedButtonColors(
        background: MedColors.surface2,
        foreground: MedColors.text4,
        border: MedColors.border,
      ),
      MedButtonVariant.text => const MedButtonColors(background: Colors.transparent, foreground: MedColors.text4),
    };
  }
  return switch (v) {
    MedButtonVariant.primary => MedButtonColors(
      background: pressed ? MedColors.blueDark : MedColors.blue,
      foreground: Colors.white,
      shadow: pressed ? null : _primaryShadow,
    ),
    MedButtonVariant.secondary => MedButtonColors(
      background: pressed ? MedColors.blueLight : Colors.transparent,
      foreground: MedColors.blueText,
      border: MedColors.blueText,
      borderWidth: 1.5,
    ),
    MedButtonVariant.ghost => MedButtonColors(
      background: pressed ? MedColors.surface3 : MedColors.surface2,
      foreground: pressed ? MedColors.blueText : MedColors.text2,
      border: pressed ? MedColors.blueText : MedColors.border,
    ),
    MedButtonVariant.danger || MedButtonVariant.error => MedButtonColors(
      background: pressed ? MedColors.redPress : MedColors.red,
      foreground: Colors.white,
      shadow: pressed ? null : _dangerShadow,
    ),
    MedButtonVariant.text => MedButtonColors(
      background: pressed ? MedColors.blueLight : Colors.transparent,
      foreground: MedColors.blueText,
    ),
    MedButtonVariant.success => MedButtonColors(
      background: pressed ? MedColors.greenText : MedColors.green,
      foreground: Colors.white,
      shadow: pressed ? null : _successShadow,
    ),
  };
}

// ── Ölçüler ─────────────────────────────────────────────────────

/// Boyut demeti. Kiosk (touch) ve manager (compact) ayrı.
@immutable
final class MedButtonSizing {
  const MedButtonSizing({
    required this.height,
    required this.paddingX,
    required this.fontSize,
    required this.iconSize,
    required this.radius,
    this.gap = 10,
  });

  final double height;
  final double paddingX;
  final double fontSize;
  final double iconSize;
  final double radius;
  final double gap;
}

/// Kiosk: sm 40 · md 48 · lg 56 (köşe 10). Manager: sm 30 · md 34 · lg 38 (köşe 8).
MedButtonSizing medButtonSizing(MedButtonSize s, {required bool compact}) {
  if (compact) {
    return switch (s) {
      MedButtonSize.sm => const MedButtonSizing(height: 30, paddingX: 10, fontSize: 12, iconSize: 14, radius: 8, gap: 6),
      MedButtonSize.md => const MedButtonSizing(height: 34, paddingX: 14, fontSize: 13, iconSize: 16, radius: 8, gap: 8),
      MedButtonSize.lg => const MedButtonSizing(height: 38, paddingX: 16, fontSize: 14, iconSize: 16, radius: 8, gap: 8),
    };
  }
  return switch (s) {
    MedButtonSize.sm => const MedButtonSizing(height: 40, paddingX: 14, fontSize: 14, iconSize: 18, radius: 10),
    MedButtonSize.md => const MedButtonSizing(height: 48, paddingX: 20, fontSize: 16, iconSize: 20, radius: 10),
    MedButtonSize.lg => const MedButtonSizing(height: 56, paddingX: 26, fontSize: 18, iconSize: 22, radius: 10),
  };
}
