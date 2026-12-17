part of 'master_intake_view.dart';

class PatientSelectionView extends ConsumerStatefulWidget {
  const PatientSelectionView({
    super.key,
    this.onPatientSelected,
    this.onUrgentPatientCreated,
    this.onDeleteUrgentPatient,
    this.onFilterTypeChanged,
  });

  final ValueChanged<Hospitalization?>? onPatientSelected;

  /// Acil hasta oluşturulduğunda tetiklenir. [scope], hangi buton tetiklediyse
  /// ona göre free/allCabinMedicines. config.enableUrgentPatient=false ise
  /// hiç tetiklenmez (butonlar zaten gösterilmiyor).
  final void Function(Hospitalization patient, IntakeType type)? onUrgentPatientCreated;

  final VoidCallback? onDeleteUrgentPatient;
  final ValueChanged<PatientFilterType>? onFilterTypeChanged;

  @override
  ConsumerState<PatientSelectionView> createState() => _PatientSelectionViewState();
}

class _PatientSelectionViewState extends ConsumerState<PatientSelectionView> {
  @override
  void initState() {
    super.initState();

    final notifier = ref.read(patientSelection2NotifierProvider.notifier);

    notifier.setCallbacks(
      key: notifier.createUrgentPatientOp,
      onError: (msg) {
        if (!mounted) return;
        MessageUtils.showErrorSnackbar(context, msg);
      },
      onSuccess: (_) {
        if (notifier.urgentPatient != null) {
          widget.onUrgentPatientCreated!(notifier.urgentPatient!, notifier.intakeType);
        }
      },
    );

    notifier.setCallbacks(
      key: notifier.deleteUrgentPatientOp,
      onError: (msg) {
        if (!mounted) return;
        MessageUtils.showErrorSnackbar(context, msg);
      },
      onSuccess: (_) => widget.onDeleteUrgentPatient!(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(patientSelection2NotifierProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Builder(
        builder: (BuildContext context) {
          if (notifier.urgentPatient != null) {
            return _UrgentPatientCreatedCard(
              patient: notifier.urgentPatient!,
              isDeleting: notifier.isLoading(notifier.deleteUrgentPatientOp),
              onDelete: () => notifier.deleteUrgentPatient(),
            );
          } else {
            return _HospitalizationListView(
              notifier: notifier,
              onPatientSelected: widget.onPatientSelected,
              onFilterTypeChanged: widget.onFilterTypeChanged,
            );
          }
        },
      ),
    );
  }
}

class _UrgentPatientCreatedCard extends StatelessWidget {
  const _UrgentPatientCreatedCard({required this.patient, required this.isDeleting, required this.onDelete});

  final Hospitalization patient;
  final bool isDeleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.fill), size: 40, color: MedColors.red),
          const SizedBox(height: 12.0),
          Text(patient.patient?.fullName ?? '-', style: MedTextStyles.titleSm(), textAlign: TextAlign.center),
          const SizedBox(height: 8.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: MedSpacing.lg),
            child: Text(
              context.l10n.patientPicker_urgentPatientCardDescription,
              style: MedTextStyles.bodySm(color: MedColors.text3),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16.0),
          MedButton(
            label: context.l10n.common_deleteTooltip,
            variant: MedButtonVariant.error,
            isLoading: isDeleting,
            prefixIcon: const Icon(PhosphorIconsBold.trash),
            onPressed: isDeleting ? null : onDelete,
          ),
        ],
      ),
    );
  }
}

class _HospitalizationListView extends StatelessWidget {
  const _HospitalizationListView({required this.notifier, this.onPatientSelected, this.onFilterTypeChanged});

