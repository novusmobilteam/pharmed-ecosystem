part of 'home_screen.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.isLoggedIn,
    this.user,
    this.onHomeTap,
    this.onLogoutTap,
    this.onSettingsTap,
    this.onLoginTap,
  });

  final bool isLoggedIn;
  final AppUser? user;

  final VoidCallback? onHomeTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onLoginTap;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MedColors.bg,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: MedRadius.lgAll,
          border: Border.all(color: MedColors.border),
          boxShadow: MedShadows.sm,
        ),
        child: Row(
          children: [
            _AppLogo(onTap: onHomeTap),
            SizedBox(width: 10),
            Text(
              context.l10n.home_appBarBadgeLabel,
              style: TextStyle(
                fontFamily: MedFonts.mono,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: MedColors.text3,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            // Kabin dışı malzeme uyarısı (tüm istasyonlar, #315) — client
            // app bar'ındaki uyarının karşılığı; yoksa çizilmez.
            if (isLoggedIn)
              Consumer<OutOfCabinAlertNotifier>(
                builder: (context, alert, _) => alert.count > 0
                    ? Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: _AlertIconButton(
                          icon: PhosphorIcons.package(),
                          tooltip: context.l10n.dashboard_orderedNotLoadedAlertTooltip(alert.count),
                          count: alert.count,
                          onTap: () => showOutOfCabinDialog(context),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            // Kendi Timer'ını yöneten bağımsız widget — Row'un çocukları
            // login/logout'ta değişip element yeniden kurulsa bile güvenli.
            const _ClockLabel(),

            SizedBox(width: 10),

            if (!isLoggedIn)
              MedRectangleIconButton(
                iconData: PhosphorIcons.signIn(),
                color: MedColors.blue,
                iconColor: Colors.white,
                onPressed: onLoginTap,
              )
            else if (user != null)
              _UserInfo(user: user!),

            const SizedBox(width: 10),

            if (isLoggedIn) ...[
              MedRectangleIconButton(
                iconData: PhosphorIcons.gear(),
                borderColor: MedColors.border,
                tooltip: context.l10n.home_devSettingsTooltip,
                onPressed: onSettingsTap,
              ),
              const SizedBox(width: 5),
            ],

            if (isLoggedIn)
              MedRectangleIconButton(
                iconData: PhosphorIcons.signOut(),
                iconColor: Colors.white,
                tooltip: context.l10n.dashboard_logoutTooltip,
                color: MedColors.red,
                onPressed: onLogoutTap,
              ),
          ],
        ),
      ),
    );
  }
}

/// App bar uyarı butonu: amber ikon butonu + sayaç rozeti (client ile aynı).
class _AlertIconButton extends StatelessWidget {
  const _AlertIconButton({required this.icon, required this.tooltip, required this.count, this.onTap});

  final IconData icon;
  final String tooltip;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        MedRectangleIconButton(
          iconData: icon,
          tooltip: tooltip,
          color: MedColors.amberLight,
          iconColor: MedColors.amber,
          borderColor: MedColors.amber,
          onPressed: onTap,
        ),
        Positioned(
          top: -6,
          right: -6,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MedColors.red,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: MedColors.surface, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  fontFamily: MedFonts.mono,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(7)),
              child: Icon(PhosphorIcons.pill(), size: 15, color: Colors.white),
            ),
            const SizedBox(width: 9),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: MedColors.text,
                ),
                children: [
                  const TextSpan(text: 'PHAR'),
                  TextSpan(
                    text: 'MED',
                    style: TextStyle(color: MedColors.blue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// App bar saati. Önceden HomeAppBar state'inde tek seferlik bir
/// `Stream.periodic` tutuluyordu; single-subscription olduğu için
/// StreamBuilder yeniden kurulunca "Stream has already been listened to"
/// fırlatıyordu ve saat ilk değerde donuk kalıyordu.
class _ClockLabel extends StatefulWidget {
  const _ClockLabel();

  @override
  State<_ClockLabel> createState() => _ClockLabelState();
}

class _ClockLabelState extends State<_ClockLabel> {
  late String _time;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _time = DateTime.now().formattedTime;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = DateTime.now().formattedTime;
      if (next != _time && mounted) setState(() => _time = next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _time,
      style: TextStyle(
        fontFamily: MedFonts.mono,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: MedColors.text3,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _UserInfo extends StatelessWidget {
  const _UserInfo({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: MedColors.blue, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            user.initials,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.fullName,
              style: const TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: MedColors.text,
              ),
            ),
            Text(
              user.roleName.toUpperCase(),
              style: const TextStyle(
                fontFamily: MedFonts.mono,
                fontSize: 9,
                color: MedColors.text3,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
