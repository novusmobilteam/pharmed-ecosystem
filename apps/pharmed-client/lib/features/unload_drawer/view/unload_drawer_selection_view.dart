// features/unload_drawer/view/unload_drawer_selection_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
                    counts: [if (mode == UnloadDrawerMode.drawer) items.length else null, if (isBoxMode) items.length else null],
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
              // M14: dokunmatik tablo — İlaç (+ yatış), Miktar, İade eden,
              // İade tarihi, Durum. Kutu modunda satır seçilir ("Alındı").
              content: isLoading
                  ? null
                  : MedTouchTable<ReturnDrawerMedicine>(
                      rows: items,
                      rowKey: (item) => item.id ?? identityHashCode(item),
                      selectable: isBoxMode,
                      selectedKeys: selectedIds.cast<Object>().toSet(),
                      onSelectionChanged: (next) {
                        final current = selectedIds.cast<Object>().toSet();
                        for (final k in {...next.difference(current), ...current.difference(next)}) {
                          if (k is int) notifier.toggleItem(k);
                        }
                      },
                      onRowTap: isBoxMode
                          ? (item) {
                              if (item.id != null) notifier.toggleItem(item.id!);
                            }
                          : null,
                      footerLabel: context.l10n.cabinAssignmentList_footer('${items.length}'),
                      columns: [
                        MedColumn(
                          id: 'medicine',
                          title: context.l10n.cabinAssignmentList_medicineColumn,
                          flex: 3,
                          cellBuilder: (_, item) {
                            final patient = item.prescriptionItem?.hospitalization?.patient?.fullName;
                            return MedTableCell.twoLine(
                              item.material?.name ?? '—',
                              patient == null ? item.material?.barcode : context.l10n.unload_label_hospitalization(patient),
                            );
                          },
                        ),
                        MedColumn(
                          id: 'quantity',
                          title: context.l10n.unload_column_quantity,
                          width: 110,
                          align: MedColumnAlign.end,
                          cellBuilder: (_, item) => MedTableCell.number((item.quantity ?? 0).formatFractional),
                        ),
                        MedColumn(
                          id: 'returnedBy',
                          title: context.l10n.unload_fieldReturnedBy,
                          flex: 1.6,
                          cellBuilder: (_, item) => MedTableCell.text(item.returnUser?.fullName, emphasized: false),
                        ),
                        MedColumn(
                          id: 'date',
                          title: context.l10n.unload_column_returnDate,
                          width: 170,
                          cellBuilder: (_, item) => MedTableCell.mono(
                            item.returnDate == null ? null : DateFormat('dd.MM · HH:mm').format(item.returnDate!),
                          ),
                        ),
                        MedColumn(
                          id: 'status',
                          title: context.l10n.unload_column_status,
                          width: 140,
                          cellBuilder: (_, item) => item.id != null && selectedIds.contains(item.id)
                              ? MedTableCell.badge(context.l10n.unload_status_taken, tone: MedTone.success)
                              : MedTableCell.badge(
                                  isBoxMode ? context.l10n.unload_status_inBox : context.l10n.unload_status_inDrawer,
                                  tone: MedTone.neutral,
                                ),
                        ),
                      ],
                    ),
              footerLeading: !isBoxMode || items.isEmpty
                  ? null
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: context.l10n.unload_label_takenCount('${selectedIds.length}', '${items.length}'),
                            style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                          ),
                          TextSpan(text: ' ${context.l10n.unload_label_takenSuffix}'),
                        ],
                      ),
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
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
