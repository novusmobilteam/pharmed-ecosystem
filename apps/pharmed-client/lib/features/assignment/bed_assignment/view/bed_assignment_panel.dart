// [SWREQ-UI-CAB-006]
// Hasta bazlı atama sağ panel içeriği.
//
// Göz seçilmeden → placeholder
// Göz seçildi, atanmamış → yatış seçici butonu + Kaydet
// Göz seçildi, atanmış → hasta kimlik kartı + Değiştir / Atamayı Kaldır
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../widgets/widgets.dart';

import '../notifier/bed_assignment_state.dart';


class BedAssignmentPanel extends StatelessWidget {
  const BedAssignmentPanel({
    super.key,
    required this.state,
    required this.onServiceSelected,
    required this.onRoomSelected,
    required this.onBedSelected,
    required this.onSave,
    required this.onDelete,
    required this.onReset,
  });

  final BedAssignmentState state;
  final ValueChanged<HospitalService?> onServiceSelected;
  final ValueChanged<Room?> onRoomSelected;
  final ValueChanged<Bed?> onBedSelected;
  final VoidCallback onSave;
  final VoidCallback onDelete;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      BedAssignmentCellSelected s => _CellSelectedContent(
        state: s,
        onServiceSelected: onServiceSelected,
        onRoomSelected: onRoomSelected,
        onBedSelected: onBedSelected,
        onSave: onSave,
        onDelete: onDelete,
        onReset: onReset,
      ),
      BedAssignmentSaving _ => const _SavingContent(),
      _ => const _PlaceholderContent(),
    };
  }
}

