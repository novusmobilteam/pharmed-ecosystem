import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/master_intake_selection_notifier.dart';
import '../view/master_intake_view.dart';

class IntakeOrderedItemCard extends StatelessWidget {
  const IntakeOrderedItemCard({super.key, required this.notifier, required this.item});

  final MasterIntakeSelectionNotifier notifier;
  final IntakeItem item;

  @override
  Widget build(BuildContext context) {
    final isSelected = notifier.isSelected(item.id);
    // Kendi stoğu yok YA DA gözün kalan stoğu orderı tam karşılamıyor
    // (aynı gözden alınan diğer order'larla birlikte) — ikisinde de muadil akışı.
    final isStockInsufficient = notifier.isStockInsufficient(item.id);
    final hasNoStock = item.hasNoStock || isStockInsufficient;
    final overdueLocked = notifier.isOverdueSelectionLocked;
    final witnessContext = notifier.witnessContextOf(item);
    final needsWitness = notifier.needsWitness(item);
    final missingWitness = needsWitness && witnessContext.witness == null;
    final canInteract = !hasNoStock && !overdueLocked;
    final foreground = isSelected ? Colors.white : MedColors.text;
    // Muadil sorgusu başlatıldıysa (idle değilse) alt bölüm açılır.
    final equivalentCheckStarted = hasNoStock && notifier.equivalentOptionsFor(item.id) != null;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Opacity(
                opacity: (hasNoStock || overdueLocked) ? 0.6 : 1.0,
                child: Row(
                  spacing: 12.0,
                  children: [
                    /// MARK: Checkbox
                    MedCheckbox(
                      value: isSelected,
                      onChanged: (_) {
                        if (canInteract) notifier.selectItem(item.id);
                      },
                      size: MedCheckboxSize.md,
                    ),

                    /// MARK: Doz bilgisi
                    Container(
                      height: 45,
                      width: 45,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? MedColors.blue : MedColors.surface2,
                        borderRadius: MedRadius.lgAll,
                      ),
                      // Ölçü birimli ilaçta "2 Adet × 100 ml" bu kutuya sığmaz:
                      // kutuda toplam miktar (200 ml), kırılım metadata satırında.
                      child: Builder(
                        builder: (context) {
                          final total = item.medicine?.prescriptionTotal(item.prescriptionDose);
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  total?.value ?? item.prescriptionDose.formatFractional.toString(),
                                  style: MedTextStyles.titleMd(color: foreground),
                                ),
                                Text(
                                  total?.unit ?? context.l10n.common_defaultUnitFallback,
                                  style: MedTextStyles.bodySm(color: foreground),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    /// MARK: Metadata
                    Column(
                      spacing: 4.0,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.medicine?.name ?? '', style: MedTextStyles.titleSm()),
                        Row(
                          spacing: 6.0,
                          children: [
                            Text(item.medicine?.barcode ?? '', style: MedTextStyles.monoSm()),
                            Text('-', style: MedTextStyles.monoSm()),
                            if (item.medicine?.prescriptionBreakdownText(item.prescriptionDose) case final breakdown?) ...[
                              Text(breakdown, style: MedTextStyles.monoSm().copyWith(fontWeight: FontWeight.w600)),
                              Text('-', style: MedTextStyles.monoSm()),
                            ],
                            Text('Reçete Tarihi: ${item.time.formattedDateTime}', style: MedTextStyles.monoSm()),
                            Text('-', style: MedTextStyles.monoSm()),
                            Text(
                              // Yönlendirilmiş order'da son hareket yok — reçetenin
                              // doktoruna düşülür; o da yoksa "-". Yalnız id'si gelen
                              // kullanıcıda fullName "null null" olur, ad boş sayılır.
                              'Reçete Eden: ${_personName(item.lastMovement?.performedBy) ?? _personName(item.prescriptionItem?.doctor) ?? '-'}',
                              style: MedTextStyles.monoSm(),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.0),

                        /// MARK: Chips
                        Row(
                          spacing: 6.0,
                          children: [
                            if (item.firstDoseEmergency)
                              MedInfoChip(
                                info: context.l10n.common_flagFirstDoseEmergency,
                                backgroundColor: MedColors.red,
                                foregroundColor: MedColors.redLight,
                              ),
                            if (item.askDoctor)
                              MedInfoChip(
                                info: context.l10n.common_flagAskDoctor,
                                backgroundColor: MedColors.purple,
                                foregroundColor: MedColors.blueLight,
                              ),
                            if (item.inCaseOfNecessity)
                              MedInfoChip(
                                info: context.l10n.common_flagInCaseOfNecessity,
                                backgroundColor: MedColors.amber,
                                foregroundColor: MedColors.amberLight,
                              ),
                            if (witnessContext.witness != null)
                              MedChip(
                                icon: PhosphorIcons.user(),
                                label: context.l10n.intake_label_witnessName(witnessContext.witness!.fullName),
                                shape: MedChipShape.pill,
                                background: MedColors.greenLight,
                                foreground: MedColors.green,
                                showBorder: false,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              /// MARK: Stok bilgileri
              Spacer(),
              if (item.isRedirected)
                MedChip(
                  icon: PhosphorIcons.arrowBendUpRight(),
                  label: item.lastMovement?.type.label(context) ?? '',
                  shape: MedChipShape.pill,
                  background: MedColors.purple,
                  foreground: Colors.white,
                  showBorder: false,
                )
              // Bu istasyona başka istasyondan yönlendirilmiş order (#307).
              else if (item.redirectedOrder?.sendStationName case final fromStation?)
                MedChip(
                  icon: PhosphorIcons.arrowBendDownRight(),
                  label: context.l10n.intake_hint_redirectedFrom(fromStation),
                  shape: MedChipShape.pill,
                  background: MedColors.blueLight,
                  foreground: MedColors.blue,
                  showBorder: false,
                )
              else if (overdueLocked)
                MedChip(
                  icon: PhosphorIcons.lockSimple(),
                  label: context.l10n.intake_hint_overdueNotPermitted,
                  shape: MedChipShape.pill,
                  background: MedColors.amberLight,
                  foreground: MedColors.amber,
                  showBorder: false,
                )
              else if (hasNoStock && !item.isEquivalentIntake && !equivalentCheckStarted)
                MedChip(
                  label:
                      '${item.hasNoStock ? context.l10n.intake_hint_noStock : context.l10n.intake_hint_insufficientStock} (${context.l10n.intake_action_checkEquivalent})',
                  background: MedColors.red,
                  foreground: MedColors.redLight,
                  showBorder: false,
                  size: MedChipSize.lg,
                  onTap: () => notifier.checkEquivalent(item.id),
                )
              else if (hasNoStock && !item.isEquivalentIntake)
                const SizedBox.shrink()
              else if (missingWitness)
                MedChip(
                  icon: PhosphorIcons.userPlus(),
                  label: context.l10n.intake_hint_witnessRequired,
                  shape: MedChipShape.pill,
                  background: MedColors.amberLight,
                  foreground: MedColors.amber,
                  showBorder: false,
                  onTap: () => openIntakeWitnessDialog(context, notifier, item),
                )
              else
                SizedBox(
                  width: 130,
                  child: MedDoseStepper(
                    type: DoseStepperType.compact,
                    value: item.dosePiece ?? 0,
                    min: notifier.doseBoundsFor(item.id).min,
                    max: notifier.doseBoundsFor(item.id).max,
                    onChanged: (v) => notifier.updateDose(item.id, v),
                    // Ölçü birimli ilaçta adım 1 ölçü birimidir: "2 × 100 ml".
                    unit: item.medicine?.hasPrescriptionMeasure ?? false
                        ? '× ${(item.medicine as Drug).doseMeasureUnit!.formatFractional} ${(item.medicine as Drug).unitMeasure?.name ?? ''}'
                        : context.l10n.common_defaultUnitFallback,
                  ),
                ),
            ],
          ),

          /// MARK: Muadil / diğer istasyon çözümü — genişleyerek açılır.
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: equivalentCheckStarted
                ? _StockResolutionSection(notifier: notifier, item: item)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _StockResolutionSection extends StatelessWidget {
  const _StockResolutionSection({required this.notifier, required this.item});

  final MasterIntakeSelectionNotifier notifier;
  final IntakeItem item;

  Widget _loadingRow(BuildContext context, String text) => Row(
    spacing: MedSpacing.xs,
    children: [
      const MedLoadingIndicator(),
      Text(text, style: MedTextStyles.bodySm(color: MedColors.text3)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final itemId = item.id;
    final eqOp = notifier.equivalentOpFor(itemId);
    final eqOptions = notifier.equivalentOptionsFor(itemId)!;

    if (notifier.isLoading(eqOp)) {
      return Padding(
        padding: const EdgeInsets.only(top: 12.0),
        child: _loadingRow(context, context.l10n.intake_status_checking),
      );
    }
    if (notifier.isFailed(eqOp)) {
      return Padding(
        padding: const EdgeInsets.only(top: 12.0),
        child: MedChip(label: notifier.message(eqOp) ?? context.l10n.intake_status_checkFailed),
      );
    }

    if (eqOptions.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: MedSpacing.md,
          children: [
            Text(context.l10n.intake_label_equivalentOptions, style: MedTextStyles.titleSm(color: MedColors.text)),
            for (final eq in eqOptions)
              _EquivalentRow(
                eq: eq,
                isChosen: item.selectedEquivalent?.materialId == eq.materialId,
                onTap: () => notifier.toggleEquivalentSelection(itemId, eq),
                displayedQuantity: item.selectedEquivalent?.materialId == eq.materialId
                    ? (item.dosePiece ?? eq.purchaseQuantity ?? 0)
                    : (eq.purchaseQuantity ?? 0),
              ),
          ],
        ),
      );
    }

    // Muadil yok — diğer istasyon durumuna geç.
    final stOp = notifier.otherStationOpFor(itemId);
    final stations = notifier.otherStationOptionsFor(itemId);
    final redirected = notifier.redirectedStationFor(itemId);

    if (redirected != null || item.isRedirected) return const SizedBox.shrink();

    late Widget content;
    if (stations == null || notifier.isLoading(stOp)) {
      content = _loadingRow(context, context.l10n.intake_hint_searchingOtherStations);
    } else if (notifier.isFailed(stOp)) {
      content = MedChip(label: notifier.message(stOp) ?? context.l10n.intake_status_checkFailed);
    } else if (stations.isEmpty) {
      content = MedChip(
        label: context.l10n.intake_hint_noStockAnywhere,
        background: MedColors.red,
        foreground: MedColors.redLight,
        showBorder: false,
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: MedSpacing.md,
        children: [
          Text(context.l10n.intake_label_otherStationOptions, style: MedTextStyles.titleSm(color: MedColors.text)),
          for (final s in stations)
            _OtherStationRow(
              station: s,
              isLoading: notifier.isLoading(notifier.redirectOpFor(itemId)),
              onTap: () => notifier.redirectToStation(itemId, s),
            ),
        ],
      );
    }

    return Padding(padding: const EdgeInsets.only(top: 12.0), child: content);
  }
}

class _EquivalentRow extends StatelessWidget {
  const _EquivalentRow({
    required this.eq,
    required this.isChosen,
    required this.displayedQuantity,
    required this.onTap,
  });

  final EquivalentMedicine eq;
  final bool isChosen;
  final VoidCallback onTap;
  final double displayedQuantity;

  @override
  Widget build(BuildContext context) {
    final qty = displayedQuantity;
    // Reçete adedi: ölçü birimli ilaçta "2 Adet × 20 ml", değilse "2 Adet" (#301).
    final qtyText =
        eq.medicine?.prescriptionDoseText(context, qty) ?? '${qty.formatFractional} ${context.l10n.common_defaultUnitFallback}';

    return InkWell(
      onTap: onTap,
      borderRadius: MedRadius.mdAll,
      child: Container(
        padding: MedSpacing.insetLg,
        decoration: BoxDecoration(
          color: isChosen ? MedColors.blueLight : MedColors.surface2,
          border: Border.all(color: isChosen ? MedColors.blue : MedColors.border),
          borderRadius: MedRadius.mdAll,
        ),
        child: Row(
          children: [
            if (isChosen) ...[
              Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill), color: MedColors.blue, size: 18),
              const SizedBox(width: MedSpacing.xs),
            ],
            Expanded(
              child: Text(
                eq.materialName ?? '—',
                style: MedTextStyles.titleSm(color: isChosen ? MedColors.blue : MedColors.text),
              ),
            ),
            Text(
              qtyText,
              style: MedTextStyles.monoMd(color: isChosen ? MedColors.blue : MedColors.text3),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtherStationRow extends StatelessWidget {
  const _OtherStationRow({required this.station, this.onTap, this.isLoading = false});

  final OtherStationMedicine station;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: MedRadius.mdAll,
      child: Container(
        padding: MedSpacing.insetMd,
        decoration: BoxDecoration(
          color: MedColors.surface2,
          border: Border.all(color: MedColors.border),
          borderRadius: MedRadius.mdAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.l10n.wizard_summaryLabelStation}: ${station.stationName}',
                    style: MedTextStyles.titleSm().copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (station.serviceName != null)
                    Text(
                      '${context.l10n.stationSetup_station_serviceLabel}: ${station.serviceName!}',
                      style: MedTextStyles.monoMd(color: MedColors.text3),
                    ),
                  if (station.isEquivalent)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: MedChip(
                        label: station.materialName ?? context.l10n.intake_label_equivalentOptions,
                        background: MedColors.purple,
                        foreground: MedColors.greenLight,
                        showBorder: false,
                        size: MedChipSize.lg,
                      ),
                    ),
                ],
              ),
            ),
            if (isLoading)
              const MedLoadingIndicator()
            else
              MedButton(
                label: context.l10n.intake_action_redirect,
                size: MedButtonSize.sm,
                onPressed: onTap,
                variant: MedButtonVariant.success,
              ),
          ],
        ),
      ),
    );
  }
}

/// Kullanıcının adı soyadı; ikisi de boşsa null (ör. servis yalnızca id
/// döndüğünde) — "null null" yazmamak için.
String? _personName(User? user) {
  final parts = [user?.name, user?.surname].whereType<String>().where((s) => s.trim().isNotEmpty);
  return parts.isEmpty ? null : parts.join(' ');
}
