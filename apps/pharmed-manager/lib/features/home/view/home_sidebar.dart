part of 'home_screen.dart';

/// Manager sol menüsü (tasarım G02 / G12): koyu zemin, tam yükseklik.
/// Üstte logo ve menü arama (Ctrl K), ortada Ana Sayfa + açılır gruplar,
/// altta oturumdaki kullanıcı.
class HomeSidebar extends StatefulWidget {
  const HomeSidebar({super.key});

  static const double width = 240;

  @override
  State<HomeSidebar> createState() => _HomeSidebarState();
}

class _HomeSidebarState extends State<HomeSidebar> {
  /// Açık grupların (üst menü) kimlikleri. Aktif ekranın grubu kendiliğinden açılır.
  final Set<int> _open = {};
  int? _autoOpenedFor;

  void _toggle(MenuItem parent) {
    final id = parent.id;
    if (id == null) return;
    setState(() => _open.contains(id) ? _open.remove(id) : _open.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<HomeNotifier>();
    final active = notifier.activeChildMenu;
    final activeParent = active == null ? null : notifier.parentOf(active);
    // Başka bir yerden (menü arama, ana sayfa kartı) açılan ekranın grubu açılsın.
    if (activeParent?.id != null && _autoOpenedFor != active?.id) {
      _autoOpenedFor = active?.id;
      _open.add(activeParent!.id!);
    }
    final locale = Localizations.localeOf(context);
    final user = notifier.currentUser;

    return Container(
      width: HomeSidebar.width,
      color: MedColors.navBg,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: notifier.navigateHome,
                  behavior: HitTestBehavior.opaque,
                  child: PharmedLogo(label: context.l10n.managerShell_appLabel, dark: true),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _MenuSearchButton(),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _NavGroupButton(
                  icon: PhosphorIcons.house(),
                  label: context.l10n.managerShell_home,
                  active: active == null,
                  onTap: notifier.navigateHome,
                ),
                for (final parent in notifier.parentMenuItems)
                  if (parent.children.isEmpty)
                    // Alt menüsü olmayan üst menü doğrudan ekran açar.
                    _NavGroupButton(
                      icon: parent.unicode.toIcon ?? PhosphorIcons.squaresFour(),
                      label: parent.localizedName(locale),
                      active: active?.id == parent.id,
                      onTap: () => _onSelect(context, parent),
                    )
                  else ...[
                    _NavGroupButton(
                      icon: parent.unicode.toIcon ?? PhosphorIcons.squaresFour(),
                      label: parent.localizedName(locale),
                      expanded: _open.contains(parent.id),
                      // Kapalı grupta içindeki aktif ekran grubu beyaz gösterir.
                      active: activeParent?.id == parent.id && !_open.contains(parent.id),
                      onTap: () => _toggle(parent),
                    ),
                    if (_open.contains(parent.id))
                      for (final child in parent.children)
                        _NavChildButton(
                          label: child.localizedName(locale),
                          active: active?.id == child.id,
                          onTap: () => _onSelect(context, child),
                        ),
                  ],
              ],
            ),
          ),
          if (user != null) ...[const SizedBox(height: 12), _SidebarUserCard(user: user)],
        ],
      ),
    );
  }
}

/// Menü öğesine tıklama. Bazı route'lar ekran değil eylemdir (dialog açar);
/// bunlar aktif ekranı değiştirmez.
void _onSelect(BuildContext context, MenuItem item) {
  switch (item.route) {
    case 'changePassword':
      ChangePasswordView.show(context);
      return;
    default:
      context.read<HomeNotifier>().selectChild(item);
  }
}

class _MenuSearchButton extends StatelessWidget {
  const _MenuSearchButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MedColors.navSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: MedColors.navBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => showMenuSearch(context),
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Icon(PhosphorIcons.magnifyingGlass(), size: 15, color: MedColors.navMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.l10n.managerShell_menuSearch,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.navMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: MedColors.navBorder),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Ctrl K',
                    style: TextStyle(fontFamily: MedFonts.mono, fontSize: 11, color: MedColors.navMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavGroupButton extends StatelessWidget {
  const _NavGroupButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.expanded,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  /// null: grup değil (doğrudan ekran) · true/false: açılır grup.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    final strong = active || (expanded ?? false);
    final isLeafActive = active && expanded == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: isLeafActive ? MedColors.navActive : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: MedColors.navSurface,
          onTap: onTap,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: strong ? Colors.white : MedColors.navText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: strong ? Colors.white : MedColors.navText,
                      ),
                    ),
                  ),
                  if (expanded != null)
                    Icon(
                      expanded! ? PhosphorIcons.caretDown() : PhosphorIcons.caretRight(),
                      size: 14,
                      color: MedColors.navMuted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavChildButton extends StatelessWidget {
  const _NavChildButton({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active ? MedColors.navActive : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: MedColors.navSurface,
          onTap: onTap,
          child: SizedBox(
            height: 32,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(42, 0, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active ? Colors.white : MedColors.navText,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarUserCard extends StatelessWidget {
  const _SidebarUserCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: MedColors.navSurface, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: MedColors.navAvatarBg, shape: BoxShape.circle),
            child: Text(
              user.initials,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: MedColors.navAvatarText,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.fullName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                if (user.roleName.isNotEmpty)
                  Text(
                    user.roleName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.navMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
