import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../widgets/design_atoms.dart';

/// Seçim ekranının sol panelinde tek bir dolum listesi (M03): "Dolum Listesi
/// #12" + durum rozeti, Oluşturan / Tarih / Dolum yapacak bilgileri.
class RefillListCard extends StatelessWidget {
  const RefillListCard({super.key, required this.refillList, required this.onTap, this.isSelected = false});

  final RefillList refillList;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = refillList.status;
    final tone = switch (status) {
      RefillListStatus.completed => MedTone.success,
      RefillListStatus.partiallyCompleted => MedTone.warning,
      RefillListStatus.send => MedTone.info,
      _ => MedTone.neutral,
    };

    Widget field(String label, String value) => Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: value,
            style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
    );

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.refillList_listTitle(refillList.id ?? 0),
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                  ),
                  if (status != null) DsStatusPill.tone(label: status.label, tone: tone),
                ],
              ),
              Row(
                children: [
                  Expanded(child: field(l10n.refillList_assignedToLabel, refillList.user?.fullName ?? '—')),
                  Expanded(child: field(l10n.refillList_dateLabel, refillList.date?.formattedDate ?? '—')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
