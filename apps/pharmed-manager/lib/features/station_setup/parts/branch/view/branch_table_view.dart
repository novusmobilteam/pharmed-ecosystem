import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/core.dart';
import '../../../notifier/station_setup_notifier.dart';
import '../notifier/branch_notifier.dart';

class BranchTableView extends StatelessWidget {
  const BranchTableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BranchNotifier>(
      builder: (context, notifier, _) {
        return ManagerTableView<Branch>(
          columnDefs: _buildColumnDefs(context),
          rows: notifier.items,
          rowKey: (branch) => branch.id ?? identityHashCode(branch),
          onSearch: notifier.search,
          isLoading: notifier.isLoading(notifier.deleteOp) || notifier.isLoading(notifier.fetchOp),
          totalCount: notifier.totalCount,
          hasMore: notifier.hasMore,
          isLoadingMore: notifier.isLoadingMore,
          onLoadMore: notifier.loadMore,
          hasError: notifier.hasLoadError,
          onRetry: notifier.fetch,
          onOpenDetail: (branch) => context.read<StationSetupNotifier>().openBranchPanel(branch: branch),
          rowActions: [
            TableActionItem.edit(
              context: context,
              onPressed: (branch) => context.read<StationSetupNotifier>().openBranchPanel(branch: branch),
            ),
            TableActionItem.delete(context: context, onPressed: (branch) => _onDelete(context, notifier, branch)),
          ],
        );
      },
    );
  }
}

void _onDelete(BuildContext context, BranchNotifier notifier, Branch branch) {
  MessageUtils.showConfirmDeleteDialog(
    context: context,
    onConfirm: () async {
      await notifier.deleteBranch(
        branch,
        onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        onSuccess: (msg) =>
            MessageUtils.showSuccessSnackbar(context, msg ?? context.l10n.common_operationSuccessMessage),
      );
    },
  );
}

List<TableColumnDef<Branch>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.tableCore_branchNameColumn, displayValue: (item) => item.name ?? '-'),
  TableColumnDef(title: context.l10n.common_statusLabel, displayValue: (item) => item.status.label),
];
