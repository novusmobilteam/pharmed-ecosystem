// features/unload_drawer/view/unload_drawer_selection_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/rx_operation_card/rx_operation_card_2.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../../widgets/widgets.dart';
import '../notifier/unload_drawer_notifier.dart';
import '../notifier/unload_drawer_state.dart';

class UnloadDrawerSelectionView extends ConsumerWidget {
  const UnloadDrawerSelectionView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(unloadDrawerNotifierProvider);
    final notifier = ref.read(unloadDrawerNotifierProvider.notifier);
    final scope = notifier.scope;

    final mode = state.mode ?? UnloadDrawerMode.drawer;
    final selectedIndex = mode == UnloadDrawerMode.drawer ? 0 : 1;

    final selection = switch (state) {
      UnloadDrawerSelection s => s,
      UnloadDrawerError(previousState: UnloadDrawerSelection s) => s,
      _ => null,
    };

    final isLoading = selection == null;
    final items = selection?.visibleMedicines ?? [];
    final selectedIds = selection?.selectedIds ?? const {};
    final isBoxMode = mode == UnloadDrawerMode.box;
    final hasReturnDrawer = notifier.viewedCabinHasReturnDrawer;

    return CabinOperationSelectionLayout(
      menu: menu,
      left: StationCabinSelectionPanel(
        subtitleOf: (cabin) => context.l10n.cabinSelection_drawerCount('${scope.groupsOf(cabin.id).length}'),
        cabins: scope.cabins,
        viewedCabinId: scope.viewedCabinId,
        onCabinTap: notifier.viewCabin,
        // Yalnızca bilgi: iade çekmecesinin kabin içindeki yeri görünür.
        interior: CabinOverviewSelectionPanel(
          key: ValueKey(scope.viewedCabinId),
          cabin: scope.viewedCabin,
          groups: scope.viewedGroups,
          selectedUnitIds: const {},
        ),
      ),
      right: CabinSelectionContentShell(
              // İade çekmecesi / iade kutusu sekmeleri aramayla aynı satırda (M14).
              extra: Row(
                children: [
                  MedSegmentedButton(
                    selectedIndex: selectedIndex,
                    labels: [context.l10n.unload_segment_returnDrawer, context.l10n.unload_segment_returnBox],
                    onChanged: (i) => notifier.switchMode(i == 0 ? UnloadDrawerMode.drawer : UnloadDrawerMode.box),
                  ),
                ],
              ),
              searchQuery: '',
              onSearchQueryChanged: notifier.onSearchChanged,
              showSearch: true,
              isLoading: isLoading,
              isEmpty: !isLoading && items.isEmpty,
              emptyMessage: isBoxMode
                  ? context.l10n.unload_hint_noBoxMedicineFound
                  : context.l10n.unload_hint_noDrawerMedicineFound,
              content: isLoading
                  ? null
                  : CabinOperationGrid(
                      singleColumnThreshold: 0,
                      maxColumns: 4,
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        final isSelected = item.id != null && selectedIds.contains(item.id);
                        final patientName = item.prescriptionItem?.hospitalization?.patient?.fullName;

                        return RxOperationCard2(
                          title: item.material?.name ?? '—',
                          subtitle:
                              '${(item.quantity ?? 0).formatFractional} '
                              '${item.material?.operationUnitLocalized(context) ?? context.l10n.common_defaultUnitFallback}'
                              '${patientName != null ? ' • $patientName' : ''}',
                          barcode: item.material?.barcode,
                          isSelected: isSelected,
                          showCheckbox: isBoxMode,
                          onTap: (isBoxMode && item.id != null) ? () => notifier.toggleItem(item.id!) : null,
                          note: RxCardNote(
                            label: context.l10n.unload_fieldReturnedBy,
                            text: item.returnUser?.fullName ?? '—',
                          ),
                        );
                      },
                    ),
              footer: selection == null
                  ? null
                  : isBoxMode
                  ? MedButton(
                      size: MedButtonSize.lg,
                      label: context.l10n.unload_action_completeBoxUnload,
                      isLoading: selection.isSubmitting,
                      onPressed: selection.canConfirm ? notifier.confirmBoxUnload : null,
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16.0,
                      children: [
                        if (!hasReturnDrawer)
                          Text(
                            context.l10n.unload_hint_noReturnDrawerInCabin,
                            style: MedTextStyles.bodySm(color: MedColors.amberText),
                          ),
                        MedButton(
                          size: MedButtonSize.lg,
                          label: context.l10n.unload_action_startDrawerUnload,
                          onPressed: hasReturnDrawer && selection.items.isNotEmpty
                              ? notifier.startDrawerUnload
                              : null,
                        ),
                      ],
                    ),
            ),
    );
  }
}
