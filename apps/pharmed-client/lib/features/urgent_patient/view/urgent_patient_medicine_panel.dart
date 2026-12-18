part of 'urgent_patient_screen.dart';

/// C09 orta sütun (KAYNAK): acil kaydın başlığı, açılış bilgisi ve alınan ilaçlar.
class UrgentPatientDetailPanel extends StatelessWidget {
  const UrgentPatientDetailPanel({super.key, required this.notifier});

  final UrgentPatientNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final patient = notifier.selectedUrgentPatient;
    final items = patient?.prescriptionItems ?? const <PrescriptionItem>[];

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: _cardDecoration(),
      child: patient == null
          ? Center(
              child: Text(
                l10n.urgentPatientTermination_selectHint,
                textAlign: TextAlign.center,
                style: MedTextStyles.bodyMd(color: MedColors.text3),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: MedColors.redLight, borderRadius: BorderRadius.circular(12)),
                      child: Icon(PhosphorIcons.siren(), size: 24, color: MedColors.red),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          _eyebrow(l10n.urgentPatient_sourceEyebrow),
                          Text(
                            l10n.urgentPatient_rowTitle(_urgentCode(patient)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: MedFonts.title,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: MedColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  [
                    l10n.urgentPatient_openedAt(_dayTime(patient.admissionDate)),
                    patient.inpatientService?.name,
                  ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
                ),
                const SizedBox(height: 10),
                _eyebrow('${l10n.urgentPatientTermination_takenMedicinesTitle.toUpperCase()} · ${items.length}'),
                const SizedBox(height: 10),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: NoDataView(
                            title: l10n.urgentPatientTermination_noMedicineEmptyTitle,
                            subtitle: l10n.urgentPatientTermination_noMedicineEmptyDescription,
                            iconData: PhosphorIcons.pill(),
                            medTone: MedTone.error,
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) => _TakenMedicineRow(item: items[i]),
                        ),
                ),
              ],
            ),
    );
  }
}

class _TakenMedicineRow extends StatelessWidget {
  const _TakenMedicineRow({required this.item});

  final PrescriptionItem item;

  @override
  Widget build(BuildContext context) {
    final t = item.applicationDate ?? item.activityDate ?? item.time;
    final qty = item.medicine?.prescriptionDoseText(context, item.dosePiece) ?? item.dosePiece.formatFractional;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(color: MedColors.surface2, borderRadius: BorderRadius.circular(10)),
      child: Row(
        spacing: 12,
        children: [
          Text(
            t == null ? '--:--' : DateFormat('HH:mm').format(t),
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text3),
          ),
          Expanded(
            child: Text(
              item.medicine?.name ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
          ),
          Text(qty, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2)),
        ],
      ),
    );
  }
}

/// C09 alt şerit: bilgi notu, "Kaydı sil" (yalnız ilaç alınmamış kayıtta) ve
/// "Eşleştir ve Sonlandır" (ilaç alınmış kayıt + hedef hasta seçiliyken).
/// İki eylem de onay ister.
class UrgentPatientFooter extends StatelessWidget {
  const UrgentPatientFooter({super.key, required this.notifier});

  final UrgentPatientNotifier notifier;

  void _confirmMatch(BuildContext context) {
    final l10n = context.l10n;
    final urgent = notifier.selectedUrgentPatient!;
    final target = notifier.selectedHospitalization!;
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.custom,
      customTitle: l10n.urgentPatientTermination_finalizeButton,
      customMessage: l10n.urgentPatient_matchConfirmMessage(
        _urgentCode(urgent),
        target.patient?.fullName ?? '—',
      ),
      confirmButtonText: l10n.urgentPatientTermination_finalizeButton,
      color: MedColors.red,
      iconData: PhosphorIcons.link(),
      onConfirm: () => notifier.submit(
        onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        onSuccess: () => MessageUtils.showSuccessSnackbar(context, l10n.common_operationSuccessMessage),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final l10n = context.l10n;
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.delete,
      onConfirm: () => notifier.deleteUrgentPatient(
        onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        onSuccess: () => MessageUtils.showSuccessSnackbar(context, l10n.common_operationSuccessMessage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final urgent = notifier.selectedUrgentPatient;
    final taken = urgent?.prescriptionItems?.isNotEmpty ?? false;
    final canDelete = urgent != null && !taken;
    final canMatch = urgent != null && taken && notifier.selectedHospitalization != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      decoration: _cardDecoration(),
      child: Row(
        spacing: 12,
        children: [
          Icon(PhosphorIcons.info(), size: 18, color: MedColors.text3),
          Expanded(
            child: Text(
              l10n.urgentPatient_footerNote,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
            ),
          ),
          MedButton(
            label: l10n.urgentPatient_deleteRecord,
            prefixIcon: Icon(PhosphorIcons.trash(), size: 18),
            size: MedButtonSize.lg,
            variant: MedButtonVariant.secondary,
            isLoading: notifier.isDeleting,
            isActive: canDelete,
            onPressed: () => _confirmDelete(context),
          ),
          MedButton(
            label: l10n.urgentPatientTermination_finalizeButton,
            prefixIcon: Icon(PhosphorIcons.link(), size: 18),
            size: MedButtonSize.lg,
            variant: MedButtonVariant.danger,
            isLoading: notifier.isSubmitting,
            isActive: canMatch,
            onPressed: () => _confirmMatch(context),
          ),
        ],
      ),
    );
  }
}
