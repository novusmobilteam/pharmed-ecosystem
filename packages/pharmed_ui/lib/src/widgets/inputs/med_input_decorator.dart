// [SWREQ-UI-INPUT-DEC-001]
// Sınıf : Class A
// Görsel kaynak: Claude Design "04 · Form elemanları" (#500): kalıcı üst
// etiket, odakta mavi kenar + halka, hatada kırmızı kenar + halka + ikonlu
// mesaj, devre dışı soluk zemin.
//
// applyPadding parametresi:
//   true  (default) → Padding(style.contentPadding) uygulanır.
//                     PopupMenuButton, DatePicker gibi widget'lar için.
//   false           → Padding uygulanmaz; child kendi padding'ini yönetir.
//                     TextFormField için — contentPadding TextField'a verilir,
//                     textAlignVertical:center ile doğru ortalama sağlanır.

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

enum MedFieldState { normal, error, success }

class MedInputDecorator extends StatelessWidget {
  const MedInputDecorator({
    super.key,
    this.label,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.isFocused = false,
    this.fieldState = MedFieldState.normal,
    this.applyPadding = true,
    required this.child,
  });

  final String? label;
  final String? errorText;
  final String? helperText;
  final bool enabled;
  final bool isFocused;
  final MedFieldState fieldState;

  /// false geçilirse Padding uygulanmaz — child kendi padding'ini yönetir.
  /// [MedTextInputField] bunu false geçer; contentPadding TextField'a verilir.
  final bool applyPadding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = InputFieldTheme.of(context);
    final effectiveState = errorText != null ? MedFieldState.error : fieldState;

    final labelText = label == null
        ? null
        : style.labelUpperCase
        ? label!
        : label!;

    final compact = MedDensity.of(context).isCompact;
    final borderColor = _resolveBorderColor(effectiveState);
    final ring = !enabled
        ? null
        : effectiveState == MedFieldState.error
        ? const Color(0x1FC62828)
        : isFocused
        ? const Color(0x241A6FD8)
        : null;
    final messageStyle = TextStyle(
      fontFamily: MedFonts.sans,
      fontSize: style.labelFontSize - 1,
      color: effectiveState == MedFieldState.error ? MedColors.redText : MedColors.text3,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labelText != null) ...[
          Text(
            labelText,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: style.labelFontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: style.labelLetterSpacing,
              color: enabled ? MedColors.text2 : MedColors.text3,
            ),
          ),
          SizedBox(height: compact ? 5 : 8),
        ],
        AnimatedContainer(
          duration: MedMotion.instant,
          alignment: Alignment.center,
          constraints: BoxConstraints(minHeight: style.minHeight),
          decoration: BoxDecoration(
            color: _resolveBgColor(effectiveState, compact: compact),
            borderRadius: style.borderRadius,
            border: Border.all(color: borderColor, width: style.borderWidth),
            boxShadow: ring == null ? null : [BoxShadow(color: ring, spreadRadius: compact ? 3 : 4)],
          ),
          child: applyPadding ? Padding(padding: style.contentPadding, child: child) : child,
        ),
        if (effectiveState == MedFieldState.error && errorText != null) ...[
          SizedBox(height: compact ? 4 : 8),
          Row(
            children: [
              Icon(Icons.error_outline_rounded, size: compact ? 12 : 16, color: MedColors.redText),
              const SizedBox(width: 6),
              Expanded(child: Text(errorText!, style: messageStyle)),
            ],
          ),
        ] else if (helperText != null) ...[
          SizedBox(height: compact ? 4 : 8),
          Text(helperText!, style: messageStyle),
        ],
      ],
    );
  }

  Color _resolveBorderColor(MedFieldState state) {
    if (!enabled) return MedColors.border;
    return switch (state) {
      MedFieldState.error => MedColors.red,
      MedFieldState.success => MedColors.green,
      MedFieldState.normal => isFocused ? MedColors.blue : MedColors.border,
    };
  }

  /// Kiosk: boşta surface2, odakta beyaz. Manager: her zaman beyaz.
  /// Hata zemini değiştirmez; kenar + halka + mesaj işaretler.
  Color _resolveBgColor(MedFieldState state, {required bool compact}) {
    if (!enabled) return MedColors.surface3;
    if (compact || isFocused) return MedColors.surface;
    return MedColors.surface2;
  }
}
