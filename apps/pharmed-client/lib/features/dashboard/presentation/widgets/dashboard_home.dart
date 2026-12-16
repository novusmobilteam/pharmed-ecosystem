part of '../view/dashboard_screen.dart';

// [SWREQ-CLI-DASH-001] [IEC 62304 §5.5]
// Ana sayfa (Claude Design C01/C19): "şimdi ne yapmalıyım" sorusunu cevaplar.
//   • Okutulmayan karekod uyarı bandı (varsa, en üstte).
//   • Sol: aktif istasyon + servis, kabin durumu listesi, ortam koşulları.
//   • Orta: hızlı işlemler (yetkili olunan kabin işlemleri), yaklaşan tedaviler.
//   • Sağ: uygulanmamış reçeteler, ilaç aktiviteleri.
// Paneller kendi iskelet durumlarıyla gelir (ikinci faz yükleme).
// Sınıf: Class B

/// Hızlı işlem kısayolları — menüde yetkisi olan kullanıcıya görünür.
const _quickActionRoutes = ['drug-intake', 'drug-refill', 'drug-census', 'drug-unload', 'drug-return'];

class DashboardHome extends ConsumerWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(dashboardNotifierProvider);

    final menus = notifier.flattenedMenus ?? const <MenuItem>[];
    final isMobileDevice = notifier.deviceMode == CabinType.mobile;
    final quickActions = [
      for (final route in _quickActionRoutes)
        if (menus.firstWhereOrNull((m) => m.slug == route) case final menu?)
          if (!isMobileDevice || (menu.isMobile ?? false)) menu,
    ];
    final hasIntake = quickActions.any((m) => m.slug == 'drug-intake');
    final hasActivityScreen = menus.any((m) => m.slug == 'drug-activity');

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1600;
        final sideWidth = wide ? 420.0 : 360.0;
        final rightWidth = wide ? 440.0 : 380.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notifier.unreadQrCodes.isNotEmpty) ...[
              _QrWarningBanner(count: notifier.unreadQrCodes.length, onScan: () => showUnreadQrCodesDialog(context)),
              const SizedBox(height: 20),
            ],
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: sideWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Yükseklik oranları: istasyon 1 · kabinler 2 · ortam 1.
                        const Expanded(flex: 25, child: _StationServiceCard()),
                        const SizedBox(height: 16),
                        Expanded(
                          flex: 40,
                          child: _CabinsCard(cabins: notifier.cabins, dataByCabin: notifier.cabinVisualizerDataByCabin),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          flex: 35,
                          child: EnvironmentConditionsCard(
                            subtitle: notifier.cabins
                                .firstWhereOrNull((c) => c.type == CabinType.master || c.type == CabinType.mobile)
                                ?.name,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (quickActions.isNotEmpty) ...[
                          _QuickActions(menus: quickActions, onTap: (route) => notifier.navigateTo(route)),
                          const SizedBox(height: 16),
                        ],
                        Expanded(
                          child: _UpcomingCard(
                            treatments: notifier.upcomingTreatments,
                            onShowAll: () => _showAllUpcoming(context, notifier.upcomingTreatments),
                            onIntake: hasIntake ? () => notifier.navigateTo('drug-intake') : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: rightWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Yükseklik oranları: uygulanmamış 5 · aktiviteler 3.
                        Expanded(flex: 5, child: _UnappliedCard(items: notifier.unappliedPrescriptions)),
                        const SizedBox(height: 16),
                        Expanded(
                          flex: 3,
                          child: _ActivitiesCard(
                            movements: notifier.drugActivities,
                            onShowAll: hasActivityScreen ? () => notifier.navigateTo('drug-activity') : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// "Tümü": ayrıntılı yaklaşan tedavi paneli (filtre, arama, kalem detayı).
  void _showAllUpcoming(BuildContext context, List<UpcomingTreatment>? treatments) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(48),
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 860),
          child: UpcomingTreatmentPanel(section: DashboardSection(data: treatments), maskPatientData: false),
        ),
      ),
    );
  }
}

// ── Ortak kart ───────────────────────────────────────────────────────────────

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.title, required this.child, this.subtitle, this.trailing, this.expand = false});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  /// true → içerik kalan yüksekliği doldurur (liste kartları).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: Column(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          if (expand) Expanded(child: child) else child,
        ],
      ),
    );
  }
}

