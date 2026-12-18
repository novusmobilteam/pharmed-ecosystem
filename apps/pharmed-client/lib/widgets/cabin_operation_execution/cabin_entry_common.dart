import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

typedef CabinDatePicker = Future<DateTime?> Function(BuildContext context, DateTime? initial);

Future<DateTime?> defaultCabinDatePicker(BuildContext context, DateTime? initial) => showDatePicker(
  context: context,
  initialDate: initial ?? DateTime.now(),
  firstDate: DateTime.now().subtract(const Duration(days: 365)),
  lastDate: DateTime(2098, 12, 31),
);

String formatEntryQuantity(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();

/// − değer + — birim doz tablosu (compact) ve kübik kart (large) ortak.
/// 1'er artar, 0'ın altına inmez. Dokunmatik hedef en az 44px.
class CabinQuantityStepper extends StatelessWidget {
  const CabinQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.emphasized = false,
    this.large = false,
    this.allowEmpty = false,
  });

  /// null → henüz girilmedi (yalnızca [allowEmpty] iken), "—" gösterilir.
  final double? value;
  final ValueChanged<double> onChanged;
  final bool emphasized;
  final bool large;

  /// Kör sayım: değer boş başlayabilir; değere dokununca numpad açılır.
  final bool allowEmpty;

  static const double compactButtonSize = 44;
  static const double largeButtonSize = 56;

  Future<void> _openNumpad(BuildContext context) async {
    final result = await showNumpadView(context, initialValue: value?.formatFractional ?? '');
    final parsed = double.tryParse((result ?? '').trim().replaceAll(',', '.'));
    if (parsed != null && parsed >= 0) onChanged(parsed);
  }

  // M04/M05: beyaz kutu, açık mavi ± butonlar, ortada Sora değer.
  // Vurgulu (işlemin asıl miktarı, örn. dolum) kutu mavi kenarlıklı.
  @override
  Widget build(BuildContext context) {
    final buttonSize = large ? largeButtonSize : compactButtonSize;
    final current = value;
    final canDecrease = (current ?? 0) > 0;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: emphasized ? MedColors.blue : MedColors.border, width: emphasized ? 1.5 : 1)),
      child: Row(
        children: [
          _StepButton(
            size: buttonSize,
            icon: Icons.remove,
            onTap: canDecrease ? () => onChanged((current! - 1).clamp(0, double.infinity).toDouble()) : null,
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openNumpad(context),
              child: Text(
                current == null ? '—' : formatEntryQuantity(current),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: large ? 30 : 22,
                  fontWeight: FontWeight.w600,
                  color: current == null ? MedColors.text3 : MedColors.text,
                ),
              ),
            ),
          ),
          _StepButton(size: buttonSize, icon: Icons.add, onTap: () => onChanged((current ?? 0) + 1)),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.size, required this.icon, this.onTap});

  final double size;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? MedColors.blueLight : MedColors.surface2,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.45, color: enabled ? MedColors.blue : MedColors.text3.withValues(alpha: 0.5)),
        ),
      ),
    );
  }
}

/// SKT seçim kutusu: takvim ikonu + tarih (ya da "SKT seçin") + ok / uyarı.
class CabinMiadField extends StatelessWidget {
  const CabinMiadField({
    super.key,
    required this.date,
    required this.hasError,
    required this.onTap,
    this.height = CabinQuantityStepper.compactButtonSize + 10,
  });

  final DateTime? date;
  final bool hasError;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = hasError ? MedColors.red : MedColors.blue;
    return Material(
      color: MedColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: hasError ? MedColors.red : MedColors.border, width: hasError ? 1.5 : 1)),
          child: Row(
            spacing: 10,
            children: [
              Icon(Icons.calendar_today_outlined, size: 18, color: color),
              Expanded(
                child: Text(
                  date?.formattedDate ?? context.l10n.cabinExecution_selectExpiry,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: date != null ? MedColors.text : MedColors.text2,
                  ),
                ),
              ),
              Icon(
                hasError ? Icons.warning_amber_rounded : Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: hasError ? MedColors.red : MedColors.text3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Doğrulama bandı (M04: "Derinlik 2 için SKT zorunlu").
class CabinEntryErrorBanner extends StatelessWidget {
  const CabinEntryErrorBanner({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: MedColors.redLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.red.withValues(alpha: 0.25)),
      ),
      child: Row(
        spacing: 16,
        children: [
          Icon(Icons.cancel_outlined, color: MedColors.red, size: 26),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (message != null)
                  Text(message!, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
