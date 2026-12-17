import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../widgets/widgets.dart';
import '../notifier/master_census_execution_notifier.dart';
import '../notifier/master_census_selection_notifier.dart';

class MasterCensusSelectionView extends ConsumerWidget {
  const MasterCensusSelectionView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(masterCensusSelectionNotifierProvider);
    final isDrawerMode = selection.censusMode == CensusMode.byDrawer;
    final isMedicineMode = selection.censusMode == CensusMode.byMedicine;
    final visible = selection.visibleAssignments;
    final scope = selection.scope;

    return CabinOperationSelectionLayout(
      isLoading: selection.isLoadingAssignments,
      menu: menu,
      flex: 3,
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
          onDrawerTap: isDrawerMode ? selection.toggleDrawer : null,
          wholeDrawerTap: isDrawerMode,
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
          ),
        ),
      ),
      right: CabinSelectionContentShell(
        extra: Row(
            spacing: 12.0,
            children: [
              MedSegmentedButton(
                  labels: [
                    context.l10n.census_mode_byMedicine,
                    context.l10n.census_mode_byDrawer,
                    context.l10n.census_mode_allCabin,
                  ],
                  selectedIndex: CensusMode.values.indexOf(selection.censusMode),
                onChanged: (index) => selection.setCensusMode(CensusMode.values[index]),
              ),
              Flexible(
                child: StationCabinFilterBar(
                  cabins: scope.cabins,
                  selectedCabinId: scope.cabinFilter,
                  onChanged: selection.setCabinFilter,
                  totalCount: selection.assignments.length,
                  countByCabin: scope.countByCabin(selection.assignments),
                ),
              ),
            ],
          ),
        onSearchQueryChanged: selection.onSearchChanged,
        searchQuery: selection.search,
        searchHint: context.l10n.intake_hint_searchMedicine,
        isEmpty: visible.isEmpty,
        emptyMessage: context.l10n.census_hint_noMedicines,
        content: visible.isEmpty
            ? null
            : CabinAssignmentListView(
                items: visible,
                selectedItemIds: selection.selectedUnitIds,
                onToggle: isMedicineMode ? selection.toggleUnit : null,
                selectedCellIds: selection.selectedSerumCellIds,
                onToggleCell: isMedicineMode ? selection.toggleSerumTray : null,
                isAssignmentSelected: isMedicineMode ? selection.isSelected : null,
                onToggleAssignment: isMedicineMode ? selection.toggleAssignment : null,
                cabinLabelOf: scope.cabins.length > 1 ? scope.cabinNameOf : null,
                groups: scope.allGroups,
              ),
        footerLeading: CabinSelectionSummary(selected: selection.selectedAssignments, cabinIdOf: scope.cabinIdOf),
        footer: CabinSelectionActions(
          startLabel: context.l10n.census_action_start,
          startIcon: PhosphorIcons.listChecks(),
          startVariant: MedButtonVariant.primary,
          onClear: selection.selectedAssignments.isEmpty ? null : selection.clearSelection,
          onStart: selection.canStart
              ? () => selection.startCensus(
                  onQueueReady: (jobs, skipped) {
                    ref.read(masterCensusExecutionNotifierProvider).start(jobs);
                  },
                  onFailed: (failure) => MessageUtils.showErrorSnackbar(context, failure.message(context)),
                )
              : null,
        ),
      ),
    );
  }
}
