part of 'master_intake_view.dart';

class MasterIntakeSelectionView extends StatelessWidget {
  const MasterIntakeSelectionView({
    super.key,
    required this.stationContext,
    required this.notifier,
    required this.intakeSelectionNotifier,
    required this.executionNotifier,
  });

  final StationCabinsContext stationContext;
  final PatientSelectionNotifier2 notifier;
  final MasterIntakeSelectionNotifier intakeSelectionNotifier;
  final MasterIntakeExecutionNotifier executionNotifier;

  @override
  Widget build(BuildContext context) {
    final menu = stationContext.menu;
    return Column(
      spacing: 16.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenTitle(menu: menu),
        Expanded(
          child: Row(
            spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: PatientSelectionView(
                  onPatientSelected: (hosp) => intakeSelectionNotifier.onPatientSelected(hosp),
                  onUrgentPatientCreated: (hosp, type) => intakeSelectionNotifier.onUrgentPatientCreated(hosp, type),
                  onDeleteUrgentPatient: () => intakeSelectionNotifier.onUrgentPatientDeleted(),
                  onFilterTypeChanged: (value) => intakeSelectionNotifier.setPatientFilter(value),
                ),
              ),
              Expanded(
                flex: 11,
                child: RightPanel(
                  notifier: notifier,
                  intakeSelectionNotifier: intakeSelectionNotifier,
                  executionNotifier: executionNotifier,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RightPanel extends StatelessWidget {
  const RightPanel({
    super.key,
    required this.notifier,
    required this.intakeSelectionNotifier,
    required this.executionNotifier,
  });

  final PatientSelectionNotifier2 notifier;
  final MasterIntakeSelectionNotifier intakeSelectionNotifier;
  final MasterIntakeExecutionNotifier executionNotifier;

  @override
  Widget build(BuildContext context) {
    final hosp = notifier.selectedHospitalization;
    final urgent = notifier.urgentPatient;

    final awaitingWitness = intakeSelectionNotifier.selectedItems.isNotEmpty &&
        intakeSelectionNotifier.hasMissingWitness &&
        !intakeSelectionNotifier.isOverdueSelectionLocked;

    final l10n = context.l10n;
    final selectedCount = intakeSelectionNotifier.selectedItems.length;
    final tabIndex = intakeSelectionNotifier.freeDrugStatus ? 2 : intakeSelectionNotifier.orderStatusIndex;

    void onTab(int i) {
      final n = intakeSelectionNotifier;
      if (i == 2) {
        if (!n.freeDrugStatus) n.toggleFreeDrugStatus();
        return;
      }
      if (n.freeDrugStatus) n.toggleFreeDrugStatus();
      if (n.orderStatusIndex != i) n.toggleOrderlessStatus();
    }

    // M10: tek beyaz panel — hasta kartı, Order'lı / Order'sız / Serbest İlaç
    // sekmeleri, kalem kartları, altta "n kalem seçildi" + başlat.
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hosp != null) ...[
            PatientDetailHeader(hospitalization: hosp, margin: EdgeInsets.zero),
            const SizedBox(height: 14),
            Row(
              children: [
                DsSegment(
                  labels: [
                    l10n.patientPicker_orderedToggleLabel,
                    l10n.patientPicker_orderlessToggleLabel,
                    l10n.intake_tab_free,
                  ],
                  // Sayı yalnızca açık sekmede bilinir (kalemler sekme değişince çekilir).
                  counts: [
                    for (var i = 0; i < 3; i++)
                      i == tabIndex && !intakeSelectionNotifier.isLoading(intakeSelectionNotifier.fetchIntakeItemsOp)
                          ? intakeSelectionNotifier.intakeItems.length
                          : null,
                  ],
                  selectedIndex: tabIndex,
                  onChanged: onTab,
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (urgent != null) ...[
            _UrgentHospitalizationInfo(key: Key(urgent.toString()), urgent: urgent),
            const SizedBox(height: 14),
          ],
          Expanded(child: IntakeItemsListView(notifier: intakeSelectionNotifier)),
          if (hosp != null || urgent != null) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1, color: MedColors.border2),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: selectedCount == 0
                      ? const SizedBox.shrink()
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l10n.cabinSelection_summaryItems('$selectedCount'),
                                style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                              ),
                              TextSpan(text: ' ${l10n.intake_label_selectedSuffix}'),
                            ],
                          ),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
                        ),
                ),
                // Şahit bekleyen seçimde buton gizlenmez: "Şahit girişi gerekli"
                // yazar ve şahit girişi yapılana kadar pasif kalır.
                MedButton(
                  label: awaitingWitness ? l10n.intake_hint_witnessRequired : l10n.intake_action_start,
                  prefixIcon: Icon(awaitingWitness ? PhosphorIcons.user() : PhosphorIcons.uploadSimple()),
                  size: MedButtonSize.lg,
                  onPressed: intakeSelectionNotifier.canStart
                      ? () => _onStartIntakePressed(context, intakeSelectionNotifier, executionNotifier)
                      : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _UrgentHospitalizationInfo extends StatelessWidget {
  const _UrgentHospitalizationInfo({super.key, required this.urgent});

  final Hospitalization urgent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: MedColors.redLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MedColors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(color: MedColors.surface, shape: BoxShape.circle),
            child: Icon(PhosphorIcons.siren(), size: 24, color: MedColors.red),
          ),
          Expanded(
            child: Text(
              urgent.patient?.fullName ?? '',
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: MedColors.redText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IntakeItemsListView extends StatelessWidget {
  const IntakeItemsListView({super.key, required this.notifier});

  final MasterIntakeSelectionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    (String, String) emptyStateTexts(BuildContext context, IntakeType type) => switch (type) {
      IntakeType.ordered => (
        context.l10n.emptyState_noPrescriptionTitle,
        context.l10n.emptyState_noPrescriptionDescription,
      ),
      IntakeType.orderless => (
        context.l10n.emptyState_noOrderlessMedicineTitle,
        context.l10n.emptyState_noOrderlessMedicineDescription,
      ),
      IntakeType.free => (
        context.l10n.emptyState_noFreeMedicineTitle,
        context.l10n.emptyState_noFreeMedicineDescription,
      ),
      IntakeType.urgent => (
        context.l10n.emptyState_noUrgentMedicineTitle,
        context.l10n.emptyState_noUrgentMedicineDescription,
      ),
    };

    if (notifier.isLoading(notifier.fetchIntakeItemsOp)) {
      return Center(child: MedLoadingIndicator());
    }
    if (notifier.hospitalization == null) {
      return EmptySelectionView(
        title: context.l10n.common_noPatientSelectedEmptyTitle,
        description: context.l10n.intake_selectionEmptyDescription,
      );
    }

    if (notifier.intakeItems.isEmpty) {
      final (title, subtitle) = emptyStateTexts(context, notifier.intakeType);

      return NoDataView(title: title, subtitle: subtitle, iconData: PhosphorIcons.receiptX());
    }

    return ListView.separated(
      itemCount: notifier.intakeItems.length,
      separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final item = notifier.intakeItems.elementAt(index);

        if (notifier.intakeType == IntakeType.ordered) {
          return IntakeOrderedItemCard(key: Key(item.id.toString()), notifier: notifier, item: item);
        } else {
          return IntakeOrderlessItemCard(key: Key(item.id.toString()), notifier: notifier, item: item);
        }
      },
    );
  }
}

/// Bir kalem için şahit girişi akışını başlatır — ordered ve orderless
/// kartlarının ortak kullandığı tek nokta. Oturumda zaten uygun bir şahit
/// varsa (resolveExistingWitness) dialog açmadan otomatik atar, yoksa
/// giriş dialog'unu açar.
void openIntakeWitnessDialog(BuildContext context, MasterIntakeSelectionNotifier notifier, IntakeItem item) {
  final existing = notifier.resolveExistingWitness(item);
  if (existing != null) {
    notifier.addWitness(item.id, existing);
    MessageUtils.showInfoSnackbar(context, context.l10n.witnessDialog_autoAssigned(existing.fullName));
    return;
  }

  final witnessContext = notifier.witnessContextOf(item);
  showMedDialog<bool>(
    context: context,
    builder: (_) => WitnessLoginView(
      witnesses: witnessContext.witnesses,
      selectedWitness: witnessContext.witness,
      subtitle: item.medicine?.name,
      onWitnessLoggedIn: (user) => notifier.addWitness(item.id, user),
    ),
  );
}

Future<void> _onStartIntakePressed(
  BuildContext context,
  MasterIntakeSelectionNotifier selection,
  MasterIntakeExecutionNotifier execution,
) async {
  // Yetkili kullanıcı zamanı geçmiş kalemleri alıyorsa önce açıklama topla.
  if (selection.requiresOverdueDescription) {
    final descriptions = await showOverdueDescriptionDialog(
      context,
      items: selection.selectedItems,
      hospitalization: selection.hospitalization,
    );
    if (descriptions == null || !context.mounted) return; // iptal
    selection.setOverdueDescriptions(descriptions);
  }

  await showMedDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => IntakeCheckDialog(
      onQueueReady: (jobs, plans) {
        execution.start(
          jobs,
          plans: plans,
          intakeType: selection.intakeType,
          hospitalizationId: selection.hospitalization?.id,
          hospitalization: selection.hospitalization,
          overdueDescriptions: selection.overdueDescriptions,
        );
      },
    ),
  );
}
