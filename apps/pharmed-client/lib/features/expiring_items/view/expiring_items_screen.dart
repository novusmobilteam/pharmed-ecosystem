import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../widgets/widgets.dart';
import '../notifier/expiring_items_notifier.dart';

part 'table_view.dart';

/// SKT Yaklaşan Malzeme (Claude Design "Rapor – Client SKT Yaklaşan").
class ExpiringItemsScreen extends ConsumerWidget {
  const ExpiringItemsScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(expiringItemsNotifierProvider);
    final l10n = context.l10n;
    final windows = ExpiringItemsNotifier.windows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(menu: menu),
        const SizedBox(height: 20),
        MedTableToolbar(
          children: [
            MedSegmentedButton(
              labels: [for (final d in windows) l10n.expiringItems_tab_days('$d')],
              counts: [for (final d in windows) notifier.countFor(d)],
              selectedIndex: windows.indexOf(notifier.days),
              onChanged: (i) => notifier.selectWindow(windows[i]),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Expanded(child: TableView()),
      ],
    );
  }
}
