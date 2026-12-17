// [SWREQ-CLI-MINTAKE-013] [IEC 62304 §5.5]
// Alımın giriş görünümü: planın her gözü için bir kart — "bu gözden şu kadar
// al, gözdeki miktarı say". Kübikte tek kart (aktif kapak), birim dozda
// plandaki her göz ayrı kart. Alınacak miktar plandan gelir ve salt
// okunurdur; sayım ilacın sayım tipine göre gösterilir.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../core/mixins/mixins.dart';
import '../cabin_shell_widgets/selection/serum_location_label.dart';
import 'cabin_operation_execution.dart';

class CabinIntakeEntryList extends StatelessWidget {
  const CabinIntakeEntryList({
    super.key,
    required this.target,
    required this.handlers,
    this.drawerGroup,
    this.enabled = true,
  });

  final CabinOperationTarget target;
  final CabinEntryHandlers handlers;
  final DrawerGroup? drawerGroup;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final cells = target.isKubik ? [_kubikCell()] : _unitDoseCells();

    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: ListView.separated(
          itemCount: cells.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _IntakeCellCard(target: target, cell: cells[i]),
        ),
      ),
    );
  }

  _IntakeCell _kubikCell() {
    final units = drawerGroup?.units ?? const <DrawerUnit>[];
    final visualUnits = kubikUnitsInVisualOrder(units);
    final unitIndex = visualUnits.indexWhere((u) => u.id == target.assignment.drawerUnit?.id);

    // [#309] Serum avadanlığında rozet raf/avadanlık/göz başlığıdır.
    final cellId = target.assignment.cabinDrawerDetailId;
    final serum = drawerGroup != null && drawerGroup!.isSerum && cellId != null
        ? drawerGroup!.serumTrayLocation(cellId)
        : null;

    return _IntakeCell(
      label: unitIndex >= 0 ? cubicCellLabel(unitIndex) : '-',
      serumLocation: serum,
      take: target.cubicSecondary,
      count: target.cubicCount,
      recorded: target.currentQuantity,
      onCountChanged: handlers.onCubicCountChanged,
    );
  }

  List<_IntakeCell> _unitDoseCells() => [
    for (var i = 0; i < target.steps.length; i++)
      if (target.isStepActive(i))
        _IntakeCell(
          label: '${i + 1}',
          take: target.steps[i].secondaryQuantity ?? 0,
          count: target.steps[i].countQuantity,
          recorded: target.steps[i].recordedQuantity,
          onCountChanged: (v) => handlers.onStepCountChanged(i, v),
        ),
  ];
}

class _IntakeCell {
  const _IntakeCell({
    required this.label,
    this.serumLocation,
    required this.take,
    required this.count,
    required this.recorded,
    required this.onCountChanged,
  });

  final String label;

  /// Serum hedefinde yeri — verilirse rozet "Raf N · A-n[ · Göz k]" olur.
  final SerumTrayLocation? serumLocation;
  final double take;
  final double? count;
  final double recorded;
  final ValueChanged<double> onCountChanged;
}

class _IntakeCellCard extends StatelessWidget {
  const _IntakeCellCard({required this.target, required this.cell});

  final CabinOperationTarget target;
  final _IntakeCell cell;

  @override
  Widget build(BuildContext context) {
    final isBlind = target.countType == CountType.blindCount;
    final isMissing = isBlind && cell.count == null;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isMissing ? MedColors.amber : MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  switch (cell.serumLocation) {
                    final location? => serumTargetTitle(context, location),
                    null => context.l10n.cabinEntryCard_cellBadge(cell.label),
                  },
                  style: MedTextStyles.monoMd(color: Colors.white).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 20,
            runSpacing: 16,
            children: [
                SizedBox(width: 240, child: _TakeBox(target: target, take: cell.take)),
                if (target.showsCount)
                  SizedBox(
                    width: 260,
                    child: _CountBox(
                      isBlind: isBlind,
                      count: cell.count,
                      recorded: cell.recorded,
                      // Kör sayımda kayıttaki miktar HİÇBİR yerde gösterilmez.
                      revealRecorded: !isBlind,
                      onChanged: cell.onCountChanged,
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bu gözden alınacak miktar — plandan, salt okunur (M06: kilitli gri kutu).
class _TakeBox extends StatelessWidget {
  const _TakeBox({required this.target, required this.take});

  final CabinOperationTarget target;
  final double take;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          context.l10n.cabinEntry_takeLabel,
          style: const TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: MedColors.text2,
          ),
        ),
        Container(
          height: CabinQuantityStepper.largeButtonSize + 10,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  // Ölçü birimli ilaç parça parça alınır: "40 ml" (#301).
                  target.assignment.medicine?.stockTotalText(take) ?? target.assignment.quantityLabel(take),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              ),
              const Icon(Icons.lock_outline_rounded, size: 18, color: MedColors.text3),
            ],
          ),
        ),
      ],
    );
  }
}

/// Gözdeki miktarın sayımı — normal sayımda kayıtla dolu gelir, kör sayımda
/// boş başlar ve girilmesi zorunludur.
class _CountBox extends StatelessWidget {
  const _CountBox({
    required this.isBlind,
    required this.count,
    required this.recorded,
    required this.revealRecorded,
    required this.onChanged,
  });

  final bool isBlind;
  final double? count;
  final double recorded;
  final bool revealRecorded;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final missing = isBlind && count == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          context.l10n.refill_label_countQty,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: missing ? MedColors.amberText : MedColors.text2,
          ),
        ),
        CabinQuantityStepper(value: count, onChanged: onChanged, large: true, allowEmpty: true, emphasized: missing),
      ],
    );
  }
}
