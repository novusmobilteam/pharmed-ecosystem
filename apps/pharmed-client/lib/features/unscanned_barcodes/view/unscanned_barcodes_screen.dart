import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/widgets.dart';
import '../notifier/unscanned_barcodes_notifier.dart';

part 'table_view.dart';

/// Okutulmayan Karekodlar (Claude Design C08): kapsam sekmeleri + arama,
/// seçim çubuğu ("n kalem seçildi · m karekod okutulacak", Seçilenleri okut),
/// dokunmatik tablo; satırda Okut → ortak karekod okutma dialogu.
class UnscannedBarcodesScreen extends ConsumerStatefulWidget {
  const UnscannedBarcodesScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  ConsumerState<UnscannedBarcodesScreen> createState() => _UnscannedBarcodesScreenState();
}

class _UnscannedBarcodesScreenState extends ConsumerState<UnscannedBarcodesScreen> {
  Set<Object> _selected = {};
  MedSort _sort = const MedSort('intake', descending: true);

  /// Kalemleri sırayla okutur; kullanıcı bir dialogu kapatırsa durur.
  Future<void> _scan(List<PrescriptionItem> items) async {
    final notifier = ref.read(unscannedBarcodesNotifierProvider);
    var scanned = false;
    for (final item in items) {
      if (!mounted) return;
      final outcome = await showQrScanDialog(
        context,
        request: QrScanRequest(
          operationLabel: context.l10n.qrScan_operationUnscanned,
          medicineName: item.medicine?.name ?? '—',
          requiredCount: notifier.requiredQrCountOf(item),
          expectedGtin: notifier.expectedGtinOf(item),
          allowPartialSubmit: true,
        ),
        onSubmit: (codes) => notifier.submit(item, codes),
      );
      if (outcome != QrScanOutcome.submitted) break;
      scanned = true;
      _selected.remove(item.id);
    }
    if (!mounted) return;
    setState(() => _selected = {..._selected});
    if (scanned) await notifier.reload();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(unscannedBarcodesNotifierProvider);
    final l10n = context.l10n;
    final selectedItems = notifier.items.where((i) => _selected.contains(i.id)).toList();
    final codeCount = selectedItems.fold<int>(0, (sum, i) => sum + notifier.requiredQrCountOf(i));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(menu: widget.menu),
        const SizedBox(height: 20),
        MedTableToolbar(
          children: [
            if (notifier.canShowStationScope)
              MedSegmentedButton(
                labels: [l10n.unscannedQr_scopeMine, l10n.unscannedQr_scopeStation],
                counts: [notifier.mineCount, notifier.stationCount],
                selectedIndex: notifier.stationScope ? 1 : 0,
                onChanged: (i) {
                  setState(() => _selected = {});
                  notifier.setStationScope(i == 1);
                },
              ),
          ],
          trailing: [MedSearchField(hintText: l10n.unscannedQr_searchHint, onChanged: notifier.search, width: 380)],
        ),
        const SizedBox(height: 16),
        if (selectedItems.isNotEmpty) ...[
          MedSelectionBar(
            selectedCount: selectedItems.length,
            label: l10n.unscannedQr_selectionLabel('${selectedItems.length}', '$codeCount'),
            onClear: () => setState(() => _selected = {}),
            actions: [
              MedButton(
                label: l10n.unscannedQr_scanSelected,
                prefixIcon: Icon(PhosphorIcons.scan(), size: 18),
                onPressed: () => _scan(selectedItems),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Expanded(
          child: _UnscannedTable(
            notifier: notifier,
            sort: _sort,
            onSortChanged: (s) => setState(() => _sort = s),
            selected: _selected,
            onSelectionChanged: (keys) => setState(() => _selected = keys),
            onScan: (item) => _scan([item]),
          ),
        ),
      ],
    );
  }
}
