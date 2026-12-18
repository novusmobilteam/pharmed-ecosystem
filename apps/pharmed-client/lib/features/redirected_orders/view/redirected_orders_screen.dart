import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/widgets.dart';
import '../notifier/redirected_orders_notifier.dart';

part 'table_view.dart';

/// Yönlendirilmiş Order'lar (Claude Design C23): Bekleyen / Tümü sekmeleri,
/// arama, dokunmatik tablo; bekleyen satırda onaylı "İptal".
class RedirectedOrdersScreen extends ConsumerStatefulWidget {
  const RedirectedOrdersScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  ConsumerState<RedirectedOrdersScreen> createState() => _RedirectedOrdersScreenState();
}

class _RedirectedOrdersScreenState extends ConsumerState<RedirectedOrdersScreen> {
  bool _pendingOnly = true;
  String _query = '';
  MedSort _sort = const MedSort('date', descending: true);

  bool _matches(RedirectedOrder o) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return [
      _patientName(o),
      o.materialName,
      o.stationName,
    ].whereType<String>().any((s) => s.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(redirectedOrdersNotifierProvider);
    final l10n = context.l10n;
    final all = notifier.orders;
    final pending = all.where(_isPending).toList();
    final rows = (_pendingOnly ? pending : all).where(_matches).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(menu: widget.menu),
        const SizedBox(height: 20),
        MedTableToolbar(
          children: [
            MedSegmentedButton(
              labels: [l10n.redirectedOrders_tabPending, l10n.redirectedOrders_tabAll],
              counts: [pending.length, all.length],
              selectedIndex: _pendingOnly ? 0 : 1,
              onChanged: (i) => setState(() => _pendingOnly = i == 0),
            ),
          ],
          trailing: [
            MedSearchField(
              hintText: l10n.redirectedOrders_searchHint,
              width: 380,
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _RedirectedTable(
            notifier: notifier,
            rows: rows,
            sort: _sort,
            onSortChanged: (s) => setState(() => _sort = s),
            onClearFilters: _query.isEmpty && _pendingOnly ? null : () => setState(() => _pendingOnly = false),
          ),
        ),
      ],
    );
  }
}
