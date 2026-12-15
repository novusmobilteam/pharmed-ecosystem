part of 'user_screen.dart';

class UserTableView extends StatelessWidget {
  const UserTableView({super.key, required this.onEdit});

  final Function(User user) onEdit;

  List<TableColumnDef<User>> _buildColumnDefs(BuildContext context, UserType type) {
    final isNormal = type == UserType.normal;

    return [
      TableColumnDef<User>(
        title: isNormal ? context.l10n.user_nationalIdColumnHeader : context.l10n.user_registrationNumberLabel,
        displayValue: (u) => u.registrationNumber ?? '-',
        cellBuilder: (u) => MedTableCell.mono(u.registrationNumber),
      ),
      // G11: ad soyad + e-posta tek sütunda.
      TableColumnDef<User>(
        title: context.l10n.user_fullNameColumn,
        flex: 1.6,
        displayValue: (u) => u.fullName,
        cellBuilder: (u) => MedTableCell.twoLine(u.fullName, u.email),
      ),
      TableColumnDef<User>(
        title: context.l10n.user_stationsColumn,
        displayValue: (u) => _stationsLabel(context, u),
      ),
      if (isNormal)
        TableColumnDef<User>(title: context.l10n.user_roleTypeLabel, displayValue: (u) => u.role?.name ?? '-')
      else
        TableColumnDef<User>(
          title: context.l10n.user_validUntilLabel,
          displayValue: (u) => u.validUntil.formattedDate,
          sortValue: (u) => u.validUntil,
          // Kalan gün rozeti (süresi yaklaşan / dolan vurgulu).
          cellBuilder: (u) {
            final days = u.validUntil?.difference(ServerClock.now()).inDays;
            return days == null ? null : RemainingDayChip(days: days);
          },
        ),
      TableColumnDef<User>(
        title: context.l10n.common_statusLabel,
        flex: 0.8,
        displayValue: (u) => u.status.label,
        cellBuilder: (u) => MedTableCell.badge(
          u.status.label,
          tone: u.status == Status.active ? MedTone.success : MedTone.neutral,
        ),
      ),
    ];
  }

  /// İstasyon özeti: bağlı istasyon yoksa "—", tek ise sayı yerine "1 istasyon".
  static String _stationsLabel(BuildContext context, User u) {
    final n = u.stationIds?.length ?? 0;
    return n == 0 ? '—' : context.l10n.user_stationCount(n.toString());
  }

  String _typeLabel(BuildContext context, UserType type) => switch (type) {
    UserType.normal => context.l10n.user_categoryNormalLabel,
    UserType.timeBased => context.l10n.user_categoryTimeBasedLabel,
    UserType.temporary => context.l10n.user_categoryTemporaryLabel,
  };

  @override
  Widget build(BuildContext context) {
    return Consumer<UserNotifier>(
      builder: (context, notifier, _) {
        const types = UserType.values;
        final type = notifier.selectedCategory;
        // Toplu "son geçerlilik tarihi" güncellemesi yalnızca süreli kullanıcılarda.
        final selectable = type == UserType.timeBased;

        return ManagerTableView<User>(
          // Tip değişince sütunlar değişir; sıralama/seçim state'i taşınmasın.
          key: ValueKey(type),
          columnDefs: _buildColumnDefs(context, type),
          rows: notifier.users,
          rowKey: (u) => u.id ?? identityHashCode(u),
          filters: [
            MedSegmentedButton(
              labels: [for (final t in types) _typeLabel(context, t)],
              counts: [for (final t in types) notifier.countOf(t)],
              selectedIndex: types.indexOf(type),
              onChanged: (i) => notifier.selectCategory(types[i]),
            ),
          ],
          onSearch: notifier.search,
          isLoading: notifier.isFetching,
          totalCount: notifier.currentTypeTotal,
          hasMore: notifier.hasMore,
          isLoadingMore: notifier.isLoadingMore,
          onLoadMore: notifier.loadMore,
          hasError: notifier.hasLoadError,
          onRetry: notifier.fetch,
          enablePdf: true,
          selectable: selectable,
          selectedKeys: selectable ? {for (final u in notifier.selectedUsers) u.id ?? identityHashCode(u)} : const {},
          onSelectionChanged: selectable
              ? (keys) => notifier.selectUsers({
                  for (final u in notifier.users)
                    if (keys.contains(u.id ?? identityHashCode(u))) u,
                })
              : null,
          onOpenDetail: onEdit,
          rowActions: [
            TableActionItem(icon: PhosphorIcons.pen(), tooltip: context.l10n.common_editTooltip, onPressed: onEdit),
            TableActionItem(
              icon: PhosphorIcons.trashSimple(),
              tooltip: context.l10n.common_deleteTooltip,
              color: Colors.red,
              onPressed: (user) => _onDelete(context, notifier, user),
            ),
          ],
        );
      },
    );
  }
}
