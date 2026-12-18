// [SWREQ-CLI-CABIN-SEL-001] [IEC 62304 §5.5]
// Kabin işlem seçim ekranlarının (dolum, sayım, boşaltma, atama…) sağ ilaç
// listesi — Claude Design M01: dokunmatik tablo (MedTouchTable), solda işaret
// kutusu, İlaç (ad + barkod) · Konum · Stok · Min/Kr/Maks · Seviye · SKT.
// Seçim mantığı (göz / serum avadanlığı / atama bazlı) çağırandadır; tablo
// yalnızca hangi satırın seçili olduğunu sorar ve değişen satırı bildirir.
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'serum_location_label.dart';

/// Stok seviyesi: kritik ≤ kritik miktar, düşük ≤ min miktar.
MedCellStockLevel assignmentStockLevel(MedicineAssignment a) {
  final current = a.totalQuantity;
  if (current <= a.criticalQuantity.toDouble()) return MedCellStockLevel.critical;
  if (current <= a.minQuantity.toDouble()) return MedCellStockLevel.low;
  return MedCellStockLevel.ok;
}

/// Kübik satır harfi: 1 → A, 2 → B …
String kubikRowLetter(int? row) => row == null || row < 1 ? '?' : String.fromCharCode(64 + row);

/// Kısa göz etiketi — iç yerleşim ızgarası ile listedeki Konum aynı dili
/// konuşur: birim doz "G2", kübik "C4" (satır harfi + sütun).
String compactUnitLabel(DrawerUnit? unit, {required bool kubik}) {
  if (unit == null) return '—';
  if (kubik) return '${kubikRowLetter(unit.orderNo)}${unit.compartmentNo ?? '?'}';
  return 'G${unit.compartmentNo ?? unit.orderNo ?? '?'}';
}

/// Atamanın kısa konumu: "Ç1 · G2", "Ç3 · C4" ya da serum etiketi.
String compactAssignmentLocation(BuildContext context, List<DrawerGroup> groups, MedicineAssignment a) {
  final serumCellId = a.cabinDrawerDetailId;
  if (serumCellId != null) {
    final cell = a.cabinDrawerDetail?.firstWhereOrNull((c) => c.id == serumCellId);
    return serumAssignmentLocationLabel(context, groups, a) ??
        context.l10n.assignment_idle_serumLocationLabel(a.drawerUnit?.orderNo ?? 0, cell?.stepNo ?? 0);
  }
  final slot = a.drawerUnit?.drawerSlot;
  final drawer = a.isKubikType ? (slot?.address ?? slot?.orderNumber) : (slot?.orderNumber ?? slot?.address);
  // "02" gibi adresler Konum kartlarıyla aynı biçimde "Ç2" yazılır.
  final no = drawer is String ? (int.tryParse(drawer) ?? drawer) : drawer;
  return 'Ç${no ?? '?'} · ${compactUnitLabel(a.drawerUnit, kubik: a.isKubikType)}';
}

class CabinAssignmentListView extends StatefulWidget {
  const CabinAssignmentListView({
    super.key,
    required this.items,
    required this.selectedItemIds,
    this.onToggle,
    this.selectedCellIds = const {},
    this.onToggleCell,
    this.isAssignmentSelected,
    this.onToggleAssignment,
    this.onDelete,
    this.onReplace,
    this.cabinLabelOf,
    this.showMiad = false,
    this.groups = const [],
    this.blockedReasonOf,
    this.onRowTap,
    this.showStock = true,
  });

  /// false → Stok ve Seviye sütunları gizlenir (stok taşımayan atama
  /// servisleriyle beslenen ekranlar, ör. ilaç atama).
  final bool showStock;

  /// Seçim yokken satıra dokunma (ör. ilaç atamada düzenlemeyi açar).
  final ValueChanged<MedicineAssignment>? onRowTap;

  /// Satır seçilemiyorsa nedeni (ör. "Yetki yok") — Seviye sütununda kırmızı
  /// rozet olarak gösterilir. Seçim kuralı çağıranın toggle'ındadır.
  final String? Function(MedicineAssignment assignment)? blockedReasonOf;

  /// Kabin yerleşimi — serum atamasının raf/avadanlık/göz konumu buradan
  /// çözülür (#309). Boşsa atamanın kendi kaydına düşülür.
  final List<DrawerGroup> groups;

  final List<MedicineAssignment> items;
  final Set<int> selectedItemIds;
  final ValueChanged<int>? onToggle;

  /// Serum avadanlığı atamaları (cabinDrawerDetailId'li) göz bazında seçilir.
  /// [onToggleCell] verilmezse bu satırlar [onToggle] ile raf bazında seçilir.
  final Set<int> selectedCellIds;
  final ValueChanged<int>? onToggleCell;

