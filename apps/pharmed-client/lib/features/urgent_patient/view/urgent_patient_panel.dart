part of 'urgent_patient_screen.dart';

/// C09 sol sütun: "Acil Hastalar" + kırmızı sayı rozeti, acil kayıt satırları.
class UrgentPatientPanel extends StatelessWidget {
  const UrgentPatientPanel({
    super.key,
    required this.urgentPatients,
    required this.selected,
    required this.isLoading,
    required this.onSelected,
  });

  final List<UrgentPatient> urgentPatients;
  final UrgentPatient? selected;
  final bool isLoading;
  final ValueChanged<UrgentPatient> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: _cardDecoration(),
      child: Column(
        spacing: 12.0,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.urgentPatientTermination_listTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              ),
              DsStatusPill.tone(label: '${urgentPatients.length}', tone: MedTone.error),
            ],
          ),
          Expanded(
            child: isLoading
                ? const Center(child: MedLoadingIndicator())
                : urgentPatients.isEmpty
                ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                : ListView.separated(
                    itemCount: urgentPatients.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final p = urgentPatients[i];
                      return _UrgentPatientListItem(
                        patient: p,
                        isSelected: selected?.id == p.id,
                        onTap: () => onSelected(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _UrgentPatientListItem extends StatelessWidget {
  const _UrgentPatientListItem({required this.patient, required this.isSelected, required this.onTap});

  final UrgentPatient patient;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = patient.prescriptionItems?.length ?? 0;
    final meta = [
      _dayTime(patient.admissionDate),
      patient.inpatientService?.name,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Material(
      color: isSelected ? MedColors.redLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? MedColors.red : MedColors.border, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            spacing: 14,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.transparent : MedColors.redLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(PhosphorIcons.siren(), size: 22, color: MedColors.red),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      l10n.urgentPatient_rowTitle(_urgentCode(patient)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        count > 0
                            ? DsStatusPill.tone(
                                label: '${l10n.urgentPatientTermination_medicineTakenChip} · $count',
                                tone: MedTone.success,
                              )
                            : DsStatusPill.tone(
                                label: l10n.urgentPatientTermination_medicineNotTakenChip,
                                tone: MedTone.neutral,
                              ),
                        DsStatusPill.tone(label: l10n.urgentPatient_recordOpen, tone: MedTone.info),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
