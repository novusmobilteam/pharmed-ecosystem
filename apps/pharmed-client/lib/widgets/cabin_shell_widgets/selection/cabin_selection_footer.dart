// [SWREQ-CLI-CABIN-SEL-002] [IEC 62304 §5.5]
// Kabin seçim ekranlarının alt çubuğu (Claude Design M01): solda
// "n kalem · n çekmece · n kabin" özeti, sağda "Seçimi temizle" + başlat.
// Sınıf: Class A (yalnızca gösterim)

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Seçim özeti — fiziksel çekmece ve kabin sayıları seçili atamalardan.
class CabinSelectionSummary extends StatelessWidget {
  const CabinSelectionSummary({super.key, required this.selected, required this.cabinIdOf});

  final List<MedicineAssignment> selected;
  final int? Function(MedicineAssignment assignment) cabinIdOf;

  @override
  Widget build(BuildContext context) {
    if (selected.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final drawers = selected.map((a) => a.drawerUnit?.drawerSlot?.id ?? a.drawerUnit?.drawerSlotId).toSet().length;
    final cabins = selected.map(cabinIdOf).whereType<int>().toSet().length;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.cabinSelection_summaryItems('${selected.length}'),
            style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
          ),
          TextSpan(
            text: ' · ${l10n.cabinSelection_summaryDrawers('$drawers')} · ${l10n.cabinSelection_summaryCabins('$cabins')}',
          ),
        ],
      ),
      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
    );
  }
}

/// "Seçimi temizle" + birincil başlat düğmesi.
class CabinSelectionActions extends StatelessWidget {
  const CabinSelectionActions({
    super.key,
    required this.startLabel,
    required this.onStart,
    this.onClear,
    this.startIcon,
    this.startVariant = MedButtonVariant.primary,
  });

  final String startLabel;
  final VoidCallback? onStart;
  final VoidCallback? onClear;
  final IconData? startIcon;
  final MedButtonVariant startVariant;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        if (onClear != null)
          MedButton(
            label: context.l10n.cabinSelection_clearSelection,
            variant: MedButtonVariant.secondary,
            size: MedButtonSize.lg,
            onPressed: onClear,
          ),
        MedButton(
          label: startLabel,
          prefixIcon: startIcon == null ? null : Icon(startIcon),
          size: MedButtonSize.lg,
          variant: startVariant,
          onPressed: onStart,
        ),
      ],
    );
  }
}
