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

/// G20 rol yetkilendirme: solda rol listesi, sağda seçili rolün yetki sekmeleri.
class RoleMasterDetail extends StatelessWidget {
  const RoleMasterDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = context.watch<RoleTableNotifier>();
    final auth = context.watch<AuthorizationNotifier>();
    final selected = auth.selectedRole;

    Widget list;
    if (roles.isFetching && roles.items.isEmpty) {
      list = const Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)));
    } else if (roles.hasLoadError && roles.items.isEmpty) {
      list = Center(
        child: MedButton(
          label: context.l10n.common_retryButton,
          size: MedButtonSize.sm,
          variant: MedButtonVariant.secondary,
          onPressed: roles.fetch,
        ),
      );
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.all(6),
        itemCount: roles.items.length,
        itemBuilder: (context, i) {
          final role = roles.items[i];
          final isSelected = selected != null && role.id == selected.id;
          return Material(
            color: isSelected ? MedColors.blueLight : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => auth.openRolePanel(role: role),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        role.name ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? MedColors.blueText : MedColors.text,
                        ),
                      ),
                    ),
                    if (role.status != Status.active) MedTableCell.badge(role.status.label),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 280,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: MedColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: MedColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Text(
                    context.l10n.authorization_rolesHeader.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: MedColors.text3,
                    ),
                  ),
                ),
                const Divider(height: 1, color: MedColors.border2),
                Expanded(child: list),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: selected == null
              ? Container(
                  decoration: BoxDecoration(
                    color: MedColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: MedColors.border),
                  ),
                  child: EmptyStateWidget(
                    icon: PhosphorIcons.shieldCheck(),
                    variant: EmptyStateVariant.custom,
                    title: context.l10n.authorization_selectRoleTitle,
                    description: context.l10n.authorization_selectRoleHint,
                  ),
                )
              : RoleAuthorizationPanel(key: ValueKey(selected.id), embedded: true),
        ),
      ],
    );
  }
}
