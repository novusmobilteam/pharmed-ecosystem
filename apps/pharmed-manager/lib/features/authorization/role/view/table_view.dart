import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../../widgets/side_panel.dart';

import '../../authorization_notifier.dart';
import '../notifier/role_table_notifier.dart';

import 'package:provider/provider.dart';

import '../../../../core/core.dart';
import 'role_drug_authentication_view.dart';
import '../notifier/role_drug_auth_notifier.dart';
import 'role_mc_authentication_view.dart';
import '../notifier/role_mc_auth_notifier.dart';
import '../notifier/role_menu_auth_notifier.dart';
import 'role_menu_authentication_view.dart';

part 'role_authorization_panel.dart';

class RoleTableView extends StatelessWidget {
  const RoleTableView({super.key, required this.onEdit});

  final Function(Role role) onEdit;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: context.read<RoleTableNotifier>(),
      child: Consumer<RoleTableNotifier>(
        builder: (context, notifier, child) {
          return ManagerTableView<Role>(
            columnDefs: _buildColumnDefs(context),
            rows: notifier.items,
            rowKey: (role) => role.id ?? identityHashCode(role),
            onSearch: notifier.search,
            isLoading: notifier.isFetching,
            totalCount: notifier.totalCount,
            hasMore: notifier.hasMore,
            isLoadingMore: notifier.isLoadingMore,
            onLoadMore: notifier.loadMore,
            hasError: notifier.hasLoadError,
            onRetry: notifier.fetch,
            enablePdf: true,
            onOpenDetail: onEdit,
            rowActions: [
              TableActionItem(icon: PhosphorIcons.pen(), tooltip: context.l10n.common_editTooltip, onPressed: onEdit),
            ],
          );
        },
      ),
    );
  }
}

List<TableColumnDef<Role>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.tableCore_roleNameColumn, displayValue: (item) => item.name),
  TableColumnDef(title: context.l10n.common_statusLabel, displayValue: (item) => item.status.label),
];
