import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../widgets/design_atoms.dart';
import '../../../widgets/cabin_shell_widgets/selection/cabin_assignment_list_view.dart';

/// Dolum listesi kalemleri (M03): dokunmatik tablo — İlaç (+ kabin), Konum,
/// Hedef, Doldurulan, Durum. Tamamlanmış ya da çekmece bilgisi olmayan satır
/// seçilemez.
class RefillListTableView extends StatelessWidget {
  const RefillListTableView({
    super.key,
    required this.items,
    required this.selectedItems,
    this.onToggle,
    this.isSelectable,
  });

  final List<RefillListDetail> items;
  final List<RefillListDetail> selectedItems;
  final ValueChanged<RefillListDetail>? onToggle;

  /// Satır seçime açık mı — verilmezse tüm satırlar seçilebilir sayılır.
  /// Tamamlanmış satırlar bu callback'ten bağımsız olarak HİÇ seçilemez.
  final bool Function(RefillListDetail)? isSelectable;

  bool _canToggle(RefillListDetail item) =>
      onToggle != null &&
      item.fillStatus != RefillListItemFillStatus.completed &&
      item.cabinAssignment?.cabinDrawerId != null &&
      (isSelectable?.call(item) ?? true);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final byKey = {for (final i in items) (i.id ?? identityHashCode(i)): i};
    final selectedKeys = {for (final s in selectedItems) s.id ?? identityHashCode(s)};

    return MedTouchTable<RefillListDetail>(
      rows: items,
      rowKey: (item) => item.id ?? identityHashCode(item),
      selectable: onToggle != null,
      selectedKeys: selectedKeys.cast<Object>().toSet(),
      onSelectionChanged: (next) {
        for (final k in {...next.difference(selectedKeys), ...selectedKeys.difference(next)}) {
          final item = byKey[k];
          if (item != null && _canToggle(item)) onToggle!(item);
        }
      },
      onRowTap: onToggle == null
          ? null
          : (item) {
              if (_canToggle(item)) onToggle!(item);
            },
      footerLabel: l10n.cabinAssignmentList_footer('${items.length}'),
      columns: [
        MedColumn(
          id: 'medicine',
          title: l10n.cabinAssignmentList_medicineColumn,
          flex: 3,
          cellBuilder: (_, item) =>
              MedTableCell.twoLine(item.medicine?.name ?? '—', item.cabinDrawer?.drawerSlot?.cabin?.name),
        ),
        MedColumn(
          id: 'location',
          title: l10n.cabinAssignmentList_locationColumn,
          flex: 1.4,
          cellBuilder: (_, item) => MedTableCell.mono(
            item.cabinAssignment == null
                ? item.position
                : compactAssignmentLocation(context, const [], item.cabinAssignment!),
          ),
        ),
        MedColumn(
          id: 'target',
          title: l10n.refillList_column_targetQuantity,
          width: 130,
          align: MedColumnAlign.end,
          cellBuilder: (_, item) => MedTableCell.number(item.plannedQuantityLabel),
        ),
        MedColumn(
          id: 'filled',
          title: l10n.refillList_column_filledQuantity,
          width: 140,
          align: MedColumnAlign.end,
          cellBuilder: (_, item) => MedTableCell.number(
            item.filledQuantityLabel ?? '0',
            tone: switch (item.fillStatus) {
              RefillListItemFillStatus.completed => MedTone.success,
              RefillListItemFillStatus.partial => MedTone.warning,
              RefillListItemFillStatus.notStarted => null,
            },
          ),
        ),
        MedColumn(
          id: 'status',
          title: l10n.unload_column_status,
          width: 150,
          cellBuilder: (_, item) => RefillListFillStatusBadge(status: item.fillStatus),
        ),
      ],
    );
  }
}

class RefillListFillStatusBadge extends StatelessWidget {
  const RefillListFillStatusBadge({super.key, required this.status});

  final RefillListItemFillStatus status;

  @override
  Widget build(BuildContext context) {
    return DsStatusPill.tone(
      label: status.label,
      tone: switch (status) {
        RefillListItemFillStatus.completed => MedTone.success,
        RefillListItemFillStatus.partial => MedTone.warning,
        RefillListItemFillStatus.notStarted => MedTone.neutral,
      },
    );
  }
}