/// Küçük durum hapı (nokta + etiket).
class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.label, required this.tone});

  final String label;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: c.foreground, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: c.foreground),
          ),
        ],
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.children, this.highlight});

  final List<Widget> children;

  /// Satır zemini (ör. 60 dk içindeki tedavi için yanıp sönen vurgu).
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: highlight,
        borderRadius: highlight == null ? null : BorderRadius.circular(10),
        border: highlight == null ? const Border(bottom: BorderSide(color: MedColors.border2)) : null,
      ),
      child: Row(spacing: 12, children: children),
    );
  }
}

class _TwoLines extends StatelessWidget {
  const _TwoLines({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: MedColors.text,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty)
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
          ),
      ],
    );
  }
}

class _SkeletonRows extends StatelessWidget {
  const _SkeletonRows({this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(color: MedColors.skeleton, borderRadius: BorderRadius.circular(8)),
          ),
      ],
    );
  }
}

class _EmptyText extends StatelessWidget {
  const _EmptyText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
      ),
    );
  }
}

String _hm(DateTime? t) => t == null ? '—' : DateFormat('HH:mm').format(t);

// ── Okutulmayan karekod bandı ────────────────────────────────────────────────

class _QrWarningBanner extends StatelessWidget {
  const _QrWarningBanner({required this.count, required this.onScan});

  final int count;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: MedColors.amberLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        spacing: 16,
        children: [
          Icon(PhosphorIcons.qrCode(), size: 26, color: MedColors.amberText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.home_qrBannerTitle(count.toString()),
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.home_qrBannerHint,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
                ),
              ],
            ),
          ),
          MedButton(label: l10n.home_qrBannerAction, prefixIcon: Icon(PhosphorIcons.scan()), onPressed: onScan),
        ],
      ),
    );
  }
}

// ── Sol kolon ────────────────────────────────────────────────────────────────

class _StationServiceCard extends ConsumerWidget {
  const _StationServiceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final active = ref.watch(activeServiceNotifierProvider);
    final station = active.station;
    final service = active.activeService;
    if (station == null) return const SizedBox.shrink();
    final cabinCount = station.cabins.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            spacing: 12,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(12)),
                child: Icon(PhosphorIcons.hospital(), size: 24, color: MedColors.blueText),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.home_activeStationService,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                    ),
                    Text(
                      station.name ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    Text(
                      [
                        if (service?.name case final s? when s.isNotEmpty) l10n.dashboard_activeServiceLabel(s),
                        l10n.home_cabinCount(cabinCount.toString()),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (active.availableServices.length > 1)
            MedButton(
              label: l10n.dashboard_changeServiceButton,
              variant: MedButtonVariant.secondary,
              fullWidth: true,
              prefixIcon: Icon(PhosphorIcons.arrowsLeftRight()),
              onPressed: () => ref.read(activeServiceNotifierProvider).changeService(),
            ),
        ],
      ),
    );
  }
}

/// Kabin doluluğu: göz durumlarından (dolu/düşük/kritik/boş) hesaplanır.
({int total, int filled, int critical}) _cabinFill(CabinVisualizerData? data) {
  var total = 0, filled = 0, critical = 0;
  void count(DrawerStatus s) {
    total++;
    if (s != DrawerStatus.empty) filled++;
    if (s == DrawerStatus.critical) critical++;
  }

  for (final slot in data?.slots ?? const <DrawerSlotVisual>[]) {
    switch (slot) {
      case KubicSlotVisual(:final cells, :final mergedReturnStatus):
        cells.forEach(count);
        if (mergedReturnStatus != null) count(mergedReturnStatus);
      case UnitDoseSlotVisual(:final cells):
        cells.forEach(count);
      case SerumSlotVisual(:final status):
        count(status);
      case MobileSlotVisual():
        break; // mobil çekmecede göz bazlı stok görseli yok
    }
  }
  return (total: total, filled: filled, critical: critical);
}

class _CabinsCard extends ConsumerWidget {
  const _CabinsCard({required this.cabins, required this.dataByCabin});

  final List<Cabin> cabins;
  final Map<Cabin, CabinVisualizerData> dataByCabin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final conn = ref.watch(cabinConnectionProvider);
    final (connLabel, connTone) = switch (conn.status) {
      CabinConnectionStatus.connected => (l10n.dashboard_cabinConnectionStatus_connected, MedTone.success),
      CabinConnectionStatus.connecting => (l10n.dashboard_cabinConnectionStatus_connecting, MedTone.warning),
      CabinConnectionStatus.error => (l10n.dashboard_cabinConnectionStatus_error, MedTone.error),
      CabinConnectionStatus.disconnected => (l10n.dashboard_cabinConnectionStatus_disconnected, MedTone.neutral),
    };

