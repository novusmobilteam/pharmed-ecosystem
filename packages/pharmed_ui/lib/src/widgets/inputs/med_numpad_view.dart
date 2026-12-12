import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedNumpad / showNumpadView
// [SWREQ-UI-INPUT-NUMPAD-001]
//
// Sayısal alanlara dokununca açılan tuş takımı (Claude Design
// "Bileşen 08 · Sayısal tuş takımı").
//
// - Panel 316 px, tuş 68 px, rakam 28 px.
// - Üstte değer alanı: etiket, değer (Sora 32) ve birim; altında sınır ya da
//   yardım metni.
// - Sol alt tuş alanın türüne göre değişir: ondalıkta virgül, IP'de nokta,
//   tam sayı ve SKT'de pasif.
// - Sınır dışı değerde alan kırmızı olur, sınır metni hata olarak yazılır,
//   Onayla pasifleşir.
// - SKT türü AA.YYYY maskesi uygular.
// - Temizle alanı boşaltır; Onayla değeri döndürür. Dışarı dokunmak iptal eder.
//
// Döndürülen değer: ondalıkta virgül yerine nokta (double.tryParse ile
// okunabilir), SKT'de "AA.YYYY", IP'de girildiği gibi.
//
// Sınıf: Class A (görsel girdi)
// ─────────────────────────────────────────────────────────────────

/// Tuş takımının alan türü.
enum MedNumpadKind {
  /// Adet: yalnızca rakam, sol alt tuş pasif.
  integer,

  /// Ölçü birimli doz: virgül tuşu.
  decimal,

  /// IP / port: nokta tuşu, tek yazı tipi.
  ip,

  /// SKT: AA.YYYY maskesi, sol alt tuş pasif.
  monthYear,
}

/// Tuş takımını dialog olarak açar; girilen değeri döndürür (iptal → null).
///
/// [label] değer alanının etiketi (verilmezse [title], o da yoksa varsayılan
/// başlık). [min] / [max] verilirse sınır metni yazılır ve sınır dışı değer
/// onaylanamaz.
Future<String?> showNumpadView(
  BuildContext context, {
  String? hintText,
  String? title,
  String? initialValue,
  String? label,
  String? unit,
  String? helperText,
  num? min,
  num? max,
  MedNumpadKind kind = MedNumpadKind.integer,
  String? Function(String value)? validator,
}) async {
  final resolvedLabel = label ?? title ?? context.l10n.numpad_defaultTitle;
  final controller = TextEditingController(text: MedNumpad.toDisplay(initialValue ?? '', kind));

  final result = await showDialog<String?>(
    context: context,
    barrierColor: MedColors.scrim,
    builder: (dialogContext) => Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: MedNumpad(
        controller: controller,
        label: resolvedLabel,
        unit: unit,
        hintText: hintText,
        helperText: helperText,
        min: min,
        max: max,
        kind: kind,
        validator: validator,
        onSubmit: (value) => Navigator.of(dialogContext).pop(value),
      ),
    ),
  );

  controller.dispose();
  return result;
}

class MedNumpad extends StatelessWidget {
  const MedNumpad({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.label,
    this.unit,
    this.hintText,
    this.helperText,
    this.min,
    this.max,
    this.kind = MedNumpadKind.integer,
    this.validator,
  });

  /// Görüntülenen metin (ondalıkta virgüllü, SKT'de noktalı).
  final TextEditingController controller;

  /// Onaylanan değer (bkz. dosya başı: döndürülen değer biçimi).
  final ValueChanged<String> onSubmit;

  final String? label;
  final String? unit;
  final String? hintText;
  final String? helperText;
  final num? min;
  final num? max;
  final MedNumpadKind kind;

  /// Ek doğrulama; hata metni döndürürse alan kırmızı olur, Onayla pasifleşir.
  /// Değer [onSubmit]'e gidecek biçimde verilir.
  final String? Function(String value)? validator;

  static const double width = 316;

  /// Dışarıdan gelen değeri (noktalı ondalık) ekrandaki biçime çevirir.
  static String toDisplay(String raw, MedNumpadKind kind) =>
      kind == MedNumpadKind.decimal ? raw.replaceAll('.', ',') : raw;

  /// Ekrandaki metni döndürülecek değere çevirir.
  static String toValue(String display, MedNumpadKind kind) =>
      kind == MedNumpadKind.decimal ? display.replaceAll(',', '.') : display;

  String _fmt(num n) => n == n.roundToDouble() ? n.toInt().toString() : n.toString().replaceAll('.', ',');

  /// Hata metni; yoksa null.
  String? errorFor(BuildContext context, String display) {
    if (display.isEmpty) return null;
    final value = toValue(display, kind);
    if (kind == MedNumpadKind.integer || kind == MedNumpadKind.decimal) {
      final n = num.tryParse(value);
      if (n != null) {
        if (max != null && n > max!) return context.l10n.numpad_maxError(_fmt(max!));
        if (min != null && n < min!) return context.l10n.numpad_minError(_fmt(min!));
      }
    }
    return validator?.call(value);
  }

  bool _isComplete(String display) {
    if (display.isEmpty) return false;
    switch (kind) {
      case MedNumpadKind.monthYear:
        if (display.length != 7) return false;
        final month = int.tryParse(display.substring(0, 2)) ?? 0;
        return month >= 1 && month <= 12;
      case MedNumpadKind.decimal:
        return !display.endsWith(',');
      case MedNumpadKind.ip:
        return !display.endsWith('.');
      case MedNumpadKind.integer:
        return true;
    }
  }

