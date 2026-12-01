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

  void _open(int compartmentNo) {
    Navigator.of(context).pop();
    widget.onOpenCompartment?.call(compartmentNo);
  }

  void _toggle(MedicineAssignment a) {
    widget.onToggle?.call(a);
    // Seçim notifier'da; pencere onu dinlemediği için yeniden çizilir.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tray = widget.tray;
    final byNo = trayCompartmentAssignments(tray, widget.assignments);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: MedRadius.lgAll),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Padding(
          padding: MedSpacing.insetXl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(PhosphorIcons.rows(), size: 18, color: MedColors.blue),
                  const SizedBox(width: MedSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.cabinOperation_serumTrayTitle(widget.shelfNo, widget.trayStepNo),
                      style: MedTextStyles.titleMd(),
                    ),
                  ),
                  Text(
                    l10n.cabinOperation_trayCompartmentFill('${byNo.length}', '${tray.compartmentCount}'),
                    style: MedTextStyles.bodySm(color: MedColors.text3),
                  ),
                ],
              ),
              const SizedBox(height: MedSpacing.sm),
              Text(
                _isAssignMode ? l10n.cabinOperation_trayCompartmentsAssignHint : l10n.cabinOperation_trayCompartmentsSelectHint,
                style: MedTextStyles.bodySm(color: MedColors.text3),
              ),
              const SizedBox(height: MedSpacing.lg),
              // Arka üstte, ön altta — avadanlığa önden bakan kullanıcının
              // gördüğü sıra; 1. göz en altta.
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: tray.compartmentCount,
                  separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.xs),
                  itemBuilder: (_, i) {
                    final no = tray.compartmentCount - i;
                    return _row(context, no, byNo[no]);
                  },
                ),
              ),
              const SizedBox(height: MedSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.common_closeButton)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int no, MedicineAssignment? a) {
    final l10n = context.l10n;
    final tray = widget.tray;
    final registered = tray.cellIdOf(no) != null;
    final selectable = a != null && widget.onToggle != null && (widget.canSelect?.call(a) ?? true);
    final selected = a != null && (widget.isSelected?.call(a) ?? false);
    final VoidCallback? onTap = _isAssignMode
        ? (registered ? () => _open(no) : null)
        : (selectable ? () => _toggle(a) : null);

    final tag = no == 1
        ? l10n.cabinOperation_trayCompartmentFrontTag
        : no == tray.compartmentCount
        ? l10n.cabinOperation_trayCompartmentBackTag
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: MedRadius.mdAll,
      child: Container(
        padding: MedSpacing.insetMd,
        decoration: BoxDecoration(
          color: selected ? MedColors.blueLight : (a == null ? MedColors.surface2 : MedColors.surface),
          border: Border.all(color: selected ? MedColors.blue : MedColors.border2),
          borderRadius: MedRadius.mdAll,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: a == null ? MedColors.surface3 : MedColors.blueLight,
                borderRadius: MedRadius.smAll,
              ),
              child: Text('$no', style: MedTextStyles.monoSm(color: a == null ? MedColors.text3 : MedColors.blue)),
            ),
            const SizedBox(width: MedSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(l10n.cabinOperation_trayCompartmentLabel('$no'), style: MedTextStyles.bodySm(color: MedColors.text3)),
                      if (tag != null) ...[
                        const SizedBox(width: MedSpacing.xs),
                        Text('· $tag', style: MedTextStyles.bodySm(color: MedColors.text4)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a?.medicine?.name ?? l10n.drawerStatus_empty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: a == null
                        ? MedTextStyles.bodyMd(color: MedColors.text4)
                        : MedTextStyles.bodyMd(color: MedColors.text, weight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            if (a != null)
              Padding(
                padding: const EdgeInsets.only(right: MedSpacing.sm),
                child: Text(
                  '${a.totalQuantity.toStringAsFixed(0)} / ${a.maxQuantity.toInt()}',
                  style: MedTextStyles.monoSm(color: MedColors.text3),
                ),
              ),
            if (_isAssignMode)
              Icon(a == null ? PhosphorIcons.plus() : PhosphorIcons.caretRight(), size: 16, color: MedColors.text3)
            else if (widget.onToggle != null)
              Checkbox(value: selected, onChanged: selectable ? (_) => _toggle(a) : null),
          ],
        ),
      ),
    );
  }
}
