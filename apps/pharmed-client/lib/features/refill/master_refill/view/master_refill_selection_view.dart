import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/hardware/hardware.dart';
import '../../../../widgets/widgets.dart';
import '../notifier/master_refill_execution_notifier.dart';
import '../notifier/master_refill_selection_notifier.dart';

/// İstasyon geneli dolum seçimi: solda kabin şeridi + görüntülenen kabinin
/// iç yerleşimi, sağda tüm kabinlerin ilaç listesi.
class MasterRefillSelectionView extends ConsumerWidget {
  const MasterRefillSelectionView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(masterRefillSelectionNotifierProvider);
    final scope = selection.scope;
    final visible = selection.visibleAssignments;

    final selected = selection.selectedAssignments;
    final drawerCount = selected.map((a) => a.drawerUnit?.drawerSlot?.id ?? a.drawerUnit?.drawerSlotId).toSet().length;
    final cabinCount = selected.map(scope.cabinIdOf).whereType<int>().toSet().length;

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
          onDrawerTap: selection.toggleDrawer,
          onCellTap: (unit) {
            final id = unit.id;
            if (id != null) selection.toggleUnit(id);
          },
        ),
      ),
      right: CabinSelectionContentShell(
        // Sekmeler içerikleri kadar geniş (M01): sınırsız genişlik için Row.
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
        searchHint: context.l10n.intake_hint_searchMedicine,
        isEmpty: visible.isEmpty,
        emptyMessage: context.l10n.refill_hint_noMedicines,
        content: visible.isEmpty
            ? null
            : CabinAssignmentListView(
                items: visible,
                selectedItemIds: selection.selectedUnitIds,
                onToggle: selection.toggleUnit,
                selectedCellIds: selection.selectedSerumCellIds,
                onToggleCell: selection.toggleSerumTray,
                isAssignmentSelected: selection.isSelected,
                onToggleAssignment: selection.toggleAssignment,
                cabinLabelOf: scope.cabins.length > 1 ? scope.cabinNameOf : null,
                groups: scope.allGroups,
                showMiad: true,
              ),
        footerLeading: selected.isEmpty
            ? null
            : Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: context.l10n.cabinSelection_summaryItems('${selected.length}'),
                      style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                    ),
                    TextSpan(
                      text: ' · ${context.l10n.cabinSelection_summaryDrawers('$drawerCount')}'
                          ' · ${context.l10n.cabinSelection_summaryCabins('$cabinCount')}',
                    ),
                  ],
                ),
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
              ),
        footer: selection.canStart
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  MedButton(
                    label: context.l10n.cabinSelection_clearSelection,
                    variant: MedButtonVariant.secondary,
                    size: MedButtonSize.lg,
                    onPressed: selection.clearSelection,
                  ),
                  MedButton(
                    label: context.l10n.refill_action_start,
                    prefixIcon: Icon(PhosphorIcons.downloadSimple()),
                    size: MedButtonSize.lg,
                    variant: MedButtonVariant.primary,
                    onPressed: () => selection.startRefill(
                      onQueueReady: (jobs, skipped) {
                        ref.read(masterRefillExecutionNotifierProvider).start(jobs);
                      },
                      onFailed: (failure) => MessageUtils.showErrorSnackbar(context, failure.message(context)),
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}
