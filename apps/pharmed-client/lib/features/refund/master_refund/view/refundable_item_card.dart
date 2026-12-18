part of 'master_refund_view.dart';

/// İade seçim listesindeki tek kalem. Üç görünümü var:
/// - donanımlı iade → checkbox (satıra dokununca seçilir)
/// - donanımsız iade → şimşek ikonu + "İade Et" butonu (satır seçilmez)
/// - iade edilemez → yalnızca bilgi, etkileşim yok
///
/// Seçilebilirlik kuralı notifier'da ([MasterRefundSelectionNotifier.isSelectable])
/// tek noktada tutulur; kart onu sadece okur.
class RefundableItemCard extends StatelessWidget {
  const RefundableItemCard({super.key, required this.notifier, required this.item});

  final MasterRefundSelectionNotifier notifier;
  final CabinTargetedPrescriptionItem item;

  @override
  Widget build(BuildContext context) {
    final isRefundable = notifier.isRefundable(item);
    final isSelectable = notifier.isSelectable(item);
    final isDirect = notifier.isDirectRefundable(item);
    final isSelected = notifier.isSelected(item);

    final returnType = isRefundable ? item.medicine?.returnType : ReturnType.nonRefundable;
    final unitLabel = item.medicine?.operationUnitLocalized(context) ?? '';

    final isDirectLoading = notifier.itemStatuses[item.id] is RefundCheckLoading;
    final isLocked = notifier.isStartingRefund;

    final l10n = context.l10n;
    final performedBy = item.lastMovement?.performedBy?.fullName;
    final subtitle = [
      item.medicineBarcode,
      l10n.refund_appliedDateLabel(item.time.formattedDateTime),
      if (performedBy != null && performedBy.trim().isNotEmpty) performedBy,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    final stepper = SizedBox(
      width: 160,
      child: MedDoseStepper(
        type: DoseStepperType.compact,
        value: notifier.amountFor(item.id).toDouble(),
        min: 0.01,
        max: notifier.maxAmountFor(item.id).toDouble(),
        onChanged: (v) => notifier.updateAmount(
          item.id,
          v,
          onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        ),
        unit: unitLabel,
      ),
    );

    // M12: donanımlı → seçilebilir kart; donanımsız → miktar + "İade Et";
    // iade edilemez → soluk kart, gri bilgi şeridi.
    return PatientOperationItemCard(
      title: item.medicineName,
      isSelected: isSelected,
      isEnabled: isRefundable && !isLocked,
      onToggle: isSelectable ? () => notifier.toggleItem(item) : null,
      showCheckbox: isSelectable || !isRefundable,
      flags: [
        if (returnType != null)
          OperationFlag.colored(
            label: returnType.label,
            background: returnType.bakcgroundColor,
            foreground: returnType.foregroundColor,
          ),
        if (item.collectStationName case final station?) OperationFlag(label: station, tone: MedTone.info),
      ],
      subtitle: subtitle,
      trailing: !isRefundable
          ? null
          : isDirect
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                stepper,
                MedButton(
                  label: isDirectLoading ? l10n.refund_directReturnSendingLabel : l10n.refund_directReturnButton,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.downloadSimple()),
                  isLoading: isDirectLoading,
                  onPressed: isDirectLoading || isLocked
                      ? null
                      : () => _confirmDirectRefund(context, returnType: returnType, unitLabel: unitLabel),
                ),
              ],
            )
          : stepper,
      status: isRefundable
          ? null
          : OperationStatusStrip(
              icon: PhosphorIcons.info(),
              text: l10n.refund_hint_notRefundable,
              tone: MedTone.neutral,
            ),
    );
  }

  /// Donanımsız iade (eczaneye / iade kutusuna) kullanıcıya ilacı ne yapacağını
  /// anlatan bir onay dialogundan geçer; iade yalnızca onaydan sonra tamamlanır.
  void _confirmDirectRefund(BuildContext context, {required ReturnType? returnType, required String unitLabel}) {
    final l10n = context.l10n;
    final medicineName = item.medicine?.name ?? '-';
    final quantity = notifier.amountFor(item.id).formatFractional;
    final isPharmacy = returnType == ReturnType.toPharmacy;

    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.custom,
      iconData: PhosphorIcons.arrowUUpLeft(),
      color: MedColors.green,
      customTitle: isPharmacy ? l10n.refund_directReturnPharmacyConfirmTitle : l10n.refund_directReturnReturnBoxConfirmTitle,
      customMessage: isPharmacy
          ? l10n.refund_directReturnPharmacyConfirmMessage(medicineName, quantity, unitLabel)
          : l10n.refund_directReturnReturnBoxConfirmMessage(medicineName, quantity, unitLabel),
      confirmButtonText: l10n.refund_directReturnConfirmButton,
      onConfirm: () => notifier.completeDirectRefund(
        item.id,
        onSuccess: () {
          if (!context.mounted) return;
          MessageUtils.showSuccessSnackbar(context, context.l10n.common_operationSuccessMessage);
        },
        onFailed: (msg) {
          if (!context.mounted) return;
          MessageUtils.showErrorSnackbar(context, msg ?? context.l10n.refund_error_genericCheckFailed);
        },
      ),
    );
  }
}
