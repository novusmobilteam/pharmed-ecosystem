// [SWREQ-CLI-RFLIST-001]
// Birim doz çekmece için göz bazlı veri giriş tablosu (sayım / ikincil
// miktar / SKT). Notifier'dan bağımsızdır — CabinOperationTarget + callback
// alır. Callback'i verilmeyen sütun çizilmez; böylece dolum, sayım vb.
// ekranlar aynı widget'ı farklı sütun setleriyle kullanır.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import 'cabin_operation_execution.dart';

/// SKT girişinin tablodaki davranışı.
enum CabinEntryMiadMode {
  /// Her satırda ayrı SKT alanı.
  perCell,

  /// Tablonun üstünde tek SKT alanı; satırlarda SKT sütunu yok.
  shared,

  /// SKT sütunu hiç yok.
  hidden,
}

typedef CabinStepValueChanged = void Function(int stepIndex, double value);
typedef CabinStepDateChanged = void Function(int stepIndex, DateTime? date);

class CabinUnitDoseEntryTable extends StatelessWidget {
  const CabinUnitDoseEntryTable({
    super.key,
    required this.target,
    required this.miadMode,
    this.countLabel,
    this.onCountChanged,
    this.secondaryLabel,
    this.onSecondaryChanged,
    this.onCellMiadChanged,
    this.onSharedMiadChanged,
    this.enabled = true,
    this.datePicker,
  }) : assert((countLabel == null) == (onCountChanged == null), 'countLabel ve onCountChanged birlikte verilmeli'),
       assert(
         (secondaryLabel == null) == (onSecondaryChanged == null),
         'secondaryLabel ve onSecondaryChanged birlikte verilmeli',
       ),
       assert(
         miadMode != CabinEntryMiadMode.perCell || onCellMiadChanged != null,
         'perCell modda onCellMiadChanged zorunlu',
       ),
       assert(
         miadMode != CabinEntryMiadMode.shared || onSharedMiadChanged != null,
         'shared modda onSharedMiadChanged zorunlu',
       );

  final CabinOperationTarget target;
  final CabinEntryMiadMode miadMode;

  /// Sayım sütunu — ikisi birlikte verilmezse sütun çizilmez.
  final String? countLabel;
  final CabinStepValueChanged? onCountChanged;

  /// İşleme özgü ikincil miktar (dolumda "Dolum") — vurgulu çizilir.
  final String? secondaryLabel;
  final CabinStepValueChanged? onSecondaryChanged;

  final CabinStepDateChanged? onCellMiadChanged;
  final ValueChanged<DateTime?>? onSharedMiadChanged;

  /// false → tüm girişler pasif (örn. çekmece henüz açık değil / kayıt sürüyor).
  final bool enabled;

  /// Tarih seçici — verilmezse Flutter'ın standart seçicisi kullanılır.
  final CabinDatePicker? datePicker;

  bool get _hasCount => onCountChanged != null;
  bool get _hasSecondary => onSecondaryChanged != null;
  bool get _hasMiadColumn => miadMode == CabinEntryMiadMode.perCell;

