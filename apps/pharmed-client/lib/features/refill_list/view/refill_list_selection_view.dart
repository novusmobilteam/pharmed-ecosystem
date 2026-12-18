part of 'refill_list_view.dart';

class RefillListSelectionView extends StatelessWidget {
  const RefillListSelectionView({
    super.key,
    required this.menu,
    required this.selectionNotifier,
    required this.executionNotifier,
  });

  final MenuItem menu;
  final RefillListSelectionNotifier selectionNotifier;
  final RefillListExecutionNotifier executionNotifier;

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
              Expanded(
                flex: 4,
                child: _LeftPanel(key: Key('left-panel'), notifier: selectionNotifier),
              ),
              Expanded(
                flex: 11,
                child: _RightPanel(
                  key: Key('right-panel'),
                  selectionNotifier: selectionNotifier,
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

const _panelDecoration = BoxDecoration(
  color: MedColors.surface,
  borderRadius: BorderRadius.all(Radius.circular(16)),
  border: Border.fromBorderSide(BorderSide(color: MedColors.border)),
  boxShadow: [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
);

// M03 sol: "Dolum listeleri" + açıklama, Bekleyen / Tamamlanan (sayılı), kartlar.
class _LeftPanel extends StatelessWidget {
  const _LeftPanel({super.key, required this.notifier});

  final RefillListSelectionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      decoration: _panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.refillList_panelTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.refillList_panelSubtitle,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                ),
                const SizedBox(height: 12),
                DsSegment(
                  selectedIndex: notifier.selectedTypeIndex,
                  onChanged: notifier.selectType,
                  labels: [l10n.refillList_tab_waiting, l10n.refillList_tab_completed],
                  counts: [notifier.waitingLists.length, notifier.completedLists.length],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
              itemCount: notifier.visibleLists.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final list = notifier.visibleLists[index];
                return RefillListCard(
                  refillList: list,
                  isSelected: list.id != null && list.id == notifier.selectedList?.id,
                  onTap: () => notifier.selectRefillList(list),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// M03 sağ: liste başlığı + arama, kalem tablosu, alt çubuk.
class _RightPanel extends StatelessWidget {
  const _RightPanel({super.key, required this.selectionNotifier, required this.executionNotifier});

  final RefillListSelectionNotifier selectionNotifier;
  final RefillListExecutionNotifier executionNotifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = selectionNotifier.selectedList;
    final selectedCount = selectionNotifier.selectedItems.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: _panelDecoration,
      child: Builder(
        builder: (context) {
          if (selectionNotifier.isDetailLoading) return const Center(child: MedLoadingIndicator());
          if (item == null) {
            return EmptySelectionView(
              title: l10n.refillList_selectionEmptyTitle,
              description: l10n.refillList_selectionEmptyDescription,
              icon: PhosphorIcons.list(),
            );
          }
          final details = selectionNotifier.visibleDetails;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: 16,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          l10n.refillList_listTitle(item.id ?? 0),
                          style: const TextStyle(
                            fontFamily: MedFonts.sans,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        Text(
                          [
                            l10n.cabinSelection_summaryItems('${details.length}'),
                            item.user?.fullName,
                            item.date?.formattedDate,
                          ].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 320,
                    child: CabinOperationSearchField(
                      autofocus: false,
                      onChanged: selectionNotifier.onSearchChanged,
                      hintText: l10n.unload_hint_searchMedicine,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefillListTableView(
                  items: details,
                  selectedItems: selectionNotifier.selectedItems,
                  onToggle: selectionNotifier.selectItem,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 1, color: MedColors.border2),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          if (selectedCount > 0) ...[
                            TextSpan(
                              text: l10n.cabinSelection_summaryItems('$selectedCount'),
                              style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                            ),
                            TextSpan(text: ' ${l10n.intake_label_selectedSuffix} · '),
                          ],
                          TextSpan(text: l10n.refillList_targetInfoHint),
                        ],
                      ),
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
                    ),
                  ),
                  MedButton(
                    label: l10n.refill_action_start,
                    prefixIcon: Icon(PhosphorIcons.downloadSimple()),
                    size: MedButtonSize.lg,
                    onPressed: selectionNotifier.canStart
                        ? () => selectionNotifier.startFilling(
                            onQueueReady: (jobs, listId, skipped) => executionNotifier.start(
                              jobs,
                              fillingListId: listId,
                              skippedCount: skipped,
                              details: selectionNotifier.selectedItems,
                            ),
                            onFailed: (failure) => MessageUtils.showErrorSnackbar(context, failure.message(context)),
                          )
                        : null,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
