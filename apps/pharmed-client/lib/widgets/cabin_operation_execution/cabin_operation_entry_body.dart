import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/mixins/mixins.dart';
import '../cabin_shell_widgets/selection/serum_location_label.dart';
import '../cabin_shell_widgets/selection/cabin_assignment_list_view.dart';
import 'cabin_operation_execution.dart';

/// Kübik / birim doz ayrımını, göz etiketini ve SKT kurallarını tek yerde
/// toplar. Ekranlar yalnızca işleme özgü olanı (etiketler, SKT modu) verir.
///
/// SKT alanı hem kübikte hem birim dozda [CabinOperationMode.requiresMiad]'e
/// bağlıdır — SKT istemeyen işlemlerde (alım, boşaltma, imha, iade) çizilmez.
///
/// Kübik / birim doz ayrımı job'dan değil TARGET'tan yapılır: iade
/// çekmecesi job'ı kübik tipte tanımlı olsa bile kapak bazında açılmadığı
/// için job.isKubik false döner, ama target'ın girdisi kübik alanlarında
/// (cubicSecondary) durur. Diğer işlemlerde ikisi her zaman aynıdır.
class CabinOperationEntryBody extends StatelessWidget {
  const CabinOperationEntryBody({
    super.key,
    required this.job,
    required this.target,
    required this.handlers,
    required this.isPerCellMiadEnabled,
    this.drawerGroup,
    this.enabled = true,
  });

  final CabinOperationDrawerJob job;
  final CabinOperationTarget target;
  final CabinEntryHandlers handlers;
  final DrawerGroup? drawerGroup;
  final bool isPerCellMiadEnabled;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final mode = target.mode;
    final countLabel = mode.countLabel(context);
    final secondaryLabel = mode.secondaryLabel(context);

    if (target.mode == CabinOperationMode.intake) {
      return CabinIntakeEntryList(target: target, handlers: handlers, drawerGroup: drawerGroup, enabled: enabled);
    }

    if (!target.hasEditableEntry) return const _NoEntryHint();

    if (target.isKubik) {
      // [#309] Serum avadanlığı: konum raf/avadanlık/göz olarak gösterilir.
      final serum = _serumBadge(context);
      final units = drawerGroup?.units ?? const [];
      final visualUnits = kubikUnitsInVisualOrder(units);
      final unitIndex = visualUnits.indexWhere((u) => u.id == target.assignment.drawerUnit?.id);
      // Göz etiketi Konum / Çekmece detayı ve başlıktaki kodla aynı
      // kaynaktan: satır harfi (orderNo) + sütun (compartmentNo).
      String labelOf(CabinOperationTarget t) => compactUnitLabel(t.assignment.drawerUnit, kubik: true);

      final current = job.targets.indexWhere((t) => t.assignment.id == target.assignment.id);
      final upcoming = serum != null || current < 0
          ? const <(String, String)>[]
          : [for (final t in job.targets.skip(current + 1)) (labelOf(t), t.assignment.medicine?.name ?? '')];
      return CabinCubicEntryCard(
        target: target,
        cellLabel: labelOf(target),
        cellNumber: unitIndex >= 0 ? unitIndex + 1 : job.targets.indexOf(target) + 1,
        cellCount: units.isNotEmpty ? units.length : job.targets.length,
        enabled: enabled,
        countLabel: countLabel,
        onCountChanged: countLabel != null ? handlers.onCubicCountChanged : null,
        secondaryLabel: secondaryLabel,
        onSecondaryChanged: secondaryLabel != null ? handlers.onCubicSecondaryChanged : null,
        showMiad: mode.requiresMiad,
        onMiadChanged: handlers.onCubicMiadChanged,
        miadRequired: target.miadRequired,
        badgeText: serum?.badge,
        positionText: serum?.position,
        upcoming: upcoming,
      );
    }

    return CabinUnitDoseEntryTable(
      target: target,
      enabled: enabled,
      miadMode: !mode.requiresMiad
          ? CabinEntryMiadMode.hidden
          : (isPerCellMiadEnabled ? CabinEntryMiadMode.perCell : CabinEntryMiadMode.shared),
      countLabel: countLabel,
      onCountChanged: countLabel != null ? handlers.onStepCountChanged : null,
      secondaryLabel: secondaryLabel,
      onSecondaryChanged: secondaryLabel != null ? handlers.onStepSecondaryChanged : null,
      onCellMiadChanged: handlers.onStepMiadChanged,
      onSharedMiadChanged: handlers.onSingleMiadChanged,
    );
  }
}

extension on CabinOperationEntryBody {
  /// Serum hedefinde rozet ("Raf N · A-n") ve gözlere bölünmüş avadanlıkta
  /// konum ("Göz k/m"). Serum değilse ya da yerleşimde bulunamazsa null.
  ({String badge, String? position})? _serumBadge(BuildContext context) {
    final group = drawerGroup;
    final cellId = target.assignment.cabinDrawerDetailId;
    if (group == null || !group.isSerum || cellId == null) return null;
    final location = group.serumTrayLocation(cellId);
    if (location == null) return null;
    final no = location.compartmentNo;
    final position = location.tray.hasCompartments && no != null
        ? context.l10n.cabinEntryCard_cellPosition(no, location.tray.compartmentCount)
        : null;
    return (badge: serumTargetTitle(context, location), position: position);
  }
}

class _NoEntryHint extends StatelessWidget {
  const _NoEntryHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: MedSpacing.lg,
        children: [
          Icon(PhosphorIcons.handGrabbing(), size: 40, color: MedColors.text3),
          Text(
            context.l10n.cabinOperation_noEntryInstruction,
            textAlign: TextAlign.center,
            style: MedTextStyles.bodyMd(color: MedColors.text2),
          ),
        ],
      ),
    );
  }
}
