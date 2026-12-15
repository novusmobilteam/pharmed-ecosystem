part of 'home_screen.dart';

/// Manager üst barı (tasarım G12): solda breadcrumb; sağda kabin dışı
/// malzemeler uyarısı, sunucu durumu, tarih-saat ve kullanıcı menüsü.
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
    required this.isLoggedIn,
    this.user,
    this.onLogoutTap,
    this.onSettingsTap,
    this.onLoginTap,
  });

  static const double height = 56;

  final bool isLoggedIn;
  final AppUser? user;

  final VoidCallback? onLogoutTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLoginTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: MedColors.surface,
        border: Border(bottom: BorderSide(color: MedColors.border)),
      ),
      child: Row(
        children: [
          if (isLoggedIn) const Expanded(child: _Breadcrumb()) else const Spacer(),
          const SizedBox(width: 16),
          if (isLoggedIn) ...[
            // Kabin dışı malzeme uyarısı (tüm istasyonlar, #315); yoksa çizilmez.
            Consumer<OutOfCabinAlertNotifier>(
              builder: (context, alert, _) => alert.count > 0
                  ? Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: _OutOfCabinChip(count: alert.count, onTap: () => showOutOfCabinDialog(context)),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
          const _ServerChip(),
          const SizedBox(width: 10),
          const _ClockLabel(),
          const SizedBox(width: 10),
          if (!isLoggedIn)
            MedButton(
              label: context.l10n.managerShell_login,
              size: MedButtonSize.sm,
              prefixIcon: Icon(PhosphorIcons.signIn(), size: 15, color: Colors.white),
              onPressed: onLoginTap,
            )
          else if (user != null)
            _UserMenuButton(user: user!, onSettingsTap: onSettingsTap, onLogoutTap: onLogoutTap),
        ],
      ),
    );
  }
}

