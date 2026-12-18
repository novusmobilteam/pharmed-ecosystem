import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import '../../../../widgets/widgets.dart';
import '../notifier/master_unload_execution_notifier.dart';
import '../notifier/master_unload_selection_notifier.dart';

class MasterUnloadSelectionView extends ConsumerWidget {
  const MasterUnloadSelectionView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(masterUnloadSelectionNotifierProvider);
    final items = selection.visibleAssignments;
    final scope = selection.scope;

    SearchDataSource<Medicine> equivalentsSource(int medicineId) => (skip, take, search) async {
      final result = await ref
          .read(getEquivalentMedicinesUseCaseProvider)
          .execute(
            medicineId,
            params: PagedQueryParams(skip: skip, take: take, searchQuery: search),
          );
      return result.when(ok: Result.ok, error: Result.error);
    };

    SearchDataSource<Medicine> allMedicinesSource() => (skip, take, search) async {
      final result = await ref
          .read(getMedicinesUseCaseProvider)
          .call(PagedQueryParams(skip: skip, take: take, searchQuery: search));
      return result.when(ok: Result.ok, error: Result.error);
    };

    void showSuccess() {
      if (context.mounted) MessageUtils.showSuccessSnackbar(context, context.l10n.common_operationSuccessMessage);
    }

    void showFailure(String? message) {
      if (context.mounted) MessageUtils.showErrorSnackbar(context, message);
    }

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
        searchQuery: selection.search,
        onSearchQueryChanged: selection.onSearchChanged,
        searchHint: context.l10n.unload_hint_searchMedicine,
        isEmpty: items.isEmpty,
        emptyMessage: context.l10n.unload_hint_noMedicineFound,
        content: items.isEmpty
            ? null
            : CabinAssignmentListView(
                items: items,
                selectedItemIds: selection.selectedUnitIds,
                onToggle: selection.toggleUnit,
                selectedCellIds: selection.selectedSerumCellIds,
                onToggleCell: selection.toggleSerumTray,
                isAssignmentSelected: selection.isSelected,
                onToggleAssignment: selection.toggleAssignment,
                cabinLabelOf: scope.cabins.length > 1 ? scope.cabinNameOf : null,
                groups: scope.allGroups,
                onDelete: (assignment) => MessageUtils.showConfirmDeleteDialog(
                  context: context,
                  itemName: assignment.medicine?.name,
                  onConfirm: () =>
                      selection.deleteAssignment(assignment, onSuccess: showSuccess, onFailed: showFailure),
                ),
                onReplace: (assignment) async {
                  final medicineId = assignment.medicine?.id;
                  if (medicineId == null) return;

                  final selected = await SelectionDialog.showWithFallback<Medicine>(
                    context,
                    title: context.l10n.unload_replaceMedicine_dialogTitle,
                    primaryDataSource: equivalentsSource(medicineId),
                    secondaryDataSource: allMedicinesSource(),
                    secondaryToggleLabel: context.l10n.unload_replaceMedicine_allMedicinesButton,
                    labelBuilder: (m) => m.name,
                  );
                  if (selected == null || !context.mounted) return;

                  selection.replaceAssignment(assignment, selected, onSuccess: showSuccess, onFailed: showFailure);
                },
              ),
        footerLeading: CabinSelectionSummary(selected: selection.selectedAssignments, cabinIdOf: scope.cabinIdOf),
        footer: CabinSelectionActions(
          startLabel: context.l10n.unload_action_start,
          startIcon: PhosphorIcons.uploadSimple(),
          startVariant: MedButtonVariant.primary,
          onClear: selection.selectedAssignments.isEmpty ? null : selection.clearSelection,
          onStart: selection.canStart
              ? () => selection.startUnload(
                  onQueueReady: (jobs, skipped) {
                    ref.read(masterUnloadExecutionNotifierProvider).start(jobs);
                  },
                  onFailed: (failure) => MessageUtils.showErrorSnackbar(context, failure.message(context)),
                )
              : null,
        ),
      ),
    );
  }
}
