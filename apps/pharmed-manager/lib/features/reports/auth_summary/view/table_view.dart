part of 'auth_summary_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final AuthSummaryReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<UserAuthorizationSummary>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: (item) => item.userId ?? identityHashCode(item),
      onSearch: notifier.search,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
      // Yetki detayı: göz ikonu, çift tık ya da Enter.
      onOpenDetail: (summary) => showAuthSummaryView(context, summary.userId ?? 0),
    );
  }
}

List<TableColumnDef<UserAuthorizationSummary>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_userColumn,
    displayValue: (item) => item.userFullName,
  ),
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_roleColumn,
    displayValue: (item) => item.roleName,
  ),
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_isActiveColumn,
    displayValue: (item) => (item.isActive ?? false) ? context.l10n.common_boolYes : context.l10n.common_boolNo,
  ),
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_encryptedLoginColumn,
    displayValue: (item) => (item.encryptedLogin ?? false) ? context.l10n.common_boolYes : context.l10n.common_boolNo,
  ),
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_isDeletedColumn,
    displayValue: (item) => (item.isDeleted ?? false) ? context.l10n.common_boolYes : context.l10n.common_boolNo,
  ),
  TableColumnDef<UserAuthorizationSummary>(
    title: context.l10n.authorization_table_extraAuthCountColumn,
    displayValue: (item) => item.extraAuthorizationCount?.formatFractional,
  ),
];