/// "Grup › Ekran" ya da "Ana Sayfa".
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<HomeNotifier>();
    final locale = Localizations.localeOf(context);
    final active = notifier.activeChildMenu;
    final parent = active == null ? null : notifier.parentOf(active);

    const current = TextStyle(fontFamily: MedFonts.sans, fontSize: 13, fontWeight: FontWeight.w600, color: MedColors.text);
    if (active == null) {
      return Text(context.l10n.managerShell_home, style: current, overflow: TextOverflow.ellipsis);
    }
    return Row(
      children: [
        if (parent != null) ...[
          Flexible(
            child: Text(
              parent.localizedName(locale),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
            ),
          ),
          const SizedBox(width: 8),
          Icon(PhosphorIcons.caretRight(), size: 14, color: MedColors.text4),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(active.localizedName(locale), style: current, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

class _OutOfCabinChip extends StatelessWidget {
  const _OutOfCabinChip({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.dashboard_orderedNotLoadedAlertTooltip(count),
      child: Material(
        color: MedColors.amberLight,
        shape: const StadiumBorder(side: BorderSide(color: MedColors.amber)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 30,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(PhosphorIcons.package(), size: 14, color: MedColors.amberText),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.managerShell_outOfCabin,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: MedColors.amberText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: MedColors.amber, borderRadius: BorderRadius.circular(9)),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 10.5, color: Colors.white),
                    ),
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

/// Sunucu adresi ve erişim durumu (ServerReachability — uygulamanın kendi
/// istekleri gözlenir; ayrıca ping atılmaz). İlk istekten önce nötr.
class _ServerChip extends StatelessWidget {
  const _ServerChip();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool?>(
      valueListenable: ServerReachability.reachable,
      builder: (context, reachable, _) {
        final host = ServerReachability.host ?? '';
        final down = reachable == false;
        final (bg, fg, dot) = switch (reachable) {
          true => (MedColors.greenLight, MedColors.greenText, MedColors.green),
          false => (MedColors.redLight, MedColors.redText, MedColors.red),
          null => (MedColors.surface3, MedColors.text3, MedColors.text4),
        };
        if (host.isEmpty && !down) return const SizedBox.shrink();
        return Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (down)
                Icon(PhosphorIcons.wifiSlash(), size: 14, color: fg)
              else
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
              const SizedBox(width: 8),
              Text(
                down ? context.l10n.managerShell_serverUnreachable : host,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, fontWeight: FontWeight.w600, color: fg),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Üst bar tarih-saati (sunucu saati). Önceden tek seferlik bir
/// `Stream.periodic` tutuluyordu; StreamBuilder yeniden kurulunca
/// "Stream has already been listened to" fırlatıyordu — kendi Timer'ı var.
class _ClockLabel extends StatefulWidget {
  const _ClockLabel();

  @override
  State<_ClockLabel> createState() => _ClockLabelState();
}

class _ClockLabelState extends State<_ClockLabel> {
  late String _text;
  Timer? _timer;

  String _now() {
    final now = ServerClock.now();
    return '${now.formattedDate} ${now.formattedTime}';
  }

  @override
  void initState() {
    super.initState();
    _text = _now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = _now();
      if (next != _text && mounted) setState(() => _text = next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(_text, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3));
  }
}

/// Kullanıcı düğmesi + menüsü: Şifre değiştir · Ayarlar · Dil · Oturumu kapat.
class _UserMenuButton extends StatelessWidget {
  const _UserMenuButton({required this.user, this.onSettingsTap, this.onLogoutTap});

  final AppUser user;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLogoutTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsNotifier>();
    const itemStyle = TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text);
    final menuStyle = MenuStyle(
      backgroundColor: const WidgetStatePropertyAll(MedColors.surface),
      elevation: const WidgetStatePropertyAll(8),
      shadowColor: const WidgetStatePropertyAll(MedColors.shadowDark),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: MedColors.border)),
      ),
    );
    final itemButtonStyle = MenuItemButton.styleFrom(
      minimumSize: const Size(228, 34),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: itemStyle,
      foregroundColor: MedColors.text,
      iconColor: MedColors.text2,
      iconSize: 15,
    );

    return MenuAnchor(
      style: menuStyle,
      alignmentOffset: const Offset(0, 6),
      menuChildren: [
        MenuItemButton(
          style: itemButtonStyle,
          leadingIcon: Icon(PhosphorIcons.key()),
          onPressed: () => ChangePasswordView.show(context),
          child: Text(l10n.managerShell_changePassword),
        ),
        if (onSettingsTap != null)
          MenuItemButton(
            style: itemButtonStyle,
            leadingIcon: Icon(PhosphorIcons.slidersHorizontal()),
            onPressed: onSettingsTap,
            child: Text(l10n.managerShell_settings),
          ),
        SubmenuButton(
          style: itemButtonStyle,
          menuStyle: menuStyle,
          leadingIcon: Icon(PhosphorIcons.globe()),
          menuChildren: [
            for (final lang in AppLanguage.values)
              MenuItemButton(
                style: itemButtonStyle.copyWith(minimumSize: const WidgetStatePropertyAll(Size(160, 34))),
                trailingIcon: lang == settings.language ? Icon(PhosphorIcons.check(), color: MedColors.blue) : null,
                onPressed: () => settings.setLanguage(lang),
                child: Text(lang.nativeName),
              ),
          ],
          child: Text(l10n.managerShell_language(settings.language.nativeName)),
        ),
        const Divider(height: 9, color: MedColors.border2),
        MenuItemButton(
          style: itemButtonStyle.copyWith(
            foregroundColor: const WidgetStatePropertyAll(MedColors.redText),
            iconColor: const WidgetStatePropertyAll(MedColors.redText),
          ),
          leadingIcon: Icon(PhosphorIcons.signOut()),
          onPressed: onLogoutTap,
          child: Text(l10n.managerShell_logout),
        ),
      ],
      builder: (context, controller, _) => Material(
        color: MedColors.surface,
        shape: const StadiumBorder(side: BorderSide(color: MedColors.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => controller.isOpen ? controller.close() : controller.open(),
          child: SizedBox(
            height: 34,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 8, 0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: MedColors.blueText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(PhosphorIcons.caretDown(), size: 14, color: MedColors.text3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
