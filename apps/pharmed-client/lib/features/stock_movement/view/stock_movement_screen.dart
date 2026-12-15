import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../widgets/widgets.dart';
import '../../service_selection/service_selection.dart';
import '../notifier/stock_movement_notifier.dart';
import '../widgets/stock_movement_palette.dart';
import '../widgets/stock_movement_timeline_chart.dart';

part 'stock_movement_table.dart';

/// Stok Hareket — istasyondaki tüm giriş ve çıkışlar.
///
/// Claude Design "Rapor – Client Stok Hareket": tarih aralığı, sayaçlı işlem
/// sekmeleri, arama ve kabin filtresi; özet kartları ve günlük hareket
/// grafiği; altında hareket tablosu.
///
/// Veri: manager "İstasyon Hareketleri" ile aynı kaynak (StationTransaction).
/// Aralıktaki tüm hareketler bir kez çekilir; sekme, kabin, arama ve
/// sıralama istemcide uygulanır (dokunmatik ekranda her dokunuşta istek yok).
class StockMovementScreen extends ConsumerStatefulWidget {
  const StockMovementScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  ConsumerState<StockMovementScreen> createState() => _StockMovementScreenState();
}

class _StockMovementScreenState extends ConsumerState<StockMovementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stationId = ref.read(activeServiceNotifierProvider).station?.id;
      if (stationId != null) {
        ref.read(stockMovementNotifierProvider).initialize(stationId: stationId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(stockMovementNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(menu: widget.menu),
        const SizedBox(height: 20),
        _Toolbar(notifier: notifier),
        if (notifier.isTruncated) ...[
          const SizedBox(height: 12),
          MedBanner(
            title: context.l10n.movement_truncatedWarning(notifier.summary.totalCount),
            tone: MedTone.warning,
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: 212,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 560, child: _StatGrid(notifier: notifier)),
              const SizedBox(width: 20),
              Expanded(child: _ChartCard(notifier: notifier)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(child: _MovementTable(notifier: notifier)),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.notifier});
  final StockMovementNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final groups = StockMovementGroup.values;
    return MedTableToolbar(
      children: [
        MedDateRangeButton(
          label: medFormatDateRange(
            context,
            DateTimeRange(start: notifier.rangeStart, end: notifier.rangeEnd),
            todayLabel: l10n.common_todayLabel,
          ),
          onPressed: () async {
            final picked = await showMedDateRangePicker(
              context,
              initial: DateTimeRange(start: notifier.rangeStart, end: notifier.rangeEnd),
              lastDate: ServerClock.now(),
            );
            if (picked != null) notifier.setCustomRange(picked.start, picked.end);
          },
        ),
        MedSegmentedButton(
          labels: [for (final g in groups) g.label(context)],
          counts: [for (final g in groups) notifier.statOf(g).count],
          selectedIndex: notifier.group.index,
          onChanged: (i) => notifier.selectGroup(groups[i]),
        ),
      ],
      trailing: [
        MedSearchField(hintText: l10n.movement_searchHint, width: 340, onChanged: notifier.setSearch),
        if (notifier.availableCabins.length > 1)
          Builder(
            builder: (btnCtx) => MedFilterButton(
              activeCount: notifier.selectedCabinIds.length,
              onPressed: () => showMedPopover<void>(
                btnCtx,
                anchor: medGlobalRect(btnCtx),
                width: 320,
                builder: (_) => _CabinFilter(notifier: notifier),
              ),
            ),
          ),
      ],
    );
  }
}

/// Kabin filtresi (birden fazla kabin varsa). Değişiklik anında uygulanır.
class _CabinFilter extends StatefulWidget {
  const _CabinFilter({required this.notifier});
  final StockMovementNotifier notifier;

  @override
  State<_CabinFilter> createState() => _CabinFilterState();
}

class _CabinFilterState extends State<_CabinFilter> {
  @override
  Widget build(BuildContext context) {
    final n = widget.notifier;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.movement_cabinFilterTitle,
            style: const TextStyle(
              fontFamily: MedFonts.mono,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
              color: MedColors.text3,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cabin in n.availableCabins)
                MedSelectable(
                  label: cabin.cabinName,
                  count: cabin.count,
                  selected: n.selectedCabinIds.contains(cabin.cabinId),
                  onTap: () => setState(() => n.toggleCabin(cabin.cabinId)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.notifier});
  final StockMovementNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget card(StockMovementGroup g) {
      final stat = notifier.statOf(g);
      final sub = g == StockMovementGroup.intake
          ? l10n.movement_stat_patients('${stat.patients}')
          : l10n.movement_stat_quantity(stat.quantity.formatFractional);
      return _StatCard(group: g, value: stat.count, subtitle: sub, onTap: () => notifier.selectGroup(g));
    }

    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card(StockMovementGroup.refill)),
              const SizedBox(width: 12),
              Expanded(child: card(StockMovementGroup.intake)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: card(StockMovementGroup.refund)),
              const SizedBox(width: 12),
              Expanded(child: card(StockMovementGroup.waste)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.group, required this.value, required this.subtitle, required this.onTap});

  final StockMovementGroup group;
  final int value;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: medCardDecoration(compact: false),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: medToneBaseColor(group.tone), borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(width: 8),
                Text(
                  group.label(context),
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$value',
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: MedColors.text,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.notifier});
  final StockMovementNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final summary = notifier.summary;
    final present = summary.byType.map((t) => t.type).toSet();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      decoration: medCardDecoration(compact: false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                context.l10n.movement_chart_dailyTitle,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text2,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 18,
                  runSpacing: 4,
                  children: [
                    for (final type in StationTransactionType.values.where(present.contains))
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: StockMovementPalette.of(type),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            type.label(context),
                            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: summary.isEmpty
                ? Center(
                    child: notifier.isFetching
                        ? const MedSkeleton(height: 120)
                        : Text(
                            context.l10n.movement_emptyDescription,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                          ),
                  )
                : StockMovementTimelineChart(summary: summary),
          ),
        ],
      ),
    );
  }
}

extension on StockMovementGroup {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      StockMovementGroup.all => l10n.movement_group_all,
      StockMovementGroup.refill => l10n.movement_group_refill,
      StockMovementGroup.intake => l10n.movement_group_intake,
      StockMovementGroup.refund => l10n.movement_group_refund,
      StockMovementGroup.waste => l10n.movement_group_waste,
    };
  }
}
