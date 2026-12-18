import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/widgets.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../auth/notifier/auth_notifier.dart';
import '../notifier/inventory_notifier.dart';
import '../receipts/inventory_receipt.dart';

part 'table_view.dart';

/// İstasyon Envanteri (Claude Design C08 kalıbı): başlıkta "Çıktı al",
/// arama, dokunmatik tablo (ilaç, kabin, konum, miktar).
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String _query = '';
  MedSort _sort = const MedSort('medicine', descending: false);

  bool _matches(MedicineAssignment a) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return [a.medicine?.name, a.medicine?.barcode, a.cabin?.name]
        .whereType<String>()
        .any((s) => s.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(inventoryNotifierProvider);
    final l10n = context.l10n;
    final rows = notifier.items.where(_matches).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(
          menu: widget.menu,
          trailing: ReceiptPrintButton(
            enabled: !notifier.isFetchingItems && notifier.items.isNotEmpty,
            buildReceipt: () => buildInventoryReceipt(
              items: notifier.items,
              operatorName: ref.read(authNotifierProvider.notifier).currentUser?.fullName,
            ),
          ),
        ),
        const SizedBox(height: 20),
        MedTableToolbar(
          children: const [],
          trailing: [
            MedSearchField(
              hintText: l10n.stationInventory_searchHint,
              width: 380,
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _InventoryTable(
            rows: rows,
            isLoading: notifier.isFetchingItems,
            sort: _sort,
            onSortChanged: (s) => setState(() => _sort = s),
          ),
        ),
      ],
    );
  }
}
