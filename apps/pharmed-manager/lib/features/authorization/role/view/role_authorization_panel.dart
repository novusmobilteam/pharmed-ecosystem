part of 'table_view.dart';

class RoleAuthorizationPanel extends StatefulWidget {
  const RoleAuthorizationPanel({super.key, this.embedded = false});

  /// true → G20 ana–detay yerleşiminde sağ alan (yan panel çerçevesi yok).
  final bool embedded;

  @override
  State<RoleAuthorizationPanel> createState() => _RoleAuthorizationPanelState();
}

class _RoleAuthorizationPanelState extends State<RoleAuthorizationPanel> {
  int _activeTab = 0;

  void changeTab(int index) {
    setState(() {
      _activeTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = context.watch<AuthorizationNotifier>();
    final selectedRole = authNotifier.selectedRole!;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => RoleMenuAuthNotifier(
            role: selectedRole,
            getAuthUseCase: context.read(),
            saveAuthUseCase: context.read(),
            getMenusUseCase: context.read(),
          )..initialize(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RoleDrugAuthNotifier(role: selectedRole, getAuthUseCase: context.read(), saveAuthUseCase: context.read())
                ..fetch(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RoleMcAuthNotifier(role: selectedRole, getAuthUseCase: context.read(), saveAuthUseCase: context.read())
                ..initialize(),
        ),
      ],
      child: Builder(
        builder: (ctx) {
          final isLoading =
              ctx.watch<RoleMenuAuthNotifier>().isSubmitting ||
              ctx.watch<RoleDrugAuthNotifier>().isSubmitting ||
              ctx.watch<RoleMcAuthNotifier>().isSubmitting;

          final tabs = IndexedStack(
            index: _activeTab,
            children: [
              // 1. Sekme: Menü
              RoleMenuAuthenticationView(role: selectedRole),
              // 2. Sekme: İlaç
              RoleDrugAuthenticationView(role: selectedRole),
              // 3. Sekme: Tıbbi Sarf
              RoleMcAuthenticationView(role: selectedRole),
            ],
          );
          final tabBar = SidePanelTabs(
            labels: [
              ctx.l10n.authorization_tabMenuLabel,
              ctx.l10n.authorization_tabDrugLabel,
              ctx.l10n.authorization_tabConsumableLabel,
            ],
            selected: _activeTab,
            onChanged: changeTab,
          );

          if (!widget.embedded) {
            return SidePanel(
              disableScroll: true,
              onClose: authNotifier.closePanel,
              isLoading: isLoading,
              onSave: () => _onSave(ctx),
              title: ctx.l10n.authorization_rolePanelTitle(selectedRole.name ?? ''),
              tabs: tabBar,
              child: tabs,
            );
          }

          final hasChanges = ctx.watch<RoleMenuAuthNotifier>().hasChanges || ctx.watch<RoleDrugAuthNotifier>().hasChanges;
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: MedColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: MedColors.border),
              boxShadow: MedShadows.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          selectedRole.name ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: MedFonts.title,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                      ),
                      if (hasChanges)
                        MedTableCell.badge(ctx.l10n.authorization_unsavedChanges, tone: MedTone.warning),
                      MedButton(
                        label: ctx.l10n.common_cancelButton,
                        size: MedButtonSize.sm,
                        variant: MedButtonVariant.secondary,
                        onPressed: authNotifier.closePanel,
                      ),
                      MedButton(
                        label: ctx.l10n.common_saveButton,
                        size: MedButtonSize.sm,
                        isLoading: isLoading,
                        onPressed: () => _onSave(ctx),
                      ),
                    ],
                  ),
                ),
                tabBar,
                Expanded(child: tabs),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onSave(BuildContext context) {
    switch (_activeTab) {
      case 0:
        context.read<RoleMenuAuthNotifier>().submit(
          onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
          onSuccess: (msg) =>
              MessageUtils.showSuccessSnackbar(context, msg ?? context.l10n.common_operationSuccessMessage),
        );
      case 1:
        context.read<RoleDrugAuthNotifier>().submit(
          onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
          onSuccess: (msg) =>
              MessageUtils.showSuccessSnackbar(context, msg ?? context.l10n.common_operationSuccessMessage),
        );
      case 2:
        context.read<RoleMcAuthNotifier>().submit(
          onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
          onSuccess: (msg) =>
              MessageUtils.showSuccessSnackbar(context, msg ?? context.l10n.common_operationSuccessMessage),
        );
    }
  }
}
