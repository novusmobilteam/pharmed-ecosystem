part of 'master_waste_view.dart';

class MasterWasteSelectionView2 extends StatelessWidget {
  const MasterWasteSelectionView2({super.key, required this.menu, required this.notifier});

  final MenuItem menu;
  final MasterWasteNotifier notifier;

  @override
  Widget build(BuildContext context) {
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
              Expanded(flex: 4, child: _LeftPanel(notifier)),
              Expanded(flex: 11, child: _RightPanel(notifier)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeftPanel extends StatelessWidget {
  const _LeftPanel(this.notifier);

  final MasterWasteNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return HospitalizationPanel(
      cellBuilder: (hosp) {
        final hospId = hosp.id;
        bool isSelected = notifier.selectedHospitalization?.id == hospId;
        return PatientSelectionCard(
          hospitalization: hosp,
          onTap: () => notifier.selectHospitalization(hosp),
          showChevron: false,
          isSelected: isSelected,
        );
      },
      onTypeChanged: () => notifier.clearSelection(),
    );
  }
}

class _RightPanel extends StatelessWidget {
  const _RightPanel(this.notifier);

  final MasterWasteNotifier notifier;

  // M13: tek beyaz panel — hasta kartı, "Fire / imha edilebilir ilaçlar"
  // başlığı, ilaç grubu kartları.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hosp = notifier.selectedHospitalization;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Builder(
        builder: (context) {
          if (notifier.isLoading(notifier.fetchDisposablesOp)) return const Center(child: MedLoadingIndicator());
          if (hosp == null) {
            return EmptySelectionView(
              title: l10n.common_noPatientSelectedEmptyTitle,
              description: l10n.wastage_selectionEmptyDescription,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PatientDetailHeader(key: ValueKey(hosp.id), hospitalization: hosp, margin: EdgeInsets.zero),
              const SizedBox(height: 16),
              Text(
                l10n.waste_listTitle,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              Text(
                l10n.waste_listHint,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: notifier.disposables.isEmpty
                    ? NoDataView(
                        title: l10n.waste_noWastableDrugs,
                        subtitle: l10n.waste_selectPatient,
                        iconData: PhosphorIcons.trash(),
                      )
                    : _DisposablesListView(notifier),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DisposablesListView extends StatelessWidget {
  const _DisposablesListView(this.notifier);

  final MasterWasteNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        final groups = notifier.groups;
        if (groups.isEmpty) return Center(child: EmptyStateWidget(variant: EmptyStateVariant.noData));
        return ListView.separated(
          itemCount: groups.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _MedicineGroupCard(key: ValueKey(groups[index].name), notifier: notifier, group: groups[index]),
        );
      },
    );
  }
}

class _MedicineGroupCard extends StatelessWidget {
  const _MedicineGroupCard({super.key, required this.notifier, required this.group});

  final MasterWasteNotifier notifier;
  final WasteMedicineGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final headerItem = group.items.first;
    final hasSelection = group.hasSelection(notifier.selectedItemIds);
    final isWastageSubmitting = notifier.isGroupSubmitting(group.name, DisposeType.wastage);
    final isDestructionSubmitting = notifier.isGroupSubmitting(group.name, DisposeType.destruction);
    final isLocked = notifier.isSubmitting;

    final selectedItems = group.items.where((i) => notifier.selectedItemIds.contains(i.id)).toList();
    final itemsMissingWitness = selectedItems
        .where((i) => notifier.needsWitness(i) && i.witnessContext.witness == null)
        .toList();
    final missingWitness = itemsMissingWitness.isNotEmpty;
    final witnessTarget = itemsMissingWitness.firstOrNull ?? headerItem;
    final witness = headerItem.witnessContext.witness;
    final anyNeedsWitness = group.items.any(notifier.needsWitness);

    // Başlık sağı: şahit durumu (M13).
    final Widget witnessPill = witness != null
        ? DsStatusPill.tone(label: l10n.intake_label_witnessName(witness.fullName), tone: MedTone.success)
        : missingWitness
        ? MedButton(
            label: l10n.intake_action_enterWitness,
            prefixIcon: Icon(PhosphorIcons.user(), size: 16),
            variant: MedButtonVariant.secondary,
            size: MedButtonSize.sm,
            onPressed: () => _openWitnessDialog(context, notifier, witnessTarget),
          )
        : DsStatusPill.tone(
            label: anyNeedsWitness ? l10n.intake_hint_witnessRequired : l10n.waste_hint_witnessNotRequired,
            tone: anyNeedsWitness ? MedTone.warning : MedTone.neutral,
          );

    void submit(DisposeType type) => notifier.disposeGroup(
      group,
      type,
      // [SWREQ-PRN-095] Fiş hatası fire/imha kaydını etkilemez, yalnızca bildirilir.
      onReceiptFailed: (reason) {
        if (context.mounted) MessageUtils.showErrorSnackbar(context, reason.message(context));
      },
    );
    final canDispose = hasSelection && !isLocked && !missingWitness;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: hasSelection ? MedColors.blue : MedColors.border, width: hasSelection ? 1.5 : 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            constraints: const BoxConstraints(minHeight: 52),
            decoration: const BoxDecoration(
              color: MedColors.surface2,
              border: Border(bottom: BorderSide(color: MedColors.border2)),
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    group.name,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                witnessPill,
              ],
            ),
          ),
          for (final item in group.items) _DisposableItemRow(notifier: notifier, item: item),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 10,
              children: [
                MedButton(
                  label: isWastageSubmitting ? l10n.common_loadingEllipsis : l10n.waste_action_wastage,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.fire()),
                  isLoading: isWastageSubmitting,
                  onPressed: canDispose ? () => submit(DisposeType.wastage) : null,
                ),
                MedButton(
                  label: isDestructionSubmitting ? l10n.common_loadingEllipsis : l10n.waste_action_destruction,
                  variant: MedButtonVariant.danger,
                  prefixIcon: Icon(PhosphorIcons.trash()),
                  isLoading: isDestructionSubmitting,
                  onPressed: canDispose ? () => submit(DisposeType.destruction) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisposableItemRow extends StatelessWidget {
  const _DisposableItemRow({required this.notifier, required this.item});

  final MasterWasteNotifier notifier;
  final DisposableItem item;

  @override
  Widget build(BuildContext context) {
    final isSelected = notifier.isSelected(item.id);
    final isLocked = notifier.isSubmitting;
    final dose = item.medicine?.prescriptionDoseText(context, item.dosePiece) ?? item.dosePiece.formatFractional;
    final performer = item.lastMovement?.performedBy?.fullName;

    return InkWell(
      onTap: isLocked ? null : () => notifier.toggleItem(item.id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: isSelected ? MedColors.blueLight : null,
        child: Row(
          spacing: 14,
          children: [
            MedCheckbox(
              value: isSelected,
              onChanged: isLocked ? null : (_) => notifier.toggleItem(item.id),
              size: MedCheckboxSize.md,
            ),
            Text(
              item.time == null ? '—' : DateFormat('dd.MM · HH:mm').format(item.time!),
              style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text2),
            ),
            Expanded(
              child: Text(
                [
                  context.l10n.waste_label_applied(dose),
                  if (performer != null && performer.trim().isNotEmpty) performer,
                ].join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text),
              ),
            ),
            // Ölçü birimli ilaçta miktar order'a sabit: yalnızca hacim (#301).
            if (notifier.isFixedAmount(item.id))
              SizedBox(
                width: 160,
                child: Text(
                  _fixedAmountText(item),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              )
            else
              SizedBox(
                width: 160,
                child: MedDoseStepper(
                  type: DoseStepperType.compact,
                  value: notifier.amountFor(item.id).toDouble(),
                  min: 0.01,
                  max: notifier.maxAmountFor(item.id).toDouble(),
                  onChanged: (v) =>
                      notifier.updateAmount(item.id, v, onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg)),
                  unit: item.medicine?.operationUnitLocalized(context) ?? '',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ölçü birimli ilacın sabit fire/imha miktarı: "40 ml" (#301).
String _fixedAmountText(DisposableItem item) {
  final total = item.medicine?.prescriptionTotal(item.dosePiece);
  return total == null ? item.dosePiece.formatFractional : '${total.value} ${total.unit}';
}

void _openWitnessDialog(BuildContext context, MasterWasteNotifier notifier, DisposableItem item) {
  final existing = notifier.resolveExistingWitness(item);
  if (existing != null) {
    notifier.addWitness(item.id, existing);
    MessageUtils.showInfoSnackbar(context, context.l10n.witnessDialog_autoAssigned(existing.fullName));
    return;
  }

  showMedDialog<bool>(
    context: context,
    builder: (_) => WitnessLoginView(
      witnesses: item.witnessContext.witnesses,
      selectedWitness: item.witnessContext.witness,
      subtitle: item.medicine?.name,
      onWitnessLoggedIn: (user) => notifier.addWitness(item.id, user),
    ),
  );
}
