import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/widgets.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import '../drug_activity.dart';

part 'table_view.dart';
part 'detail_panel.dart';

/// İlaç Aktivite — istasyondaki hasta bazlı ilaç hareketleri.
///
/// Claude Design "Rapor – Client İlaç Aktivite": tarih + durum sekmeleri,
/// dokunmatik tablo (sonsuz kaydırma), satıra dokununca sağda detay paneli.
class DrugActivityScreen extends ConsumerWidget {
  const DrugActivityScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(menu: menu),
        const SizedBox(height: 20),
        const _Toolbar(),
        const SizedBox(height: 16),
        const Expanded(child: TableView()),
      ],
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(drugActivityNotifierProvider);
    final l10n = context.l10n;
    final range = notifier.startDate != null && notifier.endDate != null
        ? DateTimeRange(start: notifier.startDate!, end: notifier.endDate!)
        : null;

    return MedTableToolbar(
      children: [
        MedDateRangeButton(
          label: range == null
              ? l10n.dateFilter_allPreset
              : medFormatDateRange(context, range, todayLabel: l10n.common_todayLabel),
          onPressed: () async {
            final picked = await showMedDateRangePicker(context, initial: range, lastDate: ServerClock.now());
            if (picked != null) {
              notifier.setDateRange(DateTimeRange(start: picked.start.startOfDay, end: picked.end.endOfDay));
            }
          },
        ),
        MedSegmentedButton(
          labels: [
            l10n.drugActivity_tab_all,
            l10n.drugActivity_tab_applied,
            l10n.drugActivity_tab_return,
            l10n.drugActivity_tab_waste,
          ],
          selectedIndex: notifier.tab.index,
          onChanged: (i) => notifier.selectTab(DrugActivityTab.values[i]),
        ),
      ],
    );
  }
}