  // M04: "Gözler" başlığı, çerçeveli tablo (GÖZ · SAYIM · DOLUM · SKT),
  // SKT eksik satır kırmızı zeminli, altta doğrulama bandı.
  @override
  Widget build(BuildContext context) {
    final picker = datePicker ?? _defaultDatePicker;
    final sharedMiad = target.singleMiad;
    final sharedHasError =
        miadMode == CabinEntryMiadMode.shared &&
        ((target.miadRequired && sharedMiad == null) || sharedMiad.isExpiredMiad);

    bool rowHasError(int stepIndex) {
      if (miadMode != CabinEntryMiadMode.perCell) return false;
      final miad = target.steps[stepIndex].miadDate;
      return (target.miadRequiredAt(stepIndex) && miad == null) || miad.isExpiredMiad;
    }

    final errorRows = [
      for (var i = 0; i < target.steps.length; i++)
        if (rowHasError(i)) i,
    ];
    final l10n = context.l10n;
    final String? errorTitle = errorRows.isNotEmpty
        ? l10n.cabinExecution_expiryMissingTitle(errorRows.map((i) => l10n.cabinExecution_depthLabel('${i + 1}')).join(', '))
        : sharedHasError
        ? l10n.cabinExecution_expiryMissingTitle(l10n.cabinExecution_sharedExpiryLabel)
        : null;

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cabinExecution_cellsTitle,
              style: const TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            if (miadMode == CabinEntryMiadMode.shared) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: _SharedMiadBar(
                  miad: sharedMiad,
                  hasError: sharedHasError,
                  picker: picker,
                  onChanged: onSharedMiadChanged!,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                decoration: BoxDecoration(
                  color: MedColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: MedColors.border)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(countLabel: countLabel, secondaryLabel: secondaryLabel, showMiad: _hasMiadColumn),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: target.steps.length,
                        separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1, color: MedColors.border2),
                        itemBuilder: (context, index) {
                          final stepIndex = target.steps.length - 1 - index;
                          final step = target.steps[stepIndex];
                          final miad = step.miadDate;
                          final miadHasError = rowHasError(stepIndex);

                          return _Row(
                            key: ValueKey('cell-$stepIndex'),
                            stepIndex: stepIndex,
                            recorded: step.recordedQuantity,
                            hasError: miadHasError,
                            count: _hasCount
                                ? CabinQuantityStepper(
                                    value: step.countQuantity ?? 0,
                                    // İkincil miktar yoksa (sayım) asıl giriş sayımdır.
                                    emphasized: !_hasSecondary,
                                    onChanged: (v) => onCountChanged!(stepIndex, v),
                                  )
                                : null,
                            secondary: _hasSecondary
                                ? CabinQuantityStepper(
                                    value: step.secondaryQuantity ?? 0,
                                    emphasized: true,
                                    onChanged: (v) => onSecondaryChanged!(stepIndex, v),
                                  )
                                : null,
                            miad: _hasMiadColumn
                                ? CabinMiadField(
                                    date: miad,
                                    hasError: miadHasError,
                                    onTap: () async {
                                      final picked = await picker(context, miad);
                                      if (picked != null) onCellMiadChanged!(stepIndex, picked);
                                    },
                                  )
                                : null,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
            if (errorTitle != null) ...[
              const SizedBox(height: 12),
              CabinEntryErrorBanner(title: errorTitle, message: l10n.cabinExecution_expiryMissingMessage),
            ],
          ],
        ),
      ),
    );
  }

  static Future<DateTime?> _defaultDatePicker(BuildContext context, DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime.now().subtract(const Duration(days: 365)),
    // 2099-12-31 backend'in boş göz işaretidir — kullanıcı seçememeli.
    lastDate: DateTime(2098, 12, 31),
  );
}

abstract final class _Cols {
  static const double label = 140;
  static const double stepper = 3 * CabinQuantityStepper.compactButtonSize + 12;
  static const double miad = 180;
  static const double gap = 16;
}

class _Header extends StatelessWidget {
  const _Header({required this.countLabel, required this.secondaryLabel, required this.showMiad});

  final String? countLabel;
  final String? secondaryLabel;
  final bool showMiad;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.2, color: MedColors.text2);
    // Türkçe büyük harf için toUpperCase yerine sabit metin (GÖZ/SKT) arb'dan.
    return Container(
      color: MedColors.surface2,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: _Cols.gap,
        children: [
          SizedBox(width: _Cols.label, child: Text(context.l10n.cabinExecution_cellHeader, style: style)),
          if (countLabel case final text?)
            SizedBox(width: _Cols.stepper, child: Text(text.toUpperCase(), style: style)),
          if (secondaryLabel case final text?)
            SizedBox(width: _Cols.stepper, child: Text(text.toUpperCase(), style: style)),
          if (showMiad) SizedBox(width: _Cols.miad, child: Text(context.l10n.cabinExecution_expiryHeader, style: style)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.stepIndex,
    required this.recorded,
    required this.hasError,
    this.count,
    this.secondary,
    this.miad,
  });

  final int stepIndex;
  final double recorded;
  final bool hasError;
  final Widget? count;
  final Widget? secondary;
  final Widget? miad;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: hasError ? MedColors.redLight : MedColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        spacing: _Cols.gap,
        children: [
          SizedBox(
            width: _Cols.label,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.cabinExecution_depthLabel('${stepIndex + 1}'),
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  context.l10n.cabinExecution_recordedLabel(formatEntryQuantity(recorded)),
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                ),
              ],
            ),
          ),
          if (count != null) SizedBox(width: _Cols.stepper, child: count),
          if (secondary != null) SizedBox(width: _Cols.stepper, child: secondary),
          if (miad != null) SizedBox(width: _Cols.miad, child: miad),
        ],
      ),
    );
  }
}

class _SharedMiadBar extends StatelessWidget {
  const _SharedMiadBar({required this.miad, required this.hasError, required this.picker, required this.onChanged});

  final DateTime? miad;
  final bool hasError;
  final CabinDatePicker picker;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(
          context.l10n.cabinExecution_sharedExpiryLabel,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
        ),
        SizedBox(
          width: _Cols.miad,
          child: CabinMiadField(
            date: miad,
            hasError: hasError,
            onTap: () async {
              final picked = await picker(context, miad);
              if (picked != null) onChanged(picked);
            },
          ),
        ),
      ],
    );
  }
}
