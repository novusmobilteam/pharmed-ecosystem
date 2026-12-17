// widgets/cabin_shell_widgets/execution/cabin_cubic_entry_card.dart
//
// [SWREQ-CLI-CABINEXEC-001]
// Kübik çekmecenin TEK bir gözü için giriş kartı (sayım / ikincil miktar /
// SKT). Hangi kutuların çizileceği çağırandan gelir: sayım ve ikincil miktar
// callback'lere göre (boşaltmada sayım yok, sayımda ikincil miktar yok), SKT
// [showMiad]'e göre (SKT istemeyen işlemlerde yok). Göz etiketi ve konumu
// sol paneldeki DrawerLayoutOverviewPanel ile aynı sıralamadan türetilmeli.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../design_atoms.dart';
import 'cabin_operation_execution.dart';

class CabinCubicEntryCard extends StatelessWidget {
  const CabinCubicEntryCard({
    super.key,
    required this.target,
    required this.cellLabel,
    required this.cellNumber,
    required this.cellCount,
    required this.onMiadChanged,
    this.countLabel,
    this.onCountChanged,
    this.secondaryLabel,
    this.onSecondaryChanged,
    this.showMiad = true,
    this.miadRequired = false,
    this.enabled = true,
    this.datePicker,
    this.badgeText,
    this.positionText,
    this.upcoming = const [],
  }) : assert((countLabel == null) == (onCountChanged == null), 'countLabel ve onCountChanged birlikte verilmeli'),
       assert(
         (secondaryLabel == null) == (onSecondaryChanged == null),
         'secondaryLabel ve onSecondaryChanged birlikte verilmeli',
       );

  final CabinOperationTarget target;

  /// Gözün kısa etiketi (örn. "B2") — bkz. [cubicCellLabel].
  final String cellLabel;

  /// Çekmecedeki sırası (1'den başlar) ve toplam göz sayısı.
  final int cellNumber;
  final int cellCount;

  /// Sayım kutusu — verilmezse çizilmez (boşaltma).
  final String? countLabel;
  final ValueChanged<double>? onCountChanged;

  /// İkincil miktar kutusu — verilmezse çizilmez (sayım).
  final String? secondaryLabel;
  final ValueChanged<double>? onSecondaryChanged;

  /// SKT bölümü çizilsin mi — SKT istemeyen işlemlerde false.
  final bool showMiad;

  final ValueChanged<DateTime?> onMiadChanged;

  /// true → SKT boşsa hata (girdi olan gözde). [showMiad] false iken anlamsız.
  final bool miadRequired;

  final bool enabled;
  final CabinDatePicker? datePicker;

  /// Serum (#309): rozet ve konum metni hazır verilir — "Raf N · A-n" ve
  /// gözlere bölünmüş avadanlıkta "Göz k/m". [badgeText] verilirse
  /// [cellLabel]/[cellNumber]/[cellCount] yerine kullanılır; [positionText]
  /// null ise konum satırı çizilmez.
  final String? badgeText;
  final String? positionText;

  /// Sıradaki kapaklar: (göz etiketi, ilaç adı) — M05 "SIRADAKİ KAPAKLAR".
  final List<(String label, String name)> upcoming;

  // M05: mavi çerçeveli göz kartı (büyük göz rozeti + "GÖZ n / m" +
  // kayıttaki miktar), altında sayım/ikincil stepper, SKT ve fark rozeti;
  // kartın altında sıradaki kapaklar.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = target.cubicCount;
    final secondary = target.cubicSecondary;
    final miad = target.cubicMiad;
    final miadMissing = miadRequired && miad == null;
    final miadHasError = miadMissing || miad.isExpiredMiad;
    final picker = datePicker ?? defaultCabinDatePicker;
    final counted = target.countedCubicStock;
    final diff = countLabel != null && counted != null ? counted - target.currentQuantity : null;

    Widget labelled(String label, Widget child, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color ?? MedColors.text2,
          ),
        ),
        child,
      ],
    );

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: MedColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MedColors.blue, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    Row(
                      spacing: 16,
                      children: [
                        Container(
                          constraints: const BoxConstraints(minWidth: 84, minHeight: 84),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            badgeText ?? cellLabel,
                            style: TextStyle(
                              fontFamily: MedFonts.title,
                              fontSize: badgeText != null ? 18 : 32,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Text(
                                badgeText != null
                                    ? (positionText ?? '')
                                    : l10n.cabinExecution_cellOfTotal('$cellNumber', '$cellCount'),
                                style: const TextStyle(
                                  fontFamily: MedFonts.mono,
                                  fontSize: 14,
                                  letterSpacing: 1,
                                  color: MedColors.text2,
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: '${l10n.cabinExecution_recordedQuantity} '),
                                    TextSpan(
                                      text: formatEntryQuantity(target.currentQuantity),
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 20,
                      runSpacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      children: [
                        if (countLabel case final label?)
                          SizedBox(
                            width: 260,
                            child: labelled(
                              label,
                              CabinQuantityStepper(
                                value: count ?? 0,
                                emphasized: secondaryLabel == null,
                                onChanged: onCountChanged!,
                                large: true,
                              ),
                            ),
                          ),
                        if (secondaryLabel case final label?)
                          SizedBox(
                            width: 260,
                            child: labelled(
                              label,
                              CabinQuantityStepper(
                                value: secondary,
                                emphasized: true,
                                onChanged: onSecondaryChanged!,
                                large: true,
                              ),
                              color: MedColors.blue,
                            ),
                          ),
                        if (showMiad)
                          SizedBox(
                            width: 260,
                            child: labelled(
                              miadRequired ? l10n.cabinExecution_expiryRequiredLabel : l10n.cabinExecution_expiryLabel,
                              CabinMiadField(
                                date: miad,
                                hasError: miadHasError,
                                height: CabinQuantityStepper.largeButtonSize + 10,
                                onTap: () async {
                                  final picked = await picker(context, miad);
                                  if (picked != null) onMiadChanged(picked);
                                },
                              ),
                              color: miadHasError ? MedColors.red : null,
                            ),
                          ),
                        if (diff != null && diff != 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DsStatusPill.tone(
                              label: l10n.cabinExecution_difference(diff > 0 ? '+${formatEntryQuantity(diff)}' : '−${formatEntryQuantity(-diff)}'),
                              tone: MedTone.warning,
                            ),
                          ),
                      ],
                    ),
                    if (miadMissing)
                      Text(l10n.cabinEntryCard_miadRequired, style: MedTextStyles.bodySm(color: MedColors.red)),
                  ],
                ),
              ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(
                  l10n.cabinExecution_upcomingLids,
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.5, color: MedColors.text2),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (label, name) in upcoming)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(8)),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$label  ',
                                style: const TextStyle(fontFamily: MedFonts.mono, color: MedColors.text),
                              ),
                              TextSpan(text: name),
                            ],
                          ),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Satır-öncelikli grid konumundan kısa göz etiketi: satır harf, sütun sayı.
/// 4 sütunlu kübikte index 5 → "B2". Sol paneldeki grid ile aynı sıralama.
String cubicCellLabel(int unitIndex, {int columns = 4}) {
  final row = unitIndex ~/ columns;
  final col = unitIndex % columns + 1;
  return '${String.fromCharCode(65 + row)}$col';
}
