part of 'role_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier});

  final RoleNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ManagerTableView<Role>(
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (role) => role.id ?? identityHashCode(role),
      onSearch: notifier.search,
      isLoading: notifier.isFetching || notifier.isDeleting,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      enablePdf: true,
      // Sistem rolleri (type != null) düzenlenemez.
      onOpenDetail: (role) {
        if (role.type == null) notifier.openPanel(item: role);
      },
      rowActions: [
        TableActionItem(
          icon: PhosphorIcons.pen(),
          tooltip: context.l10n.common_editTooltip,
          onPressed: (role) => notifier.openPanel(item: role),
          isVisible: (role) => role.type == null,
        ),
        TableActionItem(
          icon: PhosphorIcons.trash(),
          tooltip: context.l10n.common_deleteTooltip,
          color: Colors.red,
          onPressed: (role) => notifier.deleteRole(role, successMessage: context.l10n.role_deleteSuccessMessage),
          isVisible: (role) => role.type == null,
        ),
      ],
    );
  }
}

List<TableColumnDef<Role>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.tableCore_roleNameColumn, displayValue: (item) => item.name ?? '-'),
  TableColumnDef(title: context.l10n.common_statusLabel, displayValue: (item) => item.status.label),
];
