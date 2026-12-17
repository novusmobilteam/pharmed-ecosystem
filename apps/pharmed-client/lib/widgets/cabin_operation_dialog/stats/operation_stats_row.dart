import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Sayaç rozetleri (B03: "Yerleştirilen 5/5", "Fazla etiket 0").
class OperationStatsRow extends StatelessWidget {
  const OperationStatsRow({super.key, required this.cells});

  final List<StatCellData> cells;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final c in cells) _StatCell(data: c)],
    );
  }
}

class StatCellData {
  const StatCellData({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.data});

  final StatCellData data;

  @override
  Widget build(BuildContext context) {
    final color = data.valueColor;
    final bg = color == null
        ? MedColors.surface3
        : color == MedColors.green
        ? MedColors.greenLight
        : color == MedColors.red
        ? MedColors.redLight
        : color == MedColors.amber
        ? MedColors.amberLight
        : MedColors.blueLight;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Text(data.label, style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: color ?? MedColors.text2)),
          Text(
            data.value,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color == MedColors.amber ? MedColors.amberText : (color ?? MedColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
