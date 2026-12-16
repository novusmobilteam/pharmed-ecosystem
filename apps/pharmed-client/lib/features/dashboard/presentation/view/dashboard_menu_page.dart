part of 'dashboard_screen.dart';

// [SWREQ-UI-NAV-001] [IEC 62304 §5.5]
// Menü sayfası (Claude Design C02): app bar'daki "Menü" sekmesi. Sunucunun
// kullanıcıya göre süzdüğü menü ağacı gruplar hâlinde (grup başlığı + sayı)
// büyük kartlarla listelenir. Mobil kabinde mobil olmayan menüler pasif
// görünür (dokunulamaz).
// Sınıf: Class A

class DashboardMenuPage extends ConsumerWidget {
  const DashboardMenuPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(dashboardNotifierProvider);
    final tree = notifier.menuTree ?? const <MenuItem>[];
    final isMobileDevice = notifier.deviceMode == CabinType.mobile;
    final locale = Localizations.localeOf(context);

    bool enabled(MenuItem m) => !isMobileDevice || (m.isMobile ?? false);

    // Çocuksuz kök menüler tek bir başlıksız grupta toplanır.
    final leaves = tree.where((m) => m.children.isEmpty && m.slug != 'dashboard').toList();
    final groups = tree.where((m) => m.children.isNotEmpty).toList();

    if (leaves.isEmpty && groups.isEmpty) {
      return Center(
        child: Text(
          context.l10n.screenSaver_noData,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text3),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1500 ? 4 : (constraints.maxWidth >= 1000 ? 3 : 2);
        final cardWidth = (constraints.maxWidth - 14 * (columns - 1)) / columns;

        Widget grid(List<MenuItem> items) => Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: _MenuCard(
                  item: item,
                  enabled: enabled(item),
                  locale: locale,
                  onTap: () => notifier.navigateTo(item.id ?? 0),
                ),
              ),
          ],
        );

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 28,
            children: [
              if (leaves.isNotEmpty) grid(leaves),
              for (final group in groups)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Row(
                      spacing: 10,
                      children: [
                        Text(
                          group.localizedName(locale),
                          style: const TextStyle(
                            fontFamily: MedFonts.title,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            '${group.children.length}',
                            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2),
                          ),
                        ),
                      ],
                    ),
                    grid(group.children),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.item, required this.enabled, required this.locale, required this.onTap});

  final MenuItem item;
  final bool enabled;
  final Locale locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = item.localizedDescription(locale);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: MedColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MedColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                spacing: 14,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: enabled ? MedColors.blueLight : MedColors.surface3,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      item.unicode?.toIcon ?? PhosphorIcons.squaresFour(),
                      size: 24,
                      color: enabled ? MedColors.blueText : MedColors.text3,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          item.localizedName(locale),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: MedFonts.sans,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        if (description.isNotEmpty)
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                          ),
                      ],
                    ),
                  ),
                  if (!enabled) Icon(PhosphorIcons.lock(), size: 18, color: MedColors.text3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
