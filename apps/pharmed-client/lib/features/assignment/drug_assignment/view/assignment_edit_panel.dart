part of 'drug_assignment_view.dart';

// M16: tek sütun — göz kodu + başlık, Muadil / Tüm İlaçlar + arama, ilaç
// listesi (sayfalı), Min / Kritik / Maks seçicileri, hata şeridi, alt çubuk.
class _AssignmentEditPanel extends StatelessWidget {
  const _AssignmentEditPanel({required this.state, required this.notifier});

  final DrugAssignmentCellSelected state;
  final DrugAssignmentNotifier notifier;

  String _cellCode(BuildContext context) {
    final serum = _serumTargetLabel(context);
    if (serum != null) return serum;
    final group = state.selectedGroup;
    final unit = group.units.where((u) => u.id == state.target.unitId).firstOrNull;
    final slot = group.slot;
    final no = group.isKubik ? (slot.address ?? slot.orderNumber) : (slot.orderNumber ?? slot.address);
    return 'Ç${no ?? '?'} · ${compactUnitLabel(unit, kubik: group.isKubik)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = state.quantityError;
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
          Row(
            spacing: 14,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  _cellCode(context),
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 16, color: Colors.white),
                ),
              ),
              Flexible(
                child: Text(
                  state.isAssigned ? l10n.assignment_edit_titleEdit : l10n.assignment_edit_titleNew,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              ),
              DsStatusPill.tone(
                label: state.isAssigned ? l10n.assignment_edit_assignedCell : l10n.assignment_edit_unassignedCell,
                tone: state.isAssigned ? MedTone.info : MedTone.neutral,
              ),
            ],
          ),
          // Atanmış gözde mevcut ilaç göz önünde (M15'teki atanmış ilaç kartı gibi).
          if (state.isAssigned && state.assignment.medicine != null) ...[
            const SizedBox(height: 14),
            _CurrentAssignmentCard(assignment: state.assignment),
          ],
          const SizedBox(height: 16),
          Expanded(child: _MedicineSelectionPanel(state: state, notifier: notifier)),
          const SizedBox(height: 16),
          _QuantityFormPanel(state: state, notifier: notifier),
          if (error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(color: MedColors.redLight, borderRadius: BorderRadius.circular(12)),
              child: Row(
                spacing: 14,
                children: [
                  Icon(PhosphorIcons.xCircle(), size: 24, color: MedColors.redText),
                  Expanded(
                    child: Text(
                      _QuantityFormPanel.errorMessage(context, error),
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 16),
          Row(
            spacing: 12,
            children: [
              MedButton(
                label: l10n.assignment_edit_cancelButton,
                variant: MedButtonVariant.secondary,
                size: MedButtonSize.lg,
                onPressed: notifier.cancelEditing,
              ),
              const Spacer(),
              if (state.canDelete)
                MedButton(
                  label: l10n.assignment_edit_removeLink,
                  variant: MedButtonVariant.danger,
                  size: MedButtonSize.lg,
                  onPressed: notifier.deleteAssignment,
                ),
              MedButton(
                label: l10n.assignment_edit_saveButton,
                size: MedButtonSize.lg,
                onPressed: state.canSave ? notifier.saveAssignment : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrentAssignmentCard extends StatelessWidget {
  const _CurrentAssignmentCard({required this.assignment});

  final MedicineAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = assignment;
    final medicine = a.medicine!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border2),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(10)),
            child: Icon(PhosphorIcons.pill(), size: 22, color: MedColors.blue),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.fault_assignedMedicineLabel,
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, letterSpacing: 1, color: MedColors.text3),
                ),
                Text(
                  medicine.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (medicine.barcode != null)
                  Text(
                    medicine.barcode!,
                    style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text3),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text(
                  l10n.cabinAssignmentList_limitsColumn,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
                ),
                Text(
                  '${a.minQuantity.formatFractional} / ${a.criticalQuantity.formatFractional} / ${a.maxQuantity.formatFractional}',
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: MedColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

extension on _AssignmentEditPanel {
  /// Serum hedefinin yeri: "Raf N · A-n" ya da gözlere bölünmüş avadanlıkta
  /// "Raf N · A-n · Göz k" (#309). Serum dışı hedefte null.
  String? _serumTargetLabel(BuildContext context) {
    final cellId = state.target.cellId;
    if (cellId == null) return null;
    final location = state.groups.serumTrayLocation(cellId);
    if (location == null || location.tray.size.isOpenShelf) return null;
    return serumTargetTitle(context, location);
  }
}

class _MedicineSelectionPanel extends StatelessWidget {
  const _MedicineSelectionPanel({required this.state, required this.notifier});

  final DrugAssignmentCellSelected state;
  final DrugAssignmentNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = state.selectedPage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 16,
          children: [
            if (state.isAssigned)
              DsSegment(
                selectedIndex: state.listMode.index,
                onChanged: notifier.onListModeChanged,
                labels: [l10n.assignment_edit_equivalentMedicinesSegment, l10n.assignment_edit_allMedicinesSegment],
                // Sayı yalnızca açık sekmede ve servis bildiriyorsa (muadilde -1 gelebilir).
                counts: [
                  state.listMode == MedicineListMode.equivalent && page.totalCount >= 0 ? page.totalCount : null,
                  state.listMode == MedicineListMode.all && page.totalCount >= 0 ? page.totalCount : null,
                ],
              ),
            Expanded(
              child: CabinOperationSearchField(
                autofocus: false,
                onChanged: notifier.onSearchChanged,
                hintText: l10n.assignment_edit_searchHint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: MedColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: page.isLoading
                      ? const Center(child: MedLoadingIndicator())
                      : page.error != null
                      ? const EmptyStateWidget(variant: EmptyStateVariant.error, size: EmptyStateSize.compact)
                      : page.items.isEmpty
                      ? const EmptyStateWidget(variant: EmptyStateVariant.noResults, size: EmptyStateSize.compact)
                      : ListView.separated(
                          itemCount: page.items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: MedColors.border2),
                          itemBuilder: (context, index) {
                            final medicine = page.items[index];
                            return _MedicineListItem(
                              medicine: medicine,
                              isSelected: state.selectedDrug?.id == medicine.id,
                              isInCabin: notifier.isMedicineAlreadyInCabin(state, medicine),
                              onTap: () => notifier.onDrugSelected(medicine),
                            );
                          },
                        ),
                ),
                if (page.totalCount > 0 && page.totalPages > 0)
                  _PaginationBar(page: page, onPrevious: notifier.onPreviousPage, onNext: notifier.onNextPage),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MedicineListItem extends StatelessWidget {
  const _MedicineListItem({
    required this.medicine,
    required this.isSelected,
    required this.isInCabin,
    required this.onTap,
  });

  final Medicine medicine;
  final bool isSelected;
  final bool isInCabin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      medicine.name ?? '-',
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    if (medicine.barcode != null)
                      Text(
                        medicine.barcode!,
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text3),
                      ),
                  ],
                ),
              ),
              if (isInCabin) DsStatusPill.tone(label: context.l10n.assignment_edit_inCabinBadge, tone: MedTone.success),
              if (isSelected) Icon(PhosphorIcons.checkCircle(), size: 24, color: MedColors.blue),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({required this.page, required this.onPrevious, required this.onNext});

  final MedicinePageState page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, VoidCallback? onTap) => SizedBox(
      width: 40,
      height: 40,
      child: Material(
        color: MedColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: MedColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Icon(icon, size: 18, color: onTap == null ? MedColors.text4 : MedColors.text),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: MedColors.surface2,
        border: Border(top: BorderSide(color: MedColors.border2)),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              '${context.l10n.assignment_edit_resultCount('${page.totalCount}')} · '
              '${context.l10n.assignment_edit_pageIndicator(page.page + 1, page.totalPages)}',
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
            ),
          ),
          btn(PhosphorIcons.caretLeft(), page.hasPreviousPage ? onPrevious : null),
          btn(PhosphorIcons.caretRight(), page.hasNextPage ? onNext : null),
        ],
      ),
    );
  }
}

