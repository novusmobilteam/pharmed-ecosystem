part of 'urgent_patient_screen.dart';

/// C09 sağ sütun (HEDEF): eşleştirilecek gerçek yatışın aranıp seçildiği liste.
class _TargetPanel extends ConsumerStatefulWidget {
  const _TargetPanel({required this.notifier});

  final UrgentPatientNotifier notifier;

  @override
  ConsumerState<_TargetPanel> createState() => _TargetPanelState();
}

class _TargetPanelState extends ConsumerState<_TargetPanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(hospitalizationNotifierProvider).init(showTypeSelector: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hosp = ref.watch(hospitalizationNotifierProvider);
    final list = hosp.filteredHospitalizations;
    final selectedId = widget.notifier.selectedHospitalization?.id;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _eyebrow(l10n.urgentPatient_targetEyebrow),
          const SizedBox(height: 2),
          Text(
            l10n.urgentPatient_targetTitle,
            style: const TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          const SizedBox(height: 14),
          CabinOperationSearchField(onChanged: hosp.onSearchChanged, hintText: l10n.patientPicker_searchHint),
          const SizedBox(height: 12),
          Expanded(
            child: hosp.isLoading(hosp.fetchHospitalizationsOp)
                ? const Center(child: MedLoadingIndicator())
                : list.isEmpty
                ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final h = list[i];
                      return _TargetRow(
                        hospitalization: h,
                        isSelected: h.id == selectedId,
                        onTap: () => widget.notifier.selectHospitalization(h),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({required this.hospitalization, required this.isSelected, required this.onTap});

  final Hospitalization hospitalization;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final h = hospitalization;
    final name = h.patient?.fullName ?? '—';
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final room = h.bed?.room?.name ?? h.room?.name;
    final meta = [
      h.patient?.protocolNo,
      if (room != null && room.isNotEmpty) l10n.patientCard_room(room),
      if (h.admissionDate != null) l10n.urgentPatient_admittedAt(_dayTime(h.admissionDate)),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? MedColors.surface : MedColors.surface3,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text2,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        name,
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
                    ],
                  ),
                ),
                if (isSelected) DsStatusPill.tone(label: l10n.urgentPatient_selected, tone: MedTone.success),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
