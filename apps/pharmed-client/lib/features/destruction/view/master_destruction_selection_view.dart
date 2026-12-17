import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../widgets/widgets.dart';
import '../../../core/hardware/hardware.dart';

import '../notifier/master_destruction_execution_notifier.dart';
import '../notifier/master_destruction_selection_notifier.dart';

class MasterDestructionSelectionView extends ConsumerWidget {
  const MasterDestructionSelectionView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(masterDestructionSelectionNotifierProvider);
    final visible = selection.visibleAssignments;
    final scope = selection.scope;

    return CabinOperationSelectionLayout(
      isLoading: selection.isLoadingAssignments,
      menu: menu,
      left: StationCabinSelectionPanel(
        subtitleOf: (cabin) => context.l10n.cabinSelection_drawerCount('${scope.groupsOf(cabin.id).length}'),
        cabins: scope.cabins,
        viewedCabinId: scope.viewedCabinId,
        selectedCountByCabin: selection.selectedCountByCabin,
        onCabinTap: selection.viewCabin,
        interior: CabinOverviewSelectionPanel(
          key: ValueKey(scope.viewedCabinId),
          cabin: scope.viewedCabin,
          groups: scope.viewedGroups,
          assignments: selection.assignments,
          selectedUnitIds: selection.selectedUnitIds,
          onDrawerTap: selection.toggleDrawer,
          onCellTap: (unit) {
            final id = unit.id;
            if (id != null) selection.toggleUnit(id);
          },
          selectedCellIds: selection.selectedSerumCellIds,
          // Çoklu ilaçlı avadanlık / Açık Raf: ilaçlar pencereden ayrı seçilir.
          onSerumTrayTap: (shelf, tray) => onSerumTrayTapForSelection(
            context: context,
            groups: scope.viewedGroups,
            shelf: shelf,
            tray: tray,
            assignments: selection.assignments,
            onToggleTray: selection.toggleSerumTray,
            onToggle: selection.toggleAssignment,
            isSelected: selection.isSelected,
            canSelect: selection.canSelect,
          ),
        ),
      ),
      right: CabinSelectionContentShell(
        extra: Row(
          children: [
            StationCabinFilterBar(
              cabins: scope.cabins,
              selectedCabinId: scope.cabinFilter,
              onChanged: selection.setCabinFilter,
              totalCount: selection.assignments.length,
              countByCabin: scope.countByCabin(selection.assignments),
            ),
          ],
        ),
        onSearchQueryChanged: selection.onSearchChanged,
        searchQuery: selection.search,
        isEmpty: visible.isEmpty,
        emptyMessage: context.l10n.census_hint_noMedicines,
        content: visible.isEmpty ? null : _AssignmentGrid(items: visible, selection: selection),
        footerLeading: CabinSelectionSummary(selected: selection.selectedAssignments, cabinIdOf: scope.cabinIdOf),
        footer: CabinSelectionActions(
          startLabel: context.l10n.waste_action_destruction,
          startIcon: PhosphorIcons.trash(),
          startVariant: MedButtonVariant.danger,
          onClear: selection.selectedAssignments.isEmpty ? null : selection.clearSelection,
          onStart: selection.canStart
              ? () => selection.startDestruction(
                  onQueueReady: (jobs, skipped) {
                    ref.read(masterDestructionExecutionNotifierProvider).start(jobs);
                  },
                  onFailed: (failure) => MessageUtils.showErrorSnackbar(context, failure.message(context)),
                )
              : null,
        ),
      ),
    );
  }
}

/// İlaçlara göre gruplanmış göz kartları — yetki ve stok kuralı notifier'dan.
class _AssignmentGrid extends StatelessWidget {
  const _AssignmentGrid({required this.items, required this.selection});

  final List<MedicineAssignment> items;
  final MasterDestructionSelectionNotifier selection;

  @override
  Widget build(BuildContext context) {
    // Aynı ilacın gözleri yan yana gelsin — ilk görülme sırasıyla.
    final ordered = <MedicineAssignment>[];
    final seen = <int>{};
    for (final a in items) {
      final medicineId = a.medicine?.id;
      if (medicineId == null || !seen.add(medicineId)) continue;
      ordered.addAll(items.where((x) => x.medicine?.id == medicineId));
    }

    return CabinOperationGrid(
      maxColumns: 3,
      itemCount: ordered.length,
      itemBuilder: (context, i) {
        final a = ordered[i];
        final isAuthorized = selection.isAuthorized(a);

        final cabinName = selection.scope.cabins.length > 1 ? selection.scope.cabinNameOf(a) : null;

        return MedicineAssignmentCard(
          assignment: a,
          groups: selection.scope.allGroups,
          selected: selection.isSelected(a),
          onTap: selection.canSelect(a) ? () => selection.toggleAssignment(a) : null,
          isActive: isAuthorized,
          extra: [
            if (cabinName != null) MedChip(label: cabinName),
            if (!isAuthorized)
              MedChip(
                label: context.l10n.waste_hint_notAuthorized,
                background: MedColors.red,
                foreground: MedColors.redLight,
                showBorder: false,
              ),
          ],
        );
      },
    );
  }
}
