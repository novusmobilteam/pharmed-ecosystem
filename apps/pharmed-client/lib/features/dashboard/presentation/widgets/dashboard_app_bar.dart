// [SWREQ-UI-TOP-001] [SWREQ-UI-NAV-001] [IEC 62304 §5.5]
// Dashboard üst çubuğu (Claude Design C12): logo · istasyon · Ana Sayfa / Menü
// sekmeleri; sağda sayılı uyarı çipleri (boşsa çizilmez), sistem durumu, saat
// ve kullanıcı menüsü (Ayarlar, Oturumu kapat).
// Kabin işlemi sürerken (isNavigationLocked) sekmelerin yerine "Menü kilitli"
// çıkar; uyarılar, logo ve kullanıcı menüsü dokunuşları onLockedTap'e gider.
// Sınıf: Class A

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../widgets/top_bar_items.dart';

/// Kabin işlemi kilidindeki görünüm — design system `.locked` (opacity 0.45).
const double _kLockedOpacity = 0.45;

class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({
    super.key,
    required this.stationName,
    required this.isHomeActive,
    this.isMenuActive = false,
    required this.isNavigationLocked,
    this.unreadQrCount = 0,
    this.onUnreadQrTap,
    this.excessStockCount = 0,
    this.onExcessStockTap,
    this.expiringCount = 0,
    this.onExpiringTap,
    this.orderedNotLoadedCount = 0,
    this.onOrderedNotLoadedTap,
    this.onHomeTap,
    this.onMenuTap,
    this.onLogoutTap,
    this.onSettingsTap,
    this.onLockedTap,
  });

  final String? stationName;

  /// true → "Ana Sayfa" sekmesi seçili.
  final bool isHomeActive;

  /// true → "Menü" sekmesi seçili (menü sayfası ya da menüden açılmış bir
  /// ekran). Ayarlar gibi kullanıcı menüsünden açılan sayfalarda ikisi de false.
  final bool isMenuActive;

  /// true → kabin işlemi sürüyor; navigasyon aksiyonları pasif.
  final bool isNavigationLocked;

  /// Oturumdaki kullanıcının okutulmayan karekod sayısı. 0 → çip yok.
  final int unreadQrCount;
  final VoidCallback? onUnreadQrTap;

  /// Mobil kabin fazla stok tutarsızlık sayısı (#470). 0 → çip yok.
  final int excessStockCount;
  final VoidCallback? onExcessStockTap;

  /// SKT'si yaklaşan stok sayısı. 0 → çip yok.
  final int expiringCount;
  final VoidCallback? onExpiringTap;

  /// Kabin dışı (order edilmiş, istasyonda stoğu olmayan) malzeme sayısı.
  final int orderedNotLoadedCount;
  final VoidCallback? onOrderedNotLoadedTap;

  final VoidCallback? onHomeTap;
  final VoidCallback? onMenuTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onSettingsTap;

  /// Kilitliyken herhangi bir navigasyon aksiyonuna dokunulduğunda çağrılır
  /// (kullanıcıya neden çalışmadığını göstermek için).
  final VoidCallback? onLockedTap;

  VoidCallback? _lockAware(VoidCallback? action) => isNavigationLocked ? onLockedTap : action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locked = isNavigationLocked;

    final alerts = <Widget>[
      if (unreadQrCount > 0)
        _AlertChip(
          icon: PhosphorIcons.qrCode(),
          label: l10n.topBar_alertQr,
          count: unreadQrCount,
          tone: MedTone.warning,
          onTap: _lockAware(onUnreadQrTap),
        ),
      if (excessStockCount > 0)
        _AlertChip(
          icon: PhosphorIcons.warningDiamond(),
          label: l10n.topBar_alertInconsistency,
          count: excessStockCount,
          tone: MedTone.error,
          onTap: _lockAware(onExcessStockTap),
        ),
      if (expiringCount > 0)
        _AlertChip(
          icon: PhosphorIcons.hourglass(),
          label: l10n.topBar_alertExpiry,
          count: expiringCount,
          tone: MedTone.warning,
          onTap: _lockAware(onExpiringTap),
        ),
      if (orderedNotLoadedCount > 0)
        _AlertChip(
          icon: PhosphorIcons.package(),
          label: l10n.topBar_alertOutOfCabin,
          count: orderedNotLoadedCount,
          tone: MedTone.info,
          onTap: _lockAware(onOrderedNotLoadedTap),
        ),
    ];

    return SizedBox(
      height: 64,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _lockAware(onHomeTap),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                PharmedMark(size: 40),
                Text(
                  'Pharmed',
                  style: TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    color: MedColors.brand,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 16), color: MedColors.divider),
          // Flexible değil: Spacer ile boşluğu paylaşıp sağdaki öğeleri sağa
          // yaslanmaktan alıkoyuyordu. Uzun ad en fazla 360 px, sonra "…".
          if (stationName case final name? when name.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(PhosphorIcons.mapPin(), size: 18, color: MedColors.text2),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 12),
          if (locked)
            GestureDetector(
              onTap: onLockedTap,
              child: TopBarPill(
                background: MedColors.surface3,
                borderColor: MedColors.border2,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(PhosphorIcons.lock(), size: 18, color: MedColors.text3),
                    Text(
                      l10n.topBar_menuLocked,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text3,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            _NavTab(
              icon: PhosphorIcons.house(),
              label: l10n.topBar_homeTab,
              selected: isHomeActive,
              onTap: onHomeTap,
            ),
            const SizedBox(width: 4),
            _NavTab(
              icon: PhosphorIcons.squaresFour(),
              label: l10n.topBar_menuTab,
              selected: isMenuActive,
              onTap: onMenuTap,
            ),
          ],
          const Spacer(),
          for (final chip in alerts) ...[
            Opacity(opacity: locked ? _kLockedOpacity : 1, child: chip),
            const SizedBox(width: 8),
          ],
          if (alerts.isNotEmpty) const SizedBox(width: 4),
          const TopBarSystemPill(),
          const SizedBox(width: 10),
          const TopBarClockPill(),
          const SizedBox(width: 10),
          Opacity(
            opacity: locked ? _kLockedOpacity : 1,
            child: IgnorePointer(
              ignoring: locked,
              child: TopBarUserChip(
                actions: [
                  TopBarMenuAction(
                    icon: PhosphorIcons.gearSix(),
                    label: l10n.settings_title,
                    onTap: () => onSettingsTap?.call(),
                  ),
                  TopBarMenuAction(
                    icon: PhosphorIcons.signOut(),
                    label: l10n.stationAccess_logoutButton,
                    destructive: true,
                    onTap: () => onLogoutTap?.call(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({required this.icon, required this.label, required this.selected, this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? MedColors.blueText : MedColors.text2;
    return Material(
      color: selected ? MedColors.blueLight : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(icon, size: 20, color: color),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sayılı uyarı çipi (C12): tonlu kenarlık + zemin, sayaç rozeti.
class _AlertChip extends StatelessWidget {
  const _AlertChip({required this.icon, required this.label, required this.count, required this.tone, this.onTap});

  final IconData icon;
  final String label;
  final int count;
  final MedTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    final solid = switch (tone) {
      MedTone.error => MedColors.red,
      MedTone.warning => MedColors.amber,
      MedTone.success => MedColors.green,
      _ => MedColors.blue,
    };
    return Material(
      color: c.background,
      shape: StadiumBorder(side: BorderSide(color: solid, width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(icon, size: 18, color: c.foreground),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 14, fontWeight: FontWeight.w600, color: c.foreground),
              ),
              Container(
                constraints: const BoxConstraints(minWidth: 22),
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: solid, borderRadius: BorderRadius.circular(11)),
                child: Text(
                  '$count',
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
