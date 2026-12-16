part of 'dashboard_screen.dart';

// [SWREQ-UI-NAV-001] [IEC 62304 §5.5]
// Menü sayfası (Claude Design C02): app bar'daki "Menü" sekmesi.
//   • Üstte menü araması.
//   • "Sık kullanılan" kabin işlemleri (büyük kartlar).
//   • Sunucunun kullanıcıya göre süzdüğü menü grupları sütun kartları
//     hâlinde: grup başlığı + sayı, satırda ikon · ad · (sayaç) · ok.
// Mobil kabinde mobil olmayan menüler kilitli ("Yetki yok") görünür.
// Sınıf: Class A

/// "Sık kullanılan" satırı — kullanıcının menüsünde olanlar, bu sırayla.
const _frequentRoutes = ['drug-refill', 'drug-census', 'drug-unload', 'drug-intake'];

class DashboardMenuPage extends ConsumerStatefulWidget {
  const DashboardMenuPage({super.key});

  @override
  ConsumerState<DashboardMenuPage> createState() => _DashboardMenuPageState();
}

class _DashboardMenuPageState extends ConsumerState<DashboardMenuPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = ref.watch(dashboardNotifierProvider);
    final tree = notifier.menuTree ?? const <MenuItem>[];
    final flat = notifier.flattenedMenus ?? const <MenuItem>[];
    final isMobileDevice = notifier.deviceMode == CabinType.mobile;
    final locale = Localizations.localeOf(context);

    bool enabled(MenuItem m) => !isMobileDevice || (m.isMobile ?? false);

    // Ekranlarda zaten sayılan uyarılar menü satırında sayaç olarak.
    int? countFor(MenuItem m) => switch (m.slug) {
      'unscanned-barcodes' => notifier.unreadQrCodes.length,
      'expiring-materials' => notifier.expiringStocks.length,
      _ => null,
    };

    final q = _query.trim().toLowerCase();
    bool matches(MenuItem m) => q.isEmpty || m.localizedName(locale).toLowerCase().contains(q);

    // Çocuksuz kök menüler (ana sayfa hariç) başlıksız bir grupta.
    final looseLeaves = tree.where((m) => m.children.isEmpty && m.slug != 'dashboard' && matches(m)).toList();
    final groups = [
      for (final g in tree.where((m) => m.children.isNotEmpty)) (group: g, items: g.children.where(matches).toList()),
    ].where((g) => g.items.isNotEmpty).toList();

    final frequent = [for (final route in _frequentRoutes) ?flat.firstWhereOrNull((m) => m.slug == route)];

    void open(MenuItem m) => notifier.navigateTo(m.id ?? 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1400 ? 4 : (constraints.maxWidth >= 1000 ? 3 : 2);

        final groupCards = [
          if (looseLeaves.isNotEmpty)
            _MenuGroupCard(
              title: null,
              icon: null,
              items: looseLeaves,
              enabled: enabled,
              countFor: countFor,
              locale: locale,
              onTap: open,
            ),
          for (final g in groups)
            _MenuGroupCard(
              title: g.group.localizedName(locale),
              icon: g.group.unicode?.toIcon,
              items: g.items,
              enabled: enabled,
              countFor: countFor,
              locale: locale,
              onTap: open,
            ),
        ];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Row(
                spacing: 20,
                children: [
                  SizedBox(
                    width: math.min(700, constraints.maxWidth * 0.45),
                    child: MedSearchField(
                      hintText: l10n.menuPage_searchHint,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  if (isMobileDevice)
                    Flexible(
                      child: Text(
                        l10n.menuPage_lockedHint,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                      ),
                    ),
                ],
              ),
              if (q.isEmpty && frequent.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    for (var i = 0; i < columns; i++)
                      Expanded(
                        child: i < frequent.length
                            ? _FrequentCard(item: frequent[i], locale: locale, onTap: () => open(frequent[i]))
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              if (groupCards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    q.isEmpty ? l10n.screenSaver_noData : l10n.managerShell_menuSearchEmpty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text3),
                  ),
                )
              else
                for (var start = 0; start < groupCards.length; start += columns)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 20,
                      children: [
                        for (var i = start; i < start + columns; i++)
                          Expanded(child: i < groupCards.length ? groupCards[i] : const SizedBox.shrink()),
                      ],
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

// ignore: unused_element
class _FrequentCard extends StatelessWidget {
  const _FrequentCard({required this.item, required this.locale, required this.onTap});

  final MenuItem item;
  final Locale locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Alım (hastaya veriliş) yeşil, diğer kabin işlemleri mavi.
    final isIntake = item.slug == 'drug-intake';
    return Material(
      color: MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: MedColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: isIntake ? MedColors.greenLight : MedColors.blueLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  item.unicode?.toIcon ?? PhosphorIcons.squaresFour(),
                  size: 28,
                  color: isIntake ? MedColors.greenText : MedColors.blueText,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.localizedName(locale),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.menuPage_frequent,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuGroupCard extends StatelessWidget {
  const _MenuGroupCard({
    required this.title,
    required this.icon,
    required this.items,
    required this.enabled,
    required this.countFor,
    required this.locale,
    required this.onTap,
  });

  /// null → başlıksız grup (çocuksuz kök menüler).
  final String? title;
  final IconData? icon;
  final List<MenuItem> items;
  final bool Function(MenuItem) enabled;
  final int? Function(MenuItem) countFor;
  final Locale locale;
  final ValueChanged<MenuItem> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              spacing: 14,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon ?? PhosphorIcons.folder(), size: 24, color: MedColors.blueText),
                ),
                Expanded(
                  child: Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                // Text(
                //   '${items.length}',
                //   style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text3),
                // ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: MedColors.border2),
            const SizedBox(height: 8),
          ],
          for (final item in items)
            _MenuRow(
              item: item,
              enabled: enabled(item),
              count: countFor(item),
              locale: locale,
              onTap: () => onTap(item),
            ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.item,
    required this.enabled,
    required this.count,
    required this.locale,
    required this.onTap,
  });

  final MenuItem item;
  final bool enabled;
  final int? count;
  final Locale locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = enabled ? MedColors.text : MedColors.text4;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            spacing: 16,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(12)),
                child: Icon(
                  item.unicode?.toIcon ?? PhosphorIcons.squaresFour(),
                  size: 22,
                  color: enabled ? MedColors.text2 : MedColors.text4,
                ),
              ),
              Expanded(
                child: Text(
                  item.localizedName(locale),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              if (!enabled)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(PhosphorIcons.lock(), size: 14, color: MedColors.text4),
                    Text(
                      context.l10n.menuPage_noAccess,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text4),
                    ),
                  ],
                )
              else if (count != null && count! > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 26),
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: MedColors.red, borderRadius: BorderRadius.circular(13)),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      fontFamily: MedFonts.mono,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              Icon(PhosphorIcons.caretRight(), size: 18, color: enabled ? MedColors.text3 : MedColors.text4),
            ],
          ),
        ),
      ),
    );
  }
}
