import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Açma/kapama anahtarı + kalın etiket satırı.
///
/// [MedToggle] ile aynı API'yi sunar ancak yanına etiket ekler.
///
/// ```dart
/// ToggleField(
///   value: _isActive,
///   label: 'Aktif',
///   onChanged: (v) => setState(() => _isActive = v),
/// )
/// ```
class MedToggleField extends StatelessWidget {
  const MedToggleField({
    super.key,
    required this.value,
    this.onChanged,
    required this.label,
    this.enabled = true,
    this.textStyle,
    this.showBorder = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final bool enabled;
  final TextStyle? textStyle;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    if (showBorder) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: MedSpacing.insetXl.left, vertical: MedSpacing.insetMd.bottom),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: value ? MedColors.blue : MedColors.border, width: 1),
          borderRadius: MedRadius.mdAll,
          //boxShadow: MedShadows.md,
        ),
        child: _toggleBody(),
      );
    } else {
      return _toggleBody();
    }
  }

  Widget _toggleBody() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: MedSpacing.md,
      children: [
        Text(label, style: textStyle ?? MedTextStyles.bodySm(weight: FontWeight.w700)),
        MedToggle(value: value, onChanged: onChanged, enabled: enabled),
      ],
    );
  }
}

class MedToggle extends StatelessWidget {
  const MedToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
    this.textStyle,
    this.color,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final bool enabled;
  final TextStyle? textStyle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled && onChanged != null ? () => onChanged!(!value) : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          //onstraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TrackWidget(value: value, color: color),
              if (label != null) ...[
                const SizedBox(width: 12),
                Text(label!, style: textStyle ?? MedTextStyles.bodyMd()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackWidget extends StatelessWidget {
  const _TrackWidget({required this.value, this.color});

  final bool value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Tasarım "04 · Form" (#500): kiosk 52×30, manager 40×22; kapalı iz surface3, düğme soluk.
    final compact = MedDensity.of(context).isCompact;
    final w = compact ? 40.0 : 52.0;
    final h = compact ? 22.0 : 30.0;
    final knob = h - 6;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: value ? color ?? MedColors.blue : MedColors.surface3,
        borderRadius: BorderRadius.circular(h / 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: knob,
            height: knob,
            decoration: BoxDecoration(
              color: value ? Colors.white : MedColors.text4,
              shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
            ),
          ),
        ),
      ),
    );
  }
}