  /// Verilirse serum satırları ATAMA bazında seçilir (avadanlık yerine).
  /// Açık Raf'ta aynı avadanlıkta birden çok ilaç olduğu için gereklidir.
  final bool Function(MedicineAssignment assignment)? isAssignmentSelected;
  final ValueChanged<MedicineAssignment>? onToggleAssignment;
  final ValueChanged<MedicineAssignment>? onDelete;
  final ValueChanged<MedicineAssignment>? onReplace;

  /// Verilirse konumun başına kabin adı eklenir — istasyon geneli listelerde
  /// satırın hangi kabine ait olduğunu belirtir.
  final String? Function(MedicineAssignment assignment)? cabinLabelOf;

  /// true → "SKT" sütunu: gözdeki stokların EN ERKEN SKT'si.
  /// Geçmişse kırmızı, [_expiringSoonDays] gün içindeyse turuncu.
  final bool showMiad;

  @override
  State<CabinAssignmentListView> createState() => _CabinAssignmentListViewState();
}

class _CabinAssignmentListViewState extends State<CabinAssignmentListView> {
  static const _expiringSoonDays = 30;

  MedSort? _sort;

  /// Pozitif miktarlı stokların en erken anlamlı SKT'si. Boş göz işaret
  /// tarihi (2099) yok sayılır. Serum avadanlığı satırında yalnızca o gözün
  /// stokları.
  static DateTime? _earliestMiad(MedicineAssignment assignment) {
    final cellId = assignment.cabinDrawerDetailId;
    DateTime? earliest;
    for (final s in assignment.stocks ?? const <CabinStock>[]) {
      if (cellId != null && s.cabinDrawerDetailId != cellId) continue;
      final d = s.miadDate;
      if ((s.quantity ?? 0) <= 0 || d == null || d.year >= 2099) continue;
      if (earliest == null || d.isBefore(earliest)) earliest = d;
    }
    return earliest;
  }

  bool get _selectable =>
      widget.onToggle != null || widget.onToggleCell != null || widget.onToggleAssignment != null;

  /// Satırın kararlı anahtarı (seçim diff'i için).
  Object _key(MedicineAssignment a) =>
      a.cabinDrawerDetailId != null ? 'c${a.cabinDrawerDetailId}:${a.id}' : 'u${a.cabinDrawerId}:${a.id}';

  bool _isSelected(MedicineAssignment a) {
    final serumCellId = a.cabinDrawerDetailId;
    if (serumCellId != null && widget.isAssignmentSelected != null && widget.onToggleAssignment != null) {
      return widget.isAssignmentSelected!(a);
    }
    if (serumCellId != null && widget.onToggleCell != null) return widget.selectedCellIds.contains(serumCellId);
    final id = a.cabinDrawerId;
    return id != null && widget.selectedItemIds.contains(id);
  }

  void _toggle(MedicineAssignment a) {
    final serumCellId = a.cabinDrawerDetailId;
    if (serumCellId != null && widget.isAssignmentSelected != null && widget.onToggleAssignment != null) {
      widget.onToggleAssignment!(a);
    } else if (serumCellId != null && widget.onToggleCell != null) {
      widget.onToggleCell!(serumCellId);
    } else if (a.cabinDrawerId case final id? when widget.onToggle != null) {
      widget.onToggle!(id);
    }
  }

  String _location(MedicineAssignment a) => compactAssignmentLocation(context, widget.groups, a);

  List<MedicineAssignment> _sorted() {
    final sort = _sort;
    if (sort == null) return widget.items;
    int cmp(MedicineAssignment a, MedicineAssignment b) => switch (sort.columnId) {
      'location' => '${widget.cabinLabelOf?.call(a) ?? ''}${_location(a)}'.compareTo(
        '${widget.cabinLabelOf?.call(b) ?? ''}${_location(b)}',
      ),
      'stock' => a.totalQuantity.compareTo(b.totalQuantity),
      'level' => assignmentStockLevel(b).index.compareTo(assignmentStockLevel(a).index),
      'miad' => (_earliestMiad(a) ?? DateTime(2100)).compareTo(_earliestMiad(b) ?? DateTime(2100)),
      _ => (a.medicine?.name ?? '').compareTo(b.medicine?.name ?? ''),
    };
    return [...widget.items]..sort((a, b) => sort.descending ? cmp(b, a) : cmp(a, b));
  }