  final PatientSelectionNotifier2 notifier;
  final ValueChanged<Hospitalization?>? onPatientSelected;
  final ValueChanged<PatientFilterType>? onFilterTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // M10: başlık, kapsam sekmeleri, arama, filtre çipleri.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                context.l10n.myPatients_activeHospitalizationsPanelTitle,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              Row(
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DsSegment(
                        selectedIndex: notifier.selectedIndex,
                        onChanged: (index) => notifier.selectType(HospitalizationType.values.elementAt(index)),
                        labels: [
                          context.l10n.enumCore_patientFilterAll,
                          context.l10n.patientPicker_myPatientsToggleLabel,
                          context.l10n.patientPicker_otherServiceToggleLabel,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              CabinOperationSearchField(
                onChanged: notifier.onSearchChanged,
                hintText: context.l10n.patientPicker_searchHint,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Alımda iade/fire filtreleri anlamsız — yalnızca order zamanı filtreleri (M10).
                  for (final type in const [
                    PatientFilterType.all,
                    PatientFilterType.ordersDue,
                    PatientFilterType.upcoming,
                    PatientFilterType.overdue,
                  ])
                    DsFilterChip(
                      label: type.label,
                      selected: notifier.patientFilterType == type,
                      onTap: () {
                        notifier.selectFilterType(type);
                        onFilterTypeChanged?.call(type);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (notifier.isFetching)
          Expanded(child: Center(child: MedLoadingIndicator()))
        else
          Expanded(
            child: notifier.filteredHospitalizations.isEmpty
                ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ListView.separated(
                      itemCount: notifier.filteredHospitalizations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.sm),
                      itemBuilder: (context, index) {
                        final hosp = notifier.filteredHospitalizations[index];
                        final isUrgent = hosp.isUrgent;
                        final isRedirected = hosp.isRedirected;
                        final hospId = hosp.id;
                        bool isSelected = notifier.selectedHospitalization?.id == hospId;
                        if (isUrgent) {
                          return SizedBox.shrink();
                        }
                        final card = PatientSelectionCard(
                          hospitalization: hosp,
                          onTap: () {
                            notifier.selectHospitalization(hosp);
                            onPatientSelected?.call(notifier.selectedHospitalization);
                          },
                          showChevron: false,
                          isSelected: isSelected,
                          isRedirected: isRedirected,
                        );
                        // Diğer Servis: kartta fiziki servis görünür; hastanın
                        // yattığı servis ayrıca belirtilir.
                        final inpatientService = hosp.inpatientService?.name;
                        if (notifier.type != HospitalizationType.otherService || inpatientService == null) {
                          return card;
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            card,
                            Padding(
                              padding: const EdgeInsets.only(left: MedSpacing.md),
                              child: Row(
                                spacing: 4,
                                children: [
                                  Icon(PhosphorIcons.bed(), size: 14, color: MedColors.amberText),
                                  Flexible(
                                    child: Text(
                                      context.l10n.patientPicker_inpatientServiceLabel(inpatientService),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: MedTextStyles.bodySm(color: MedColors.amberText, weight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
          ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          child: Row(
            spacing: 8.0,
            children: [
              Expanded(
                flex: 2,
                child: MedButton(
                  fullWidth: true,
                  isLoading:
                      notifier.isLoading(notifier.createUrgentPatientOp) && notifier.intakeType == IntakeType.free,
                  label: context.l10n.medicine_checkboxIndependentMaterial,
                  variant: MedButtonVariant.success,
                  size: MedButtonSize.md,
                  onPressed: () => notifier.createUrgentPatient(IntakeType.free),
                ),
              ),
              if (notifier.canCreateUrgentPatient)
                Expanded(
                  flex: 3,
                  child: MedButton(
                    fullWidth: true,
                    size: MedButtonSize.md,
                    isLoading:
                        notifier.isLoading(notifier.createUrgentPatientOp) && notifier.intakeType == IntakeType.urgent,
                    label: context.l10n.patientPicker_createUrgentPatientButton,
                    variant: MedButtonVariant.error,
                    prefixIcon: const Icon(PhosphorIconsBold.plus),
                    onPressed: () => notifier.createUrgentPatient(IntakeType.urgent),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