  void _insert(String key) {
    final text = controller.text;
    String next;
    switch (kind) {
      case MedNumpadKind.integer:
        next = text == '0' ? key : text + key;
      case MedNumpadKind.decimal:
        if (key == ',') {
          if (text.contains(',')) return;
          next = text.isEmpty ? '0,' : '$text,';
        } else {
          next = text == '0' ? key : text + key;
        }
      case MedNumpadKind.ip:
        if (key == '.' && (text.isEmpty || text.endsWith('.'))) return;
        next = text + key;
      case MedNumpadKind.monthYear:
        if (text.length >= 7) return;
        next = text + key;
        if (next.length == 2) next = '$next.';
    }
    controller.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: next.length));
  }

  void _backspace() {
    var text = controller.text;
    if (text.isEmpty) return;
    text = text.substring(0, text.length - 1);
    if (kind == MedNumpadKind.monthYear && text.endsWith('.')) text = text.substring(0, text.length - 1);
    controller.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }

  void _clear() => controller.value = TextEditingValue.empty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final display = value.text;
        final error = errorFor(context, display);
        final canSubmit = error == null && _isComplete(display);

        final String? helper = error ??
            helperText ??
            (min != null && max != null ? l10n.numpad_rangeHint(_fmt(min!), _fmt(max!)) : null);

        return Container(
          width: width,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: MedColors.surface2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: MedColors.border),
            boxShadow: MedShadows.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ValueField(
                label: label,
                display: display,
                hintText: hintText,
                unit: unit,
                kind: kind,
                hasError: error != null,
              ),
              if (helper != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (error != null) ...[
                      const Icon(Icons.error_outline_rounded, size: 16, color: MedColors.redText),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        helper,
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 13,
                          color: error != null ? MedColors.redText : MedColors.text3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              _keyGrid(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 10,
                    child: MedButton(
                      label: l10n.common_clearButton,
                      variant: MedButtonVariant.secondary,
                      size: MedButtonSize.lg,
                      fullWidth: true,
                      onPressed: display.isEmpty ? null : _clear,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 14,
                    child: MedButton(
                      label: l10n.common_confirmButton,
                      size: MedButtonSize.lg,
                      fullWidth: true,
                      prefixIcon: Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 18),
                      onPressed: canSubmit ? () => onSubmit(toValue(display, kind)) : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _keyGrid() {
    MedKeyCap digit(String d) => MedKeyCap(
      label: d,
      height: 68,
      fontSize: 28,
      fontFamily: MedFonts.title,
      fontWeight: FontWeight.w600,
      onTap: () => _insert(d),
    );

    final MedKeyCap leftBottom = switch (kind) {
      MedNumpadKind.decimal => MedKeyCap(
        label: ',',
        height: 68,
        fontSize: 28,
        style: MedKeyCapStyle.special,
        onTap: () => _insert(','),
      ),
      MedNumpadKind.ip => MedKeyCap(
        label: '.',
        height: 68,
        fontSize: 28,
        style: MedKeyCapStyle.special,
        onTap: () => _insert('.'),
      ),
      _ => const MedKeyCap(height: 68, style: MedKeyCapStyle.inert),
    };

    final keys = <Widget>[
      for (final d in ['7', '8', '9', '4', '5', '6', '1', '2', '3']) digit(d),
      leftBottom,
      digit('0'),
      MedKeyCap(
        icon: PhosphorIcons.backspace(),
        height: 68,
        style: MedKeyCapStyle.special,
        semanticLabel: 'backspace',
        onTap: _backspace,
      ),
    ];

    return Column(
      children: [
        for (var r = 0; r < 4; r++) ...[
          if (r > 0) const SizedBox(height: 10),
          Row(
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(child: keys[r * 3 + c]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField({
    required this.label,
    required this.display,
    required this.hintText,
    required this.unit,
    required this.kind,
    required this.hasError,
  });

  final String? label;
  final String display;
  final String? hintText;
  final String? unit;
  final MedNumpadKind kind;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final accent = hasError ? MedColors.red : MedColors.blue;
    final mono = kind == MedNumpadKind.ip || kind == MedNumpadKind.monthYear;
    final valueStyle = mono
        ? TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: 30,
            fontWeight: FontWeight.w500,
            color: hasError ? MedColors.redText : MedColors.text,
          )
        : TextStyle(
            fontFamily: MedFonts.title,
            fontSize: 32,
            fontWeight: FontWeight.w600,
            color: hasError ? MedColors.redText : MedColors.text,
          );
    final placeholderStyle = valueStyle.copyWith(color: MedColors.text4);

    // Girilmemiş kısım soluk: SKT'de maskenin kalanı, IP'de imleç.
    final String rest = switch (kind) {
      MedNumpadKind.monthYear => 'AA.YYYY'.substring(display.length.clamp(0, 7)).replaceAll(RegExp(r'[AY]'), '_'),
      MedNumpadKind.ip => '_',
      _ => '',
    };

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: MedRadius.lgAll,
        border: Border.all(color: accent, width: 2),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.12), spreadRadius: 3)],
      ),
      child: Row(
        children: [
          if (label != null)
            Flexible(
              child: Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text3,
                ),
              ),
            ),
          const SizedBox(width: 10),
          // Uzun değerler (IP, SKT) alana sığmazsa küçülür, taşmaz.
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (display.isEmpty && rest.isEmpty)
                Text(hintText ?? '0', style: placeholderStyle)
              else
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: display, style: valueStyle),
                      if (rest.isNotEmpty) TextSpan(text: rest, style: placeholderStyle),
                    ],
                  ),
                ),
              if (unit != null) ...[
                const SizedBox(width: 6),
                Text(
                  unit!,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                ),
              ],
            ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
