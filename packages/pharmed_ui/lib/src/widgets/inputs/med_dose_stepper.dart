import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum DoseStepperType { large, compact }

enum DoseStepperPlatform { touch, desktop }

class MedDoseStepper extends StatelessWidget {
  const MedDoseStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.unit,
    this.title,
    this.step = 1.0,
    this.min = 0.0,
    this.max,
    this.type = DoseStepperType.large,
    this.platform = DoseStepperPlatform.touch,
  });

  final double value;
  final double step;
  final String unit;
  final String? title;
  final ValueChanged<double> onChanged;
  final double min;
  final double? max;
  final DoseStepperType type;
  final DoseStepperPlatform platform;

  factory MedDoseStepper.compact({
    required double value,
    required ValueChanged<double> onChanged,
    required String unit,
    String? title,
    double step = 1.0,
    double min = 0.0,
    double? max,
    DoseStepperPlatform platform = DoseStepperPlatform.touch,
  }) {
    return MedDoseStepper(
      value: value,
      onChanged: onChanged,
      unit: unit,
      title: title,
      step: step,
      min: min,
      max: max,
      type: DoseStepperType.compact,
      platform: platform,
    );
  }

  factory MedDoseStepper.desktop({
    required double value,
    required ValueChanged<double> onChanged,
    required String unit,
    String? title,
    double step = 1.0,
    double min = 0.0,
    double? max,
    DoseStepperType type = DoseStepperType.large,
  }) {
    return MedDoseStepper(
      value: value,
      onChanged: onChanged,
      unit: unit,
      title: title,
      step: step,
      min: min,
      max: max,
      type: type,
      platform: DoseStepperPlatform.desktop,
    );
  }

  bool get _canDecrement => value > min;
  bool get _canIncrement => max == null || value < max!;

  @override
  Widget build(BuildContext context) {
    return type == DoseStepperType.compact ? _buildCompact(context) : _buildLarge(context);
  }

  Future<void> _handleManualEntry(BuildContext context) async {
    if (platform == DoseStepperPlatform.desktop) return;

    final String? result = await showNumpadView(
      context,
      title: title ?? context.l10n.doseStepper_manualEntryTitle(unit),
      hintText: '0',
      unit: unit,
      min: min,
      max: max,
      kind: step % 1 == 0 ? MedNumpadKind.integer : MedNumpadKind.decimal,
      initialValue: value == 0 ? '' : value.formatFractional,
    );

    if (result != null) {
      final double? parsed = double.tryParse(result);
      if (parsed != null) {
        double final_ = (parsed / step).round() * step;
        if (final_ < min) final_ = min;
        if (max != null && final_ > max!) final_ = max!;
        onChanged(final_);
      }
    }
  }

  /// Tasarım "04 · Form" (#500) MedQuantityStepper: ayrık 52 px artı/eksi
  /// (açık mavi), ortada Sora 28 değer + birim; beyaz kutu, 14 px köşe.
  Widget _buildTouchLarge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: MedColors.surface,
        border: Border.all(color: MedColors.border, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _TouchStepBtn(
            icon: PhosphorIcons.minus(),
            tooltip: '-',
            onTap: _canDecrement ? () => onChanged(value - step) : null,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _handleManualEntry(context),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: 52,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        value.formatFractional,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: MedFonts.title,
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      unit,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _TouchStepBtn(
            icon: PhosphorIcons.plus(),
            tooltip: '+',
            onTap: _canIncrement ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildLarge(BuildContext context) {
    if (platform == DoseStepperPlatform.touch) return _buildTouchLarge(context);
    final btnSize = platform == DoseStepperPlatform.touch ? 44.0 : 44.0;
    final height = platform == DoseStepperPlatform.touch ? 44.0 : 44.0;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: MedColors.surface2,
        border: Border.all(color: MedColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _StepBtn(
            icon: PhosphorIcons.minus(),
            size: btnSize,
            enabled: _canDecrement,
            onTap: _canDecrement ? () => onChanged(value - step) : null,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _handleManualEntry(context),
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: MedColors.border),
                    right: BorderSide(color: MedColors.border),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 1,
                  children: [
                    Text(
                      value.formatFractional,
                      style: TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: platform == DoseStepperPlatform.touch ? 18 : 18,
                        fontWeight: FontWeight.w800,
                        color: MedColors.text,
                        height: 1,
                      ),
                    ),
                    Text(
                      unit,
                      style: TextStyle(fontFamily: MedFonts.mono, fontSize: 9, color: MedColors.text3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _StepBtn(
            icon: PhosphorIcons.plus(),
            size: btnSize,
            enabled: _canIncrement,
            onTap: _canIncrement ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }

  /// Dokunmatik kompakt (Claude Design M10/M12): beyaz kutu, 1.5 px çerçeve,
  /// iki yanda 44 px açık mavi düğme, ortada Sora 22 değer; birim varsayılan
  /// dışındaysa altında küçük.
  Widget _buildTouchCompact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: MedColors.surface,
        border: Border.all(color: MedColors.border, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TouchStepBtn(
            icon: PhosphorIcons.minus(),
            tooltip: '-',
            size: 44,
            onTap: _canDecrement ? () => onChanged(value - step) : null,
          ),
          Flexible(
            child: GestureDetector(
              onTap: () => _handleManualEntry(context),
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minWidth: 48),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      value.formatFractional,
                      maxLines: 1,
                      style: const TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                        height: 1.1,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Text(
                        unit,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 10, color: MedColors.text3),
                      ),
                  ],
                ),
              ),
            ),
          ),
          _TouchStepBtn(
            icon: PhosphorIcons.plus(),
            tooltip: '+',
            size: 44,
            onTap: _canIncrement ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    if (platform == DoseStepperPlatform.touch) return _buildTouchCompact(context);
    final btnSize = platform == DoseStepperPlatform.touch ? 36.0 : 36.0;

    return Container(
      height: 44.0,
      decoration: BoxDecoration(
        color: MedColors.surface2,
        border: Border.all(color: MedColors.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: PhosphorIcons.minus(),
            size: btnSize,
            enabled: _canDecrement,
            onTap: _canDecrement ? () => onChanged(value - step) : null,
            compact: true,
          ),
          GestureDetector(
            onTap: () => _handleManualEntry(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: const BoxConstraints(minWidth: 52),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: MedColors.border),
                  right: BorderSide(color: MedColors.border),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 1,
                children: [
                  Text(
                    value.formatFractional,
                    style: TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: MedColors.text,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    unit,
                    style: TextStyle(fontFamily: MedFonts.mono, fontSize: 9, color: MedColors.text3),
                  ),
                ],
              ),
            ),
          ),
          _StepBtn(
            icon: PhosphorIcons.plus(),
            size: btnSize,
            enabled: _canIncrement,
            onTap: _canIncrement ? () => onChanged(value + step) : null,
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.size, required this.enabled, this.onTap, this.compact = false});

  final IconData icon;
  final double size;
  final bool enabled;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Icon(icon, size: compact ? 14 : 18, color: enabled ? MedColors.text2 : MedColors.text4),
      ),
    );
  }
}

class _TouchStepBtn extends StatelessWidget {
  const _TouchStepBtn({required this.icon, required this.tooltip, this.onTap, this.size = 52});

  final IconData icon;
  final double size;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? MedColors.blueLight : MedColors.surface3,
            borderRadius: BorderRadius.circular(size < 52 ? 9 : 10),
          ),
          child: Icon(icon, size: size < 52 ? 20 : 22, color: enabled ? MedColors.blueText : MedColors.text4),
        ),
      ),
    );
  }
}
