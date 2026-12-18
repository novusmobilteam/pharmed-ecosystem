// [SWREQ-CLI-CABIN-SERUM-OPEN-001] [IEC 62304 §5.5]
// Serumda çoklu ilaçlı yer: Açık Raf (avadanlıksız raf, tek blok) — bkz.
// SerumShelfLayout.allowsMultipleMedicines. Gözlere bölünmüş avadanlıklar
// (#309) tray_compartments_dialog.dart ile seçilir.
// Kabin görselinde dokununca bu pencere oradaki ilaçları listeler.
//   - İşlem seçim ekranları (dolum/sayım/boşaltma/imha): ilaç bazında seçim
//     ([onToggle]) — bkz. [onSerumTrayTapForSelection].
//   - İlaç atama: mevcut atamayı düzenleme ([onOpen]) ve ilaç ekleme ([onAdd]).
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'serum_items_list.dart';
import 'tray_compartments_dialog.dart';

/// İşlem seçim ekranlarında (dolum/sayım/boşaltma/imha) serum avadanlığına
/// dokunma.
///   - Açık Raf: ilaç listesi penceresi, ilaçlar ayrı seçilir.
///   - Gözlere bölünmüş avadanlık (#309): göz penceresi, ilaçlı gözler ayrı
///     seçilir.
///   - Tek gözlü avadanlık: doğrudan [onToggleTray] ile, atamanın bağlı
///     olduğu hücre (göz) id'siyle seçilir.
void onSerumTrayTapForSelection({
  required BuildContext context,
  required Iterable<DrawerGroup> groups,
  required DrawerUnit shelf,
  required SerumTray tray,
  required List<MedicineAssignment> assignments,
  required ValueChanged<int> onToggleTray,
  required ValueChanged<MedicineAssignment> onToggle,
  bool Function(MedicineAssignment assignment)? isSelected,
  bool Function(MedicineAssignment assignment)? canSelect,
}) {
  final cellId = tray.id;
  if (cellId == null) return;
  final inTray = AssignmentSelection.trayAssignments(tray, assignments);
  final trayStepNo = groups.serumTrayLocation(cellId)?.stepNo;
  if (!tray.size.isOpenShelf && tray.hasCompartments && trayStepNo != null) {
    showTrayCompartmentsDialog(
      context: context,
      shelfNo: shelf.orderNo ?? 0,
      trayStepNo: trayStepNo,
      tray: tray,
      assignments: inTray,
      isSelected: isSelected,
      canSelect: canSelect,
      onToggle: onToggle,
    );
    return;
  }
  if (!tray.size.isOpenShelf && inTray.length <= 1) {
    onToggleTray(inTray.firstOrNull?.cabinDrawerDetailId ?? cellId);
    return;
  }
  showOpenShelfDialog(
    context: context,
    shelfNo: shelf.orderNo ?? 0,
    trayStepNo: tray.size.isOpenShelf ? null : trayStepNo,
    assignments: inTray,
    isSelected: isSelected,
    canSelect: canSelect,
    onToggle: onToggle,
  );
}

/// [trayStepNo] verilirse pencere avadanlık içindir (başlık "Raf N · A-n");
/// verilmezse Açık Raf içindir.
Future<void> showOpenShelfDialog({
  required BuildContext context,
  required int shelfNo,
  int? trayStepNo,
  required List<MedicineAssignment> assignments,
  bool Function(MedicineAssignment assignment)? isSelected,
  bool Function(MedicineAssignment assignment)? canSelect,
  ValueChanged<MedicineAssignment>? onToggle,
  ValueChanged<MedicineAssignment>? onOpen,
  VoidCallback? onAdd,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _OpenShelfDialog(
      shelfNo: shelfNo,
      trayStepNo: trayStepNo,
      assignments: assignments,
      isSelected: isSelected,
      canSelect: canSelect,
      onToggle: onToggle,
      onOpen: onOpen,
      onAdd: onAdd,
    ),
  );
}

class _OpenShelfDialog extends StatefulWidget {
  const _OpenShelfDialog({
    required this.shelfNo,
    this.trayStepNo,
    required this.assignments,
    this.isSelected,
    this.canSelect,
    this.onToggle,
    this.onOpen,
    this.onAdd,
  });