  @override
  Widget build(BuildContext context) {
    final rows = _sorted();
    final byKey = {for (final a in rows) _key(a): a};
    final selectedKeys = {for (final a in rows) if (_isSelected(a)) _key(a)};

    return MedTouchTable<MedicineAssignment>(
      columns: _columns(context),
      rows: rows,
      rowKey: _key,
      sort: _sort,
      onSortChanged: (s) => setState(() => _sort = s),
      selectable: _selectable,
      selectedKeys: selectedKeys,
      onSelectionChanged: (next) {
        for (final k in {...next.difference(selectedKeys), ...selectedKeys.difference(next)}) {
          final a = byKey[k];
          if (a != null) _toggle(a);
        }
      },
      onRowTap: _selectable ? _toggle : widget.onRowTap,
      footerLabel: context.l10n.cabinAssignmentList_footer('${rows.length}'),
    );
  }

  List<MedColumn<MedicineAssignment>> _columns(BuildContext context) {
    final l10n = context.l10n;
    return [
      MedColumn(
        id: 'medicine',
        title: l10n.cabinAssignmentList_medicineColumn,
        flex: 3,
        sortable: true,
        cellBuilder: (_, a) => MedTableCell.twoLine(a.medicine?.name ?? '—', a.medicine?.barcode),
      ),
      MedColumn(
        id: 'location',
        title: l10n.cabinAssignmentList_locationColumn,
        flex: 1.6,
        sortable: true,
        // Konum kodu üstte (iç yerleşimle aynı); kabin adı altta, sığmazsa kısalır.
        cellBuilder: (_, a) {
          final cabin = widget.cabinLabelOf?.call(a);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(_location(a), style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 15, color: MedColors.text)),
              if (cabin != null && cabin.isNotEmpty)
                Text(
                  cabin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                ),
            ],
          );
        },
      ),
      if (widget.showStock)
      MedColumn(
        id: 'stock',
        title: l10n.cabinAssignmentList_stockColumn,
        width: 90,
        align: MedColumnAlign.end,
        sortable: true,
        cellBuilder: (_, a) => MedTableCell.number(_num(a.totalQuantity)),
      ),
      MedColumn(
        id: 'limits',
        title: l10n.cabinAssignmentList_limitsColumn,
        width: 150,
        cellBuilder: (_, a) => MedTableCell.mono(
          '${_num(a.minQuantity)} / ${_num(a.criticalQuantity)} / ${_num(a.maxQuantity)}',
        ),
      ),
      if (widget.showStock)
      MedColumn(
        id: 'level',
        title: l10n.cabinAssignmentList_levelColumn,
        width: 130,
        sortable: true,
        cellBuilder: (_, a) => switch (widget.blockedReasonOf?.call(a)) {
          final reason? => MedTableCell.badge(reason, tone: MedTone.error),
          _ => _levelBadge(context, a),
        },
      ),

      if (widget.showMiad)
        MedColumn(
          id: 'miad',
          title: l10n.cabinAssignmentList_miadColumn,
          width: 110,
          sortable: true,
          cellBuilder: (_, a) {
            final miad = _earliestMiad(a);
            if (miad == null) return MedTableCell.empty();
            final color = miad.isExpiredMiad
                ? MedColors.redText
                : (miad.difference(todayDateOnly()).inDays <= _expiringSoonDays ? MedColors.amberText : MedColors.text);
            return Text(
              DateFormat('MM.yyyy').format(miad),
              style: TextStyle(fontFamily: MedFonts.mono, fontSize: 15, color: color),
            );
          },
        ),
      if (widget.onDelete != null || widget.onReplace != null)
        MedColumn(
          id: 'actions',
          title: '',
          width: 110,
          align: MedColumnAlign.end,
          cellBuilder: (_, a) {
            // [Madde 10] Atama yalnızca stok 0'ken silinir/değiştirilir.
            if (a.totalQuantity > 0) return const SizedBox.shrink();
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.onReplace != null)
                  IconButton(
                    icon: Icon(PhosphorIcons.arrowsClockwise(), size: 20, color: MedColors.blue),
                    tooltip: l10n.cabinAssignmentList_replaceTooltip,
                    onPressed: () => widget.onReplace!(a),
                  ),
                if (widget.onDelete != null)
                  IconButton(
                    icon: Icon(PhosphorIcons.trash(), size: 20, color: MedColors.red),
                    tooltip: l10n.cabinAssignmentList_deleteTooltip,
                    onPressed: () => widget.onDelete!(a),
                  ),
              ],
            );
          },
        ),
    ];
  }

  Widget _levelBadge(BuildContext context, MedicineAssignment a) {
    final l10n = context.l10n;
    return switch (assignmentStockLevel(a)) {
      MedCellStockLevel.critical => MedTableCell.badge(l10n.cabinAssignmentList_levelCritical, tone: MedTone.error),
      MedCellStockLevel.low => MedTableCell.badge(l10n.cabinAssignmentList_levelLow, tone: MedTone.warning),
      MedCellStockLevel.ok => MedTableCell.badge(l10n.cabinAssignmentList_levelNormal, tone: MedTone.success),
    };
  }

  static String _num(num v) => v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
}
