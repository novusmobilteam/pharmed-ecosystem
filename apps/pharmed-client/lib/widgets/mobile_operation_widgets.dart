// [SWREQ-UI-CAB-007]
// Mobil kabin işlem sağ panelinin ortak parçaları (Claude Design B02):
// reçete filtre çubuğu (tarih segmenti + durum çipleri) ve alt eylem çubuğu
// (ayraç, solda özet, sağda büyük ana buton).
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'design_atoms.dart';
import 'screen_title.dart';

/// Solda tarih aralığı segmenti, sağda yatay kaydırılan durum çipleri.
class MobileRxFilterBar extends StatelessWidget {
  const MobileRxFilterBar({
    super.key,
    required this.datePreset,
    required this.onDatePresetChanged,
    required this.statusOptions,
    required this.statusFilter,
    required this.onStatusFilterChanged,
  });

  final DateRangePreset datePreset;
  final ValueChanged<DateRangePreset> onDatePresetChanged;

  /// null → "Tümü".
  final List<PrescriptionMovementType?> statusOptions;
  final PrescriptionMovementType? statusFilter;
  final ValueChanged<PrescriptionMovementType?> onStatusFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DsSegment(
          labels: [for (final p in DateRangePreset.values) p.label(context.l10n)],
          selectedIndex: DateRangePreset.values.indexOf(datePreset),
          onChanged: (i) => onDatePresetChanged(DateRangePreset.values[i]),
        ),
        const Spacer(),
        // Master kabin filtresiyle aynı açılır hap (StationCabinFilterBar).
        _StatusDropdown(options: statusOptions, selected: statusFilter, onChanged: onStatusFilterChanged),
      ],
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  const _StatusDropdown({required this.options, required this.selected, required this.onChanged});

  final List<PrescriptionMovementType?> options;
  final PrescriptionMovementType? selected;
  final ValueChanged<PrescriptionMovementType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String labelOf(PrescriptionMovementType? t) => t?.label(context) ?? l10n.filter_all;
    final active = selected != null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: PopupMenuButton<int>(
        tooltip: '',
        position: PopupMenuPosition.under,
        color: MedColors.surface,
        constraints: const BoxConstraints(minWidth: 240, maxWidth: 320),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: MedColors.border),
        ),
        onSelected: (i) => onChanged(options[i]),
        itemBuilder: (context) => [
          for (final (i, t) in options.indexed)
            PopupMenuItem<int>(
              value: i,
              height: 52,
              child: Text(
                labelOf(t),
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: t == selected ? FontWeight.w600 : FontWeight.w400,
                  color: t == selected ? MedColors.blueText : MedColors.text,
                ),
              ),
            ),
        ],
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: active ? MedColors.blueLight : MedColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: active ? MedColors.blueText : MedColors.border, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Icon(PhosphorIcons.funnel(), size: 18, color: active ? MedColors.blueText : MedColors.text3),
              Flexible(
                child: Text(
                  labelOf(selected),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: active ? MedColors.blueText : MedColors.text,
                  ),
                ),
              ),
              Icon(PhosphorIcons.caretDown(), size: 16, color: MedColors.text3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ayraç + solda özet metni + sağda ana buton.
class MobileOperationFooter extends StatelessWidget {
  const MobileOperationFooter({super.key, required this.button, this.summary});

  final Widget button;
  final String? summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, thickness: 1, color: MedColors.border2),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                summary ?? '',
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
              ),
            ),
            button,
          ],
        ),
      ],
    );
  }
}

/// Mobil kabin işlem sayfası: üstte başlık (B01 — "İlaç Dolum"), altında
/// üç panelli içerik.
class MobileOperationPage extends StatelessWidget {
  const MobileOperationPage({super.key, required this.menu, required this.child});

  final MenuItem? menu;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final m = menu;
    if (m == null) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Master ekranlarla aynı başlık: geri düğmesi ana sayfaya döner.
        ScreenTitle(menu: m),
        const SizedBox(height: 20),
        Expanded(child: child),
      ],
    );
  }
}

/// Seçili çekmecenin sırası (1'den başlar); bulunamazsa null.
int? mobileDrawerNo(List<MobileSlotVisual> slots, int? slotId) {
  final i = slots.indexWhere((s) => s.slotId == slotId);
  return i < 0 ? null : i + 1;
}