    CabinVisualizerData? dataFor(Cabin c) => dataByCabin.entries.firstWhereOrNull((e) => e.key.id == c.id)?.value;

    return _HomeCard(
      title: l10n.screenSaver_cabinTitle,
      trailing: _StatusTag(label: connLabel, tone: connTone),
      expand: true,
      child: cabins.isEmpty
          ? Center(child: _EmptyText(l10n.screenSaver_noData))
          : ListView(
              children: [
                for (final cabin in cabins)
                  Builder(
                    builder: (context) {
                      final fill = _cabinFill(dataFor(cabin));
                      final pct = fill.total == 0 ? null : (fill.filled * 100 / fill.total).round();
                      return _ListRow(
                        children: [
                          Container(
                            width: 34,
                            height: 46,
                            decoration: BoxDecoration(
                              color: MedColors.cabinBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: MedColors.cabinBorder, width: 1.5),
                            ),
                            child: Icon(PhosphorIcons.squaresFour(), size: 16, color: MedColors.text3),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: cabin.name ?? '—',
                                        style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                                      ),
                                      if (cabin.type != null)
                                        TextSpan(
                                          text: '  ${cabin.type!.label}',
                                          style: const TextStyle(fontSize: 13, color: MedColors.text3),
                                        ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15),
                                ),
                                if (pct != null)
                                  Row(
                                    spacing: 8,
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(3),
                                          child: LinearProgressIndicator(
                                            value: pct / 100,
                                            minHeight: 6,
                                            backgroundColor: MedColors.track,
                                            color: fill.critical > 0 ? MedColors.amber : MedColors.blue,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '%$pct',
                                        style: const TextStyle(
                                          fontFamily: MedFonts.mono,
                                          fontSize: 12,
                                          color: MedColors.text2,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                          if (fill.critical > 0)
                            _StatusTag(label: l10n.home_criticalCount(fill.critical.toString()), tone: MedTone.error),
                        ],
                      );
                    },
                  ),
              ],
            ),
    );
  }
}

// ── Orta kolon ───────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.menus, required this.onTap});

  final List<MenuItem> menus;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return Row(
      spacing: 14,
      children: [
        for (final menu in menus)
          Expanded(
            child: Material(
              color: MedColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: MedColors.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onTap(menu.slug ?? 'dashboard'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(14)),
                        child: Icon(menu.unicode?.toIcon ?? PhosphorIcons.pill(), size: 24, color: MedColors.blueText),
                      ),
                      SizedBox(height: 14),
                      Text(
                        menu.localizedName(locale),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      Text(
                        menu.localizedDescription(locale),
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.treatments, required this.onShowAll, this.onIntake});

  final List<UpcomingTreatment>? treatments;
  final VoidCallback onShowAll;

  /// null → kullanıcının alım menüsü yok, "Al" düğmesi gösterilmez.
  final VoidCallback? onIntake;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = [...?treatments?.where((t) => t.firstTreatmentTime != null)]
      ..sort((a, b) => a.firstTreatmentTime!.compareTo(b.firstTreatmentTime!));
    final items = list.fold<int>(0, (s, t) => s + (t.treatmentCount ?? 0));

    return _HomeCard(
      title: l10n.screenSaver_upcomingTitle,
      subtitle: treatments == null || list.isEmpty
          ? null
          : l10n.home_upcomingSummary(list.length.toString(), items.toString()),
      expand: true,
      trailing: list.isEmpty
          ? null
          : MedButton(
              label: l10n.home_showAll,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
              onPressed: onShowAll,
            ),
      child: treatments == null
          ? const SingleChildScrollView(child: _SkeletonRows(count: 5))
          : list.isEmpty
          ? Center(child: _EmptyText(l10n.screenSaver_upcomingEmpty))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) => _UpcomingRow(
                treatment: list[i],
                blink: i == 0 && list[i].urgency != null && !list[i].isDelayed,
                onIntake: onIntake,
              ),
            ),
    );
  }
}

class _UpcomingRow extends StatefulWidget {
  const _UpcomingRow({required this.treatment, required this.blink, this.onIntake});

  final UpcomingTreatment treatment;

  /// İlk tedavi 60 dk içindeyse satır yanıp söner (C19).
  final bool blink;
  final VoidCallback? onIntake;

  @override
  State<_UpcomingRow> createState() => _UpcomingRowState();
}