class _QuantityFormPanel extends StatelessWidget {
  const _QuantityFormPanel({required this.state, required this.notifier});

  final DrugAssignmentCellSelected state;
  final DrugAssignmentNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final medicine = state.selectedDrug ?? state.assignment.medicine;
    final suffix = medicine?.pieceUnitLabel ?? l10n.common_defaultUnitFallback;
    final error = state.quantityError;

    Widget field(String label, int? value, bool hasError, ValueChanged<int?> onChanged) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2)),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: hasError ? Border.all(color: MedColors.red, width: 1.5) : null,
            ),
            child: MedDoseStepper(
              type: DoseStepperType.compact,
              value: (value ?? 0).toDouble(),
              min: 0,
              step: 1,
              unit: suffix,
              title: label,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );

    return Row(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field(l10n.common_minLabel, state.minQty, _minHasError(error), notifier.onMinQtyChanged),
        field(l10n.common_criticalLabel, state.criticalQty, _criticalHasError(error), notifier.onCriticalQtyChanged),
        field(l10n.common_maxLabel, state.maxQty, _maxHasError(error), notifier.onMaxQtyChanged),
      ],
    );
  }

  bool _minHasError(AssignmentQuantityError? e) => switch (e) {
    AssignmentQuantityError.missing => state.minQty == null,
    AssignmentQuantityError.minNotPositive => true,
    _ => false,
  };

  bool _criticalHasError(AssignmentQuantityError? e) => switch (e) {
    AssignmentQuantityError.missing => state.criticalQty == null,
    AssignmentQuantityError.criticalOutOfRange => true,
    _ => false,
  };

  bool _maxHasError(AssignmentQuantityError? e) => switch (e) {
    AssignmentQuantityError.missing => state.maxQty == null,
    AssignmentQuantityError.maxBelowMin => true,
    _ => false,
  };

  static String errorMessage(BuildContext context, AssignmentQuantityError e) => switch (e) {
    AssignmentQuantityError.missing => context.l10n.assignment_edit_quantityMissingError,
    AssignmentQuantityError.minNotPositive => context.l10n.assignment_edit_minNotPositiveError,
    AssignmentQuantityError.maxBelowMin => context.l10n.assignment_edit_maxBelowMinError,
    AssignmentQuantityError.criticalOutOfRange => context.l10n.assignment_edit_criticalOutOfRangeError,
  };
}