  final int shelfNo;
  final int? trayStepNo;
  final List<MedicineAssignment> assignments;
  final bool Function(MedicineAssignment)? isSelected;
  final bool Function(MedicineAssignment)? canSelect;
  final ValueChanged<MedicineAssignment>? onToggle;
  final ValueChanged<MedicineAssignment>? onOpen;
  final VoidCallback? onAdd;

  @override
  State<_OpenShelfDialog> createState() => _OpenShelfDialogState();
}

class _OpenShelfDialogState extends State<_OpenShelfDialog> {
  /// Seçim modunda pencere içi seçim; "Seçimi uygula" ile notifier'a aktarılır.
  late final Set<MedicineAssignment> _picked = {
    for (final a in widget.assignments)
      if (widget.isSelected?.call(a) ?? false) a,
  };

  bool get _isSelectMode => widget.onToggle != null && widget.onOpen == null;

  bool _selectable(MedicineAssignment a) => widget.onToggle != null && (widget.canSelect?.call(a) ?? true);

  void _toggle(MedicineAssignment a) => setState(() => _picked.contains(a) ? _picked.remove(a) : _picked.add(a));

  void _apply() {
    Navigator.of(context).pop();
    for (final a in widget.assignments) {
      final was = widget.isSelected?.call(a) ?? false;
      if (was != _picked.contains(a) && _selectable(a)) widget.onToggle?.call(a);
    }
  }

  void _open(MedicineAssignment a) {
    Navigator.of(context).pop();
    widget.onOpen?.call(a);
  }

  void _add() {
    Navigator.of(context).pop();
    widget.onAdd?.call();
  }

  // Claude Design M02 · SerumShelfItemsDialog: ikon, başlık, açıklama,
  // çerçeveli liste; altta "Vazgeç" + "Seçimi uygula (n)".
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stepNo = widget.trayStepNo;
    final items = [...widget.assignments]
      ..sort((a, b) => (a.medicine?.name ?? '').toLowerCase().compareTo((b.medicine?.name ?? '').toLowerCase()));
    final title = stepNo == null
        ? l10n.cabinOperation_openShelfTitle(widget.shelfNo)
        : l10n.cabinOperation_serumTrayTitle(widget.shelfNo, stepNo);

    final content = items.isEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: MedSpacing.lg),
            child: Text(
              stepNo == null ? l10n.cabinOperation_openShelfEmpty : l10n.cabinOperation_serumTrayEmpty,
              style: MedTextStyles.bodyMd(color: MedColors.text3),
            ),
          )
        : SerumItemsFrame(
            children: [
              for (final a in items)
                _isSelectMode
                    ? SerumItemRow(
                        title: a.medicine?.name ?? '-',
                        subtitle: _selectable(a) ? null : l10n.cabinOperation_notSelectable,
                        assignment: a,
                        checked: _picked.contains(a),
                        onTap: _selectable(a) ? () => _toggle(a) : null,
                      )
                    : SerumItemRow(
                        title: a.medicine?.name ?? '-',
                        assignment: a,
                        showCaret: widget.onOpen != null,
                        onTap: widget.onOpen != null ? () => _open(a) : null,
                      ),
            ],
          );

    if (_isSelectMode) {
      return MedAlertDialog(
        icon: PhosphorIcons.tray(),
        title: title,
        message: items.isEmpty ? null : l10n.cabinOperation_shelfSelectMessage('${items.length}'),
        content: content,
        cancelLabel: l10n.common_dismissButton,
        confirmLabel: l10n.cabinOperation_applySelection('${_picked.length}'),
        confirmIcon: Icon(PhosphorIcons.check()),
        onConfirm: items.isEmpty ? null : _apply,
      );
    }
    return MedAlertDialog(
      icon: PhosphorIcons.tray(),
      title: title,
      message: widget.onAdd != null ? l10n.cabinOperation_shelfAssignMessage : l10n.cabinOperation_openShelfMedicineCount(items.length),
      content: content,
      cancelLabel: widget.onAdd != null ? l10n.common_closeButton : null,
      confirmLabel: widget.onAdd != null ? l10n.cabinOperation_openShelfAddMedicine : l10n.common_closeButton,
      confirmVariant: widget.onAdd != null ? MedButtonVariant.primary : MedButtonVariant.secondary,
      confirmIcon: widget.onAdd != null ? Icon(PhosphorIcons.plus()) : null,
      onConfirm: widget.onAdd != null ? _add : () => Navigator.of(context).pop(),
    );
  }
}