class _PlaceholderContent extends StatelessWidget {
  const _PlaceholderContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: MedColors.surface3,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MedColors.border, width: 1.5),
          ),
          child: Icon(Icons.person_outline_rounded, size: 22, color: MedColors.text4),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.common_selectCellTitle,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: MedColors.text3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.assignment_assignBedPlaceholder,
          style: MedTextStyles.bodySm(color: MedColors.text4),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SavingContent extends StatelessWidget {
  const _SavingContent();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

class _CellSelectedContent extends StatelessWidget {
  const _CellSelectedContent({
    required this.state,
    required this.onServiceSelected,
    required this.onRoomSelected,
    required this.onBedSelected,
    required this.onSave,
    required this.onDelete,
    required this.onReset,
  });

  final BedAssignmentCellSelected state;
  final ValueChanged<HospitalService?> onServiceSelected;
  final ValueChanged<Room?> onRoomSelected;
  final ValueChanged<Bed?> onBedSelected;
  final VoidCallback onSave;
  final VoidCallback onDelete;
  final VoidCallback onReset;

  // Claude Design B09: göz kodu + başlık + durum; Servis → Oda → Yatak
  // sütunları; seçim özeti; bilgi bandı; altta "Atamayı kaldır" / "Vazgeç" /
  // "Kaydet". Atanmış gözde seçim kayıtlı yatakla gelir; başka yatak seçilince
  // "Atamayı Değiştir" ile taşınır.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    final coord = s.selectedCell;
    final drawerNo = mobileDrawerNo(s.slots, s.selectedSlot.slotId);
    final cellNo = s.selectedSlot.rowColumns.take(coord.$2).fold<int>(0, (a, b) => a + b) + coord.$3 + 1;
    final code = [
      if (drawerNo != null) l10n.mobileCabin_drawerCode('$drawerNo'),
      l10n.mobileCabin_cellCode('$cellNo'),
    ].join(' · ');
    final existing = s.existingAssignment;
    final isAssigned = existing != null;
    final summaryBed = s.selectedBed ?? existing?.bed;
    // Atanmış göz başka yatağa taşınıyor mu?
    final isMoving = isAssigned && s.selectedBed != null && s.selectedBed!.id != existing?.bedId;
    final initialBedId = existing?.bedId;
    final isDirty = s.selectedBed?.id != initialBedId || (!isAssigned && s.selectedService != null);
    final canSave = s.selectedBed != null && (!isAssigned || isMoving);
    final patientName = isMoving ? null : existing?.hospitalization?.patient?.fullName;
    final summary = [
      s.selectedService?.name ?? existing?.hospitalization?.physicalService?.name,
      summaryBed?.room?.name ?? s.selectedRoom?.name,
      summaryBed?.name,
    ].whereType<String>().join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
              child: Text(code, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 15, color: Colors.white)),
            ),
            Text(
              l10n.bedAssign_title,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            DsStatusPill.tone(
              label: isAssigned ? l10n.bedAssign_assigned : l10n.bedAssign_unassigned,
              tone: isAssigned ? MedTone.success : MedTone.neutral,
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
              height: 260,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: _PickColumn<HospitalService>(
                      header: l10n.bedAssign_stepService,
                      items: s.services,
                      selected: s.selectedService,
                      labelOf: (e) => e.name ?? '—',
                      onTap: onServiceSelected,
                    ),
                  ),
                  Expanded(
                    child: _PickColumn<Room>(
                      header: l10n.bedAssign_stepRoom,
                      items: s.selectedService == null ? const [] : s.rooms,
                      selected: s.selectedRoom,
                      labelOf: (e) => e.name ?? '—',
                      onTap: onRoomSelected,
                    ),
                  ),
                  Expanded(
                    child: _PickColumn<Bed>(
                      header: l10n.bedAssign_stepBed,
                      items: s.selectedRoom == null ? const [] : s.beds,
                      selected: s.selectedBed,
                      labelOf: (e) => e.name ?? '—',
                      onTap: onBedSelected,
                    ),
                  ),
                ],
              ),
            ),
        if (summary.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Icon(PhosphorIcons.bed(), size: 20, color: MedColors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: code, style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: '  →  $summary'),
                        if (patientName != null) TextSpan(text: ' ($patientName)'),
                      ],
                    ),
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Icon(PhosphorIcons.info(), size: 22, color: MedColors.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.bedAssign_infoTitle,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    Text(
                      l10n.bedAssign_infoMessage,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        const Divider(height: 1, thickness: 1, color: MedColors.border2),
        const SizedBox(height: 14),
        Row(
          children: [
            MedButton(
              label: l10n.assignment_removeAssignmentButton,
              variant: MedButtonVariant.secondary,
              size: MedButtonSize.lg,
              prefixIcon: Icon(PhosphorIcons.linkBreak()),
              onPressed: isAssigned ? onDelete : null,
            ),
            const Spacer(),
            MedButton(
              label: l10n.common_dismissButton,
              variant: MedButtonVariant.secondary,
              size: MedButtonSize.lg,
              onPressed: isDirty ? onReset : null,
            ),
            const SizedBox(width: 12),
            MedButton(
              label: isMoving ? l10n.assignment_changeAssignmentButton : l10n.common_saveButton,
              size: MedButtonSize.lg,
              prefixIcon: Icon(isMoving ? PhosphorIcons.arrowsLeftRight() : PhosphorIcons.check()),
              onPressed: canSave ? onSave : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _PickColumn<T> extends StatelessWidget {
  const _PickColumn({
    required this.header,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onTap,
  });

  final String header;
  final List<T> items;
  final T? selected;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          header,
          style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, letterSpacing: 1.2, color: MedColors.text2),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: MedColors.surface2, borderRadius: BorderRadius.circular(10)),
                  child: EmptyStateWidget(
                    size: EmptyStateSize.compact,
                    icon: PhosphorIcons.bed(),
                    title: context.l10n.bedAssign_empty,
                  ),
                )
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final isSelected = item == selected;
                    return Material(
                      color: isSelected ? MedColors.blueLight : MedColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onTap(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(
                              color: isSelected ? MedColors.blue : MedColors.border,
                              width: isSelected ? 1.5 : 1,
                            )),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  labelOf(item),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: MedFonts.sans,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: MedColors.text,
                                  ),
                                ),
                              ),
                              if (isSelected) Icon(PhosphorIcons.caretRight(), size: 16, color: MedColors.blue),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