class _UpcomingRowState extends State<_UpcomingRow> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _UpcomingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.blink && !reduce) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c
        ..stop()
        ..value = widget.blink ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = widget.treatment;
    final name = t.patientFullName ?? [t.patientName, t.patientSurname].whereType<String>().join(' ');
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final room = [t.roomName, t.bedName].whereType<String>().where((s) => s.isNotEmpty).join(' / ');
    final urgency = t.urgency;
    final minutes = t.firstTreatmentTime!.difference(DateTime.now()).inMinutes;
    final due = urgency == UpcomingTreatmentUrgency.delayed || urgency == UpcomingTreatmentUrgency.dueSoon;

    final Widget status = switch (urgency) {
      UpcomingTreatmentUrgency.delayed => _StatusTag(label: l10n.home_delayed, tone: MedTone.error),
      UpcomingTreatmentUrgency.dueSoon || UpcomingTreatmentUrgency.upcoming => _StatusTag(
        label: l10n.home_minutesLeft(minutes.clamp(0, 60).toString()),
        tone: MedTone.warning,
      ),
      null => _StatusTag(label: l10n.home_queued, tone: MedTone.neutral),
    };

    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => _ListRow(
        highlight: widget.blink ? Color.lerp(MedColors.surface, MedColors.amberLight, _c.value) : null,
        children: [child!],
      ),
      child: Expanded(
        child: Row(
          spacing: 12,
          children: [
            SizedBox(
              width: 64,
              child: Text(
                _hm(t.firstTreatmentTime),
                style: TextStyle(
                  fontFamily: MedFonts.mono,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: t.isDelayed ? MedColors.red : MedColors.text,
                ),
              ),
            ),
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: MedColors.surface3, shape: BoxShape.circle),
              child: Text(
                initials,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text2,
                ),
              ),
            ),
            Expanded(
              child: _TwoLines(
                title: name.isEmpty ? '—' : name,
                subtitle: [
                  if (room.isNotEmpty) room,
                  l10n.home_drugCount((t.treatmentCount ?? 0).toString()),
                ].join(' · '),
              ),
            ),
            if (due && widget.onIntake != null)
              MedButton(label: l10n.home_takeAction, size: MedButtonSize.sm, onPressed: widget.onIntake)
            else
              status,
          ],
        ),
      ),
    );
  }
}

// ── Sağ kolon ────────────────────────────────────────────────────────────────

class _UnappliedCard extends StatelessWidget {
  const _UnappliedCard({required this.items});

  final List<PrescriptionItem>? items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = items ?? const <PrescriptionItem>[];
    return _HomeCard(
      title: l10n.home_unappliedTitle,
      trailing: list.isEmpty ? null : _StatusTag(label: '${list.length}', tone: MedTone.error),
      expand: true,
      child: items == null
          ? const SingleChildScrollView(child: _SkeletonRows(count: 4))
          : list.isEmpty
          ? Center(child: _EmptyText(l10n.dashboard_unappliedPrescriptionsEmptyTitle))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final item = list[i];
                return _ListRow(
                  children: [
                    Expanded(
                      child: _TwoLines(
                        title: item.prescription?.hospitalization?.patient?.fullName ?? '—',
                        subtitle: [
                          item.medicine?.name,
                          if (item.time != null) _hm(item.time),
                        ].whereType<String>().join(' · '),
                      ),
                    ),
                    _StatusTag(label: l10n.home_delayed, tone: MedTone.error),
                  ],
                );
              },
            ),
    );
  }
}

class _ActivitiesCard extends StatelessWidget {
  const _ActivitiesCard({required this.movements, this.onShowAll});

  final List<PrescriptionItemMovement>? movements;
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = [...?movements]..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return _HomeCard(
      title: l10n.screenSaver_activityTitle,
      expand: true,
      trailing: onShowAll == null
          ? null
          : MedButton(
              label: l10n.home_showAll,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
              onPressed: onShowAll,
            ),
      child: movements == null
          ? const SingleChildScrollView(child: _SkeletonRows(count: 4))
          : list.isEmpty
          ? Center(child: _EmptyText(l10n.screenSaver_activityEmpty))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final m = list[i];
                final patient = m.prescriptionItem?.prescription?.hospitalization?.patient?.fullName;
                return _ListRow(
                  children: [
                    SizedBox(
                      width: 46,
                      child: Text(
                        _hm(m.createdAt),
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text2),
                      ),
                    ),
                    Expanded(
                      child: _TwoLines(
                        title: m.prescriptionItem?.medicine?.name ?? '—',
                        subtitle: [m.actorName, patient].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                      ),
                    ),
                    _StatusTag(label: m.type.label(context), tone: m.type.tone),
                  ],
                );
              },
            ),
    );
  }
}
