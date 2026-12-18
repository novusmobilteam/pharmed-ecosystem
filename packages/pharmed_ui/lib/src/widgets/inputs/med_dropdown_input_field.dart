import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// Yeniden yazıldı: BaseInputField kalıtımı kaldırıldı, MedInputDecorator
// kompozisyon modeline geçildi. Herkese açık API değişmedi.
// NOT: Step 3.5'te MedDropdown ile birleştirilecek.

/// Manager form alanı — açılır menü, FormField desteği ile.
///
/// ```dart
/// DropdownInputField<String>(
///   label: 'Birim',
///   options: ['mg', 'ml', 'adet'],
///   labelBuilder: (v) => v,
///   onChanged: (v) { ... },
/// )
/// ```
class MedDropdownInputField<T> extends StatefulWidget {
  const MedDropdownInputField({
    super.key,
    required this.options,
    required this.onChanged,
    required this.labelBuilder,
    this.label,
    this.validator,
    this.initialValue,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.placeholder,
  });

  final List<T> options;
  final ValueChanged<T?> onChanged;
  final String? Function(T?) labelBuilder;
  final String? label;
  final String? Function(T?)? validator;
  final T? initialValue;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final String? placeholder;

  @override
  State<MedDropdownInputField<T>> createState() => _MedDropdownInputFieldState<T>();
}

class _MedDropdownInputFieldState<T> extends State<MedDropdownInputField<T>> {
  // null'ı PopupMenuItem.value içinde kullanmak için sentinel.
  static const Object _nullSentinel = Object();

  Object? _toMenuValue(T? v) => v ?? _nullSentinel;
  T? _fromMenuValue(Object? v) => identical(v, _nullSentinel) ? null : v as T?;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: widget.initialValue,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final value = field.value;
        final resolvedPlaceholder = widget.placeholder ?? context.l10n.common_selectPlaceholder;
        final style = InputFieldTheme.of(context);
        final compact = MedDensity.of(context).isCompact;
        return MedInputDecorator(
          label: widget.label,
          errorText: field.errorText,
          enabled: widget.enabled,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Menü alanın dış genişliği kadar (iç dolgu + menü öğesi dolgusu
              // eklenir) ve en az 180 px; dar alanda (ör. COM port) seçenekler
              // alt alta kırılmaz.
              final menuWidth = math.max(constraints.maxWidth + 40, 180.0);
              return PopupMenuButton<Object>(
                enabled: widget.enabled,
                color: Colors.white,
                initialValue: _toMenuValue(value),
                onSelected: (Object selected) {
                  final newValue = _fromMenuValue(selected);
                  field.didChange(newValue);
                  widget.onChanged(newValue);
                },
                constraints: BoxConstraints(minWidth: menuWidth, maxWidth: menuWidth),
                offset: Offset(0, style.minHeight),
                // Tasarım "04 · Form" (#500): 12 px köşe, ince kenar, büyük gölge,
                // seçenek en az 48 px (manager 34), seçili öğe açık mavi + tik.
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: MedColors.border),
                ),
                elevation: 8,
                shadowColor: const Color(0x331E325A),
                itemBuilder: (context) => widget.options.map((item) {
                  final selected = value == item;
                  return PopupMenuItem<Object>(
                    value: _toMenuValue(item),
                    height: compact ? 34 : 48,
                    child: Container(
                      width: menuWidth - 32,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? MedColors.blueLight : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.labelBuilder(item) ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: style.inputFontSize,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                color: selected ? MedColors.blueText : MedColors.text,
                              ),
                            ),
                          ),
                          if (selected) Icon(Icons.check_rounded, size: compact ? 16 : 20, color: MedColors.blueText),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        value != null
                            ? (widget.labelBuilder(value) ?? '-')
                            : (widget.labelBuilder(null) ?? resolvedPlaceholder),
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: style.inputFontSize,
                          color: !widget.enabled
                              ? MedColors.text4
                              : value != null
                              ? MedColors.text
                              : MedColors.text3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(PhosphorIcons.caretDown(), size: compact ? 14 : 18, color: MedColors.text3),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
