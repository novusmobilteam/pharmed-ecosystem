part of 'prescription_screen.dart';

/// G08 sol liste: yatışlar (baş harf rozeti · ad · protokol · servis · oda).
/// Aktif / Taburcu segmenti, arama, kaydırdıkça sayfa. Seçili yatış sağdaki
/// detayda açılır.
class HospitalizationList extends StatefulWidget {
  const HospitalizationList({super.key, required this.notifier});

  final PrescriptionNotifier notifier;

  @override
  State<HospitalizationList> createState() => _HospitalizationListState();
}

class _HospitalizationListState extends State<HospitalizationList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final n = widget.notifier;
      if (_scroll.position.extentAfter < 240 && n.hasMore && !n.isLoadingMore && !n.isFetching) n.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = widget.notifier;
    final items = notifier.items;
    final selectedId = notifier.selectedHospitalization?.id;

    Widget body;
    if (notifier.isFetching && items.isEmpty) {
      body = const Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)));
    } else if (notifier.hasLoadError && items.isEmpty) {
      body = Center(
        child: MedButton(
          label: l10n.common_retryButton,
          size: MedButtonSize.sm,
          variant: MedButtonVariant.secondary,
          onPressed: notifier.fetch,
        ),
      );
    } else if (items.isEmpty) {
      body = Center(
        child: Text(
          l10n.managerDash_empty,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text4),
        ),
      );
    } else {
      body = ListView.builder(
        controller: _scroll,
        padding: const EdgeInsets.all(6),
        itemCount: items.length + (notifier.isLoadingMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= items.length) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))),
            );
          }
          final h = items[i];
          return _HospitalizationTile(
            hospitalization: h,
            selected: h.id != null && h.id == selectedId,
            onTap: () => notifier.openPanel(h),
          );
        },
      );
    }

    return Container(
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
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                MedSegmentedButton(
                  labels: [l10n.hospitalization_tabActive, l10n.hospitalization_tabDischarged],
                  counts: [notifier.showDischarged ? null : notifier.totalCount, notifier.showDischarged ? notifier.totalCount : null],
                  selectedIndex: notifier.showDischarged ? 1 : 0,
                  onChanged: (i) {
                    if ((i == 1) != notifier.showDischarged) notifier.toggleDischarged();
                  },
                ),
                MedSearchField(hintText: l10n.defDialog_searchHint, width: 336, onChanged: notifier.search),
              ],
            ),
          ),
          const Divider(height: 1, color: MedColors.border2),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _HospitalizationTile extends StatelessWidget {
  const _HospitalizationTile({required this.hospitalization, required this.selected, required this.onTap});

  final Hospitalization hospitalization;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = hospitalization;
    final name = h.patient?.fullName ?? '-';
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final room = h.bed?.room?.name ?? h.room?.name;
    final line = [h.physicalService?.name, room].whereType<String>().where((e) => e.isNotEmpty).join(' · ');
    return Material(
      color: selected ? MedColors.blueLight : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? MedColors.surface : MedColors.blueLight,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: MedColors.blueText,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? MedColors.blueText : MedColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [h.patient?.protocolNo, line].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
