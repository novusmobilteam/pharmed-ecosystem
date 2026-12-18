// [SWREQ-CLI-CABIN-SERUM-COMPARTMENT-001] [IEC 62304 §5.5]
// [#309] Gözlere bölünmüş serum avadanlığı (kilitsiz raf). Kabin görselinde
// avadanlığa dokununca gözleri önden arkaya listeler; her gözde tek ilaç.
//   - İlaç atama: göz seçilir ([onOpenCompartment]) — boş gözde yeni atama,
//     dolu gözde mevcut atamanın düzenlenmesi.
//   - İşlem seçim ekranları (dolum/sayım/boşaltma/imha): ilaçlı gözler ayrı
//     ayrı seçilir ([onToggle]).
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'serum_items_list.dart';

/// [tray]'in gözlerindeki atamalar: göz no (1 en ön) → atama. Avadanlığın
/// kendi id'sine yapılmış eski atama tek gözlü avadanlıkta 1. göze düşer.
Map<int, MedicineAssignment> trayCompartmentAssignments(SerumTray tray, Iterable<MedicineAssignment> assignments) {
  final inTray = AssignmentSelection.trayAssignments(tray, assignments);
  return {
    for (final no in tray.compartmentNos)
      if (tray.cellIdOf(no) case final cellId?)
        if (inTray.firstWhereOrNull((a) => a.cabinDrawerDetailId == cellId) case final a?) no: a,
  };
}

Future<void> showTrayCompartmentsDialog({
  required BuildContext context,
  required int shelfNo,
  required int trayStepNo,
  required SerumTray tray,
  required List<MedicineAssignment> assignments,
  ValueChanged<int>? onOpenCompartment,
  bool Function(MedicineAssignment assignment)? isSelected,
  bool Function(MedicineAssignment assignment)? canSelect,
  ValueChanged<MedicineAssignment>? onToggle,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _TrayCompartmentsDialog(
      shelfNo: shelfNo,
      trayStepNo: trayStepNo,
      tray: tray,
      assignments: assignments,
      onOpenCompartment: onOpenCompartment,
      isSelected: isSelected,
      canSelect: canSelect,
      onToggle: onToggle,
    ),
  );
}

class _TrayCompartmentsDialog extends StatefulWidget {
  const _TrayCompartmentsDialog({
    required this.shelfNo,
    required this.trayStepNo,
    required this.tray,
    required this.assignments,
    this.onOpenCompartment,
    this.isSelected,
    this.canSelect,
    this.onToggle,
  });

  final int shelfNo;
  final int trayStepNo;
  final SerumTray tray;
  final List<MedicineAssignment> assignments;
  final ValueChanged<int>? onOpenCompartment;
  final bool Function(MedicineAssignment)? isSelected;
  final bool Function(MedicineAssignment)? canSelect;
  final ValueChanged<MedicineAssignment>? onToggle;

  @override
  State<_TrayCompartmentsDialog> createState() => _TrayCompartmentsDialogState();
}

class _TrayCompartmentsDialogState extends State<_TrayCompartmentsDialog> {
  bool get _isAssignMode => widget.onOpenCompartment != null;

  late final Map<int, MedicineAssignment> _byNo = trayCompartmentAssignments(widget.tray, widget.assignments);

  /// Seçim modunda pencere içi seçim; "Seçimi uygula" ile notifier'a aktarılır.
  late final Set<MedicineAssignment> _picked = {
    for (final a in _byNo.values)
      if (widget.isSelected?.call(a) ?? false) a,
  };

  bool _selectable(MedicineAssignment a) => widget.onToggle != null && (widget.canSelect?.call(a) ?? true);

  void _open(int compartmentNo) {
    Navigator.of(context).pop();
    widget.onOpenCompartment?.call(compartmentNo);
  }

  void _toggle(MedicineAssignment a) => setState(() => _picked.contains(a) ? _picked.remove(a) : _picked.add(a));

  void _apply() {
    Navigator.of(context).pop();
    for (final a in _byNo.values) {
      final was = widget.isSelected?.call(a) ?? false;
      if (was != _picked.contains(a) && _selectable(a)) widget.onToggle?.call(a);
    }
  }

  // Claude Design M02 · SerumShelfItemsDialog düzeni: gözler arka üstte, ön
  // altta (avadanlığa önden bakan kullanıcının gördüğü sıra; 1. göz en altta).
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tray = widget.tray;
    final title = l10n.cabinOperation_serumTrayTitle(widget.shelfNo, widget.trayStepNo);
    final hint = _isAssignMode ? l10n.cabinOperation_trayCompartmentsAssignHint : l10n.cabinOperation_trayCompartmentsSelectHint;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.cabinOperation_trayCompartmentFill('${_byNo.length}', '${tray.compartmentCount}'),
          style: MedTextStyles.bodySm(color: MedColors.text3),
        ),
        const SizedBox(height: MedSpacing.sm),
        SerumItemsFrame(
          children: [
            for (var i = 0; i < tray.compartmentCount; i++) _row(context, tray.compartmentCount - i),
          ],
        ),
      ],
    );

    if (_isAssignMode || widget.onToggle == null) {
      return MedAlertDialog(
        icon: PhosphorIcons.rows(),
        title: title,
        message: hint,
        content: content,
        confirmLabel: l10n.common_closeButton,
        confirmVariant: MedButtonVariant.secondary,
        onConfirm: () => Navigator.of(context).pop(),
      );
    }
    return MedAlertDialog(
      icon: PhosphorIcons.rows(),
      title: title,
      message: hint,
      content: content,
      cancelLabel: l10n.common_dismissButton,
      confirmLabel: l10n.cabinOperation_applySelection('${_picked.length}'),
      confirmIcon: Icon(PhosphorIcons.check()),
      onConfirm: _apply,
    );
  }

  Widget _row(BuildContext context, int no) {
    final l10n = context.l10n;
    final tray = widget.tray;
    final a = _byNo[no];
    final registered = tray.cellIdOf(no) != null;
    final tag = no == 1
        ? l10n.cabinOperation_trayCompartmentFrontTag
        : no == tray.compartmentCount
        ? l10n.cabinOperation_trayCompartmentBackTag
        : null;
    final label = [l10n.cabinOperation_trayCompartmentLabel('$no'), ?tag].join(' · ');

    if (_isAssignMode) {
      return SerumItemRow(
        title: a?.medicine?.name ?? l10n.drawerStatus_empty,
        subtitle: label,
        assignment: a,
        leadingNo: no,
        showCaret: true,
        onTap: registered ? () => _open(no) : null,
      );
    }
    final selectable = a != null && _selectable(a);
    return SerumItemRow(
      title: a?.medicine?.name ?? l10n.drawerStatus_empty,
      subtitle: a != null && !selectable && widget.onToggle != null ? '$label · ${l10n.cabinOperation_notSelectable}' : label,
      assignment: a,
      checked: widget.onToggle != null && a != null ? _picked.contains(a) : null,
      leadingNo: widget.onToggle != null && a != null ? null : no,
      onTap: selectable ? () => _toggle(a) : null,
    );
  }
}
