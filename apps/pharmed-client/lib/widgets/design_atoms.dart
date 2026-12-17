// [SWREQ-CLI-UI-ATOM-001] [IEC 62304 §5.5]
// Claude Design client ekranlarında tekrar eden küçük öğeler:
//  - DsSegment: gri zemin üzerinde beyaz seçili segment (içeriği kadar geniş)
//  - DsFilterChip: 44 px hap filtre, seçiliyken mavi kenar + açık mavi zemin
//  - DsStatusPill: noktalı durum etiketi (Uygulandı / Gecikmiş / Kayıt Açık …)
// Sınıf: Class A (yalnızca gösterim)

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class DsSegment extends StatelessWidget {
  const DsSegment({super.key, required this.labels, required this.selectedIndex, required this.onChanged, this.counts});

  final List<String> labels;

  /// -1 → hiçbiri seçili değil (ör. özel tarih aralığı seçildiğinde).
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<int?>? counts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          for (var i = 0; i < labels.length; i++)
            _SegmentButton(
              label: labels[i],
              count: counts == null || i >= counts!.length ? null : counts![i],
              selected: i == selectedIndex,
              onTap: () => onChanged(i),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({required this.label, required this.selected, required this.onTap, this.count});

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MedColors.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: selected
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [BoxShadow(color: Color(0x1F1E325A), blurRadius: 3, offset: Offset(0, 1))],
                  color: MedColors.surface,
                )
              : null,
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? MedColors.text : MedColors.text2,
                ),
              ),
              if (count != null)
                Text(
                  '$count',
                  style: TextStyle(
                    fontFamily: MedFonts.mono,
                    fontSize: 13,
                    color: selected ? MedColors.blueText : MedColors.text3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DsFilterChip extends StatelessWidget {
  const DsFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? MedColors.blueText : MedColors.text2;
    return Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? MedColors.blueText : MedColors.border, width: 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        // alignment verilmez: Container genişliği doldurmasın, çip içeriği kadar olsun.
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (icon != null) Icon(icon, size: 16, color: fg),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 14, fontWeight: FontWeight.w600, color: fg),
              ),
              if (count != null)
                Text(
                  '$count',
                  style: TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: fg),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class DsStatusPill extends StatelessWidget {
  const DsStatusPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.dot,
    this.expand = false,
  });

  DsStatusPill.tone({super.key, required this.label, required MedTone tone, this.expand = false})
    : background = MedSemanticColors.of(tone).background,
      foreground = MedSemanticColors.of(tone).foreground,
      dot = switch (tone) {
        MedTone.error => MedColors.red,
        MedTone.warning => MedColors.amber,
        MedTone.info => MedColors.blue,
        MedTone.success => MedColors.green,
        MedTone.neutral => MedColors.text4,
      };

  final String label;
  final Color background;
  final Color foreground;
  final Color? dot;

  /// true → bulunduğu sütunu doldurur (tablo durum sütunu).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: expand ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot ?? foreground, shape: BoxShape.circle),
          ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
