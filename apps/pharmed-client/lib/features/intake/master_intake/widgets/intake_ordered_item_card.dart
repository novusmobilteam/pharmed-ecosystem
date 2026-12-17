import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/master_intake_selection_notifier.dart';
import '../view/master_intake_view.dart';
import '../../../../widgets/patient_operation_item_card.dart';

class IntakeOrderedItemCard extends StatelessWidget {
  const IntakeOrderedItemCard({super.key, required this.notifier, required this.item});

  final MasterIntakeSelectionNotifier notifier;
  final IntakeItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
    // Muadil sorgusu başlatıldıysa (idle değilse) alt bölüm açılır.
    final equivalentCheckStarted = hasNoStock && notifier.equivalentOptionsFor(item.id) != null;

    // Alt satır (M10): doz · doktor · saat.
    final dose =
        item.medicine?.prescriptionBreakdownText(item.prescriptionDose) ??
        item.medicine?.prescriptionDoseText(context, item.prescriptionDose);
    // Yönlendirilmiş order'da son hareket yok — reçetenin doktoruna düşülür.
    final doctor = _personName(item.lastMovement?.performedBy) ?? _personName(item.prescriptionItem?.doctor);
    final subtitle = [
      dose,
      doctor,
      item.time == null ? null : DateFormat('dd.MM · HH:mm').format(item.time!),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    final Widget? status = switch (true) {
      _ when item.isRedirected => OperationStatusStrip(
        icon: PhosphorIcons.lockSimple(),
        text: item.lastMovement?.type.label(context) ?? l10n.intake_hint_redirected,
        tone: MedTone.neutral,
      ),
      // Bu istasyona başka istasyondan yönlendirilmiş order (#307).
      _ when item.redirectedOrder?.sendStationName != null => OperationStatusStrip(
        icon: PhosphorIcons.arrowBendDownRight(),
        text: l10n.intake_hint_redirectedFrom(item.redirectedOrder!.sendStationName!),
        tone: MedTone.info,
      ),
      _ when overdueLocked => OperationStatusStrip(
        icon: PhosphorIcons.lockSimple(),
        text: l10n.intake_hint_overdueNotPermitted,
        tone: MedTone.warning,
      ),
      _ when hasNoStock && !item.isEquivalentIntake => OperationStatusStrip(
        icon: PhosphorIcons.xCircle(),
        text: item.hasNoStock ? l10n.intake_hint_noStock : l10n.intake_hint_insufficientStock,
        tone: MedTone.error,
        action: equivalentCheckStarted
            ? null
            : MedButton(
                label: l10n.intake_action_checkEquivalent,
                prefixIcon: Icon(PhosphorIcons.arrowsLeftRight(), size: 16),
                variant: MedButtonVariant.secondary,
                size: MedButtonSize.sm,
                onPressed: () => notifier.checkEquivalent(item.id),
              ),
      ),
      _ when missingWitness => OperationStatusStrip(
        icon: PhosphorIcons.warning(),
        text: l10n.intake_hint_witnessRequired,
        tone: MedTone.warning,
        action: MedButton(
          label: l10n.intake_action_enterWitness,
          prefixIcon: Icon(PhosphorIcons.user(), size: 16),
          variant: MedButtonVariant.secondary,
          size: MedButtonSize.sm,
          onPressed: () => openIntakeWitnessDialog(context, notifier, item),
        ),
      ),
      _ when witnessContext.witness != null => OperationStatusStrip(
        icon: PhosphorIcons.checkCircle(),
        text: l10n.intake_label_witnessName(witnessContext.witness!.fullName),
        tone: MedTone.success,
      ),
      _ => null,
    };

    final showStepper = !item.isRedirected && !overdueLocked && !(hasNoStock && !item.isEquivalentIntake);

    return PatientOperationItemCard(
      title: item.medicine?.name ?? '',
      isSelected: isSelected,
      isEnabled: canInteract,
      onToggle: () => notifier.selectItem(item.id),
      flags: [
        if (item.firstDoseEmergency) OperationFlag(label: l10n.common_flagFirstDoseEmergency, tone: MedTone.error),
        if (item.inCaseOfNecessity) OperationFlag(label: l10n.common_flagInCaseOfNecessity, tone: MedTone.info),
        if (item.askDoctor) OperationFlag(label: l10n.common_flagAskDoctor, tone: MedTone.warning),
      ],
      subtitle: subtitle,
      trailing: showStepper
          ? SizedBox(
              width: 160,
              child: MedDoseStepper(
                type: DoseStepperType.compact,
                value: item.dosePiece ?? 0,
                min: notifier.doseBoundsFor(item.id).min,
                max: notifier.doseBoundsFor(item.id).max,
                onChanged: (v) => notifier.updateDose(item.id, v),
                // Ölçü birimli ilaçta adım 1 ölçü birimidir: "2 × 100 ml".
                unit: item.medicine?.hasPrescriptionMeasure ?? false
                    ? '× ${(item.medicine as Drug).doseMeasureUnit!.formatFractional} ${(item.medicine as Drug).unitMeasure?.name ?? ''}'
                    : '',
              ),
            )
          : null,
      status: status,
      below: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: equivalentCheckStarted
            ? _StockResolutionSection(notifier: notifier, item: item)
            : const SizedBox(width: double.infinity),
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
