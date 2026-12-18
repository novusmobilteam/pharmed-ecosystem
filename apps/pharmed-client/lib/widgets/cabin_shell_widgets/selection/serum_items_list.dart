// [SWREQ-CLI-CABIN-SERUM-OPEN-001] [IEC 62304 §5.5]
// Serum Açık Raf / avadanlık pencerelerinin ortak satır listesi (Claude Design
// M02 · SerumShelfItemsDialog): çerçeveli liste, satırda onay kutusu ya da
// göz numarası, ilaç adı, stok ve stok seviyesi rozeti.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../design_atoms.dart';
import 'cabin_assignment_list_view.dart';

/// Çerçeveli, satırları ince çizgiyle ayrılmış liste.
class SerumItemsFrame extends StatelessWidget {
  const SerumItemsFrame({super.key, required this.children, this.maxHeight = 380});

  final List<Widget> children;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: MedRadius.mdAll),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: MedColors.border2),
        borderRadius: MedRadius.mdAll,
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: children.length,
        separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1, color: MedColors.border2),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

/// Stok seviyesi rozeti: Normal / Düşük / Kritik / Stok yok.
class SerumStockPill extends StatelessWidget {
  const SerumStockPill({super.key, required this.assignment});

  final MedicineAssignment assignment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, tone) = assignment.totalQuantity <= 0
        ? (l10n.cabinOperation_stockEmpty, MedTone.error)
        : switch (assignmentStockLevel(assignment)) {
            MedCellStockLevel.critical => (l10n.cabinOperation_stockCritical, MedTone.error),
            MedCellStockLevel.low => (l10n.cabinOperation_stockLow, MedTone.warning),
            MedCellStockLevel.ok => (l10n.cabinOperation_stockNormal, MedTone.success),
          };
    return DsStatusPill.tone(label: label, tone: tone);
  }
}

/// Pencere satırı.
///
/// [checked] verilirse solda onay kutusu (seçim modu); [leadingNo] verilirse
/// göz numarası; [onTap] yoksa satır pasif ve soluk görünür.
class SerumItemRow extends StatelessWidget {
  const SerumItemRow({
    super.key,
    required this.title,
    this.subtitle,
    this.assignment,
    this.checked,
    this.leadingNo,
    this.showCaret = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final MedicineAssignment? assignment;
  final bool? checked;
  final int? leadingNo;
  final bool showCaret;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final selected = checked ?? false;
    final a = assignment;
    return Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Opacity(
            opacity: enabled ? 1 : 0.55,
            child: Row(
              children: [
                if (checked != null) ...[
                  IgnorePointer(child: MedCheckbox(value: selected, enabled: enabled, onChanged: (_) {})),
                  const SizedBox(width: 18),
                ] else if (leadingNo != null) ...[
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: a == null ? MedColors.surface3 : MedColors.blueLight,
                      borderRadius: MedRadius.smAll,
                    ),
                    child: Text(
                      '$leadingNo',
                      style: MedTextStyles.monoSm(color: a == null ? MedColors.text3 : MedColors.blue),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MedTextStyles.bodyMd(
                          color: a == null ? MedColors.text3 : MedColors.text,
                          weight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: MedTextStyles.bodySm(color: MedColors.text3)),
                      ],
                    ],
                  ),
                ),
                if (a != null) ...[
                  const SizedBox(width: 12),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${context.l10n.cabinOperation_stockCount('').trim()} '),
                        TextSpan(
                          text: a.totalQuantity.toStringAsFixed(0),
                          style: const TextStyle(fontWeight: FontWeight.w700, color: MedColors.text),
                        ),
                      ],
                    ),
                    style: MedTextStyles.bodySm(color: MedColors.text2),
                  ),
                  const SizedBox(width: 12),
                  SerumStockPill(assignment: a),
                ],
                if (showCaret) ...[
                  const SizedBox(width: 8),
                  Icon(a == null ? PhosphorIcons.plus() : PhosphorIcons.caretRight(), size: 16, color: MedColors.text3),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
