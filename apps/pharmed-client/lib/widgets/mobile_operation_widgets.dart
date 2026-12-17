// [SWREQ-UI-CAB-007]
// Mobil kabin işlem sağ panelinin ortak parçaları (Claude Design B02):
// reçete filtre çubuğu (tarih segmenti + durum çipleri) ve alt eylem çubuğu
// (ayraç, solda özet, sağda büyük ana buton).
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import 'design_atoms.dart';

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
        const SizedBox(width: 12),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              spacing: 8,
              children: [
                for (final type in statusOptions)
                  DsFilterChip(
                    label: type?.label(context) ?? context.l10n.filter_all,
                    selected: statusFilter == type,
                    onTap: () => onStatusFilterChanged(type),
                  ),
              ],
            ),
          ),
        ),
      ],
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
        MedPageHeader(title: m.name ?? '', subtitle: m.description),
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
