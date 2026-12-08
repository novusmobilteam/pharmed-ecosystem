// [SWREQ-CLI-EXCESS-002] [IEC 62304 §5.5]
// Mobil kabin fazla stok tutarsızlıkları — dashboard app bar'daki uyarıdan
// açılır (#470). Kullanıcı kayıtları seçer; çekmeceler sırayla açılır,
// ilaç çıkarılıp çekmece kapanınca RFID ile doğrulanır ve kayıt kapatılır.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/hardware/hardware.dart';
import '../../../core/hardware/hardware_mode.dart';
import '../../../core/router/navigation_lock_notifier.dart';
import '../../../widgets/widgets.dart';
import '../notifier/excess_stock_resolve_notifier.dart';

/// Dialog'u açar. [cabin]: mobil kabinin görsel verisi (çekmece → port).
/// Kapanınca [onClosed] çağrılır (ör. app bar sayacını yenilemek için).
Future<void> showExcessStockResolveDialog(
  BuildContext context, {
  required CabinVisualizerData? cabin,
  VoidCallback? onClosed,
}) async {
  await showMedDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => ExcessStockResolveDialog(cabin: cabin),
  );
  onClosed?.call();
}

class ExcessStockResolveDialog extends ConsumerStatefulWidget {
  const ExcessStockResolveDialog({super.key, required this.cabin});

  final CabinVisualizerData? cabin;

  @override
  ConsumerState<ExcessStockResolveDialog> createState() => _ExcessStockResolveDialogState();
}

class _ExcessStockResolveDialogState extends ConsumerState<ExcessStockResolveDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(excessStockResolveNotifierProvider).load(widget.cabin);
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = ref.watch(excessStockResolveNotifierProvider);
    final l10n = context.l10n;

    final dialog = MedDialog(
      title: l10n.excessStock_dialogTitle,
      subtitle: l10n.excessStock_dialogSubtitle,
      icon: PhosphorIcons.tag(),
      width: 820,
      // İşlem sürerken X = işlemi sonlandır (açık çekmece kapanınca biter).
      onClose: n.isRunning ? n.requestEnd : () => Navigator.of(context).maybePop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._banners(context, n),
          Flexible(child: _body(context, n)),
          const SizedBox(height: MedSpacing.lg),
          _footer(context, n),
        ],
      ),
    );
    // Dialog açıkken app bar navigasyonu kilitli (SWREQ-UI-NAV-001).
    return NavigationLockScope(child: dialog);
  }

  List<Widget> _banners(BuildContext context, ExcessStockResolveNotifier n) {
    final l10n = context.l10n;
    return [
      if (n.phase == ExcessResolvePhase.fatal && n.drawerFailure != null)
        OperationErrorBanner(message: n.drawerFailure!.message(context)),
      if (n.phase == ExcessResolvePhase.error && n.errorMessage != null) OperationErrorBanner(message: n.errorMessage!),
      if (n.phase == ExcessResolvePhase.stillPresent)
        OperationBanner(
          tone: BannerTone.error,
          icon: PhosphorIcons.warning(),
          message: l10n.excessStock_hint_stillPresent(n.pending.length),
        ),
      if (n.phase == ExcessResolvePhase.done)
        OperationBanner(
          tone: n.skippedIds.isEmpty && n.unlocated.isEmpty ? BannerTone.success : BannerTone.warning,
          icon: PhosphorIcons.checkCircle(),
          title: l10n.excessStock_doneTitle,
          message: l10n.excessStock_doneSummary(n.resolvedIds.length, n.skippedIds.length),
        ),
      if (n.unlocated.isNotEmpty && n.phase != ExcessResolvePhase.selecting)
        OperationBanner(
          tone: BannerTone.warning,
          icon: PhosphorIcons.warningCircle(),
          message: l10n.excessStock_unlocated(n.unlocated.length),
        ),
    ];
  }

  Widget _body(BuildContext context, ExcessStockResolveNotifier n) {
    if (n.phase == ExcessResolvePhase.selecting) {
      if (n.isLoading(n.fetchOp) && n.items.isEmpty) {
        return const Padding(padding: EdgeInsets.all(MedSpacing.xl3), child: Center(child: MedLoadingIndicator()));
      }
      if (n.items.isEmpty) {
        return EmptyStateWidget(icon: PhosphorIcons.checkCircle(), title: context.l10n.excessStock_emptyTitle);
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MedCheckbox(value: n.allSelected, onChanged: (_) => n.toggleAll(), label: context.l10n.excessStock_selectAll),
          const SizedBox(height: MedSpacing.md),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: n.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.md),
              itemBuilder: (context, i) {
                final item = n.items[i];
                final selectable = n.isSelectable(item);
                return _ExcessStockRow(
                  item: item,
                  selected: n.selectedIds.contains(item.inconsistencyId),
                  onToggle: selectable ? () => n.toggle(item.inconsistencyId) : null,
                );
              },
            ),
          ),
        ],
      );
    }

    // Çözüm sürüyor / bitti: tüm çekmecelerin kayıtları durumlarıyla.
    final rows = [for (final job in n.jobs) ...job.items];
    return ListView.separated(
      shrinkWrap: true,
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.md),
      itemBuilder: (context, i) => _ExcessStockRow(item: rows[i], status: _statusOf(n, rows[i])),
    );
  }

  _RowStatus _statusOf(ExcessStockResolveNotifier n, MobileExcessStock item) {
    if (n.resolvedIds.contains(item.inconsistencyId)) return _RowStatus.removed;
    if (n.skippedIds.contains(item.inconsistencyId)) return _RowStatus.skipped;
    final inCurrent = n.currentJob?.items.contains(item) ?? false;
    if (inCurrent && n.phase == ExcessResolvePhase.stillPresent && n.pending.contains(item)) {
      return _RowStatus.stillPresent;
    }
    return _RowStatus.pending;
  }

  Widget _footer(BuildContext context, ExcessStockResolveNotifier n) {
    final l10n = context.l10n;
    final drawerStage = ref.watch(mobileDrawerSessionProvider.select((s) => s.stage));

    final hint = n.endRequested && n.isRunning ? l10n.excessStock_hint_endAfterStep : switch (n.phase) {
      ExcessResolvePhase.scanningBefore => l10n.excessStock_hint_scanning,
      ExcessResolvePhase.drawerOpen =>
        drawerStage is MobileDrawerOpened ? l10n.excessStock_hint_drawerOpen : l10n.common_action_drawerOpening,
      ExcessResolvePhase.verifying => l10n.excessStock_hint_verifying,
      ExcessResolvePhase.saving => l10n.common_action_saving,
      _ => null,
    };

    final progress = n.jobs.isEmpty || n.phase == ExcessResolvePhase.selecting || n.phase == ExcessResolvePhase.done
        ? null
        : l10n.excessStock_drawerProgress((n.jobIndex + 1).clamp(1, n.jobs.length), n.jobs.length);

    final actions = <Widget>[
      // İşlem her an sonlandırılabilir (SWREQ-CLI-EXCESS-003).
      if (n.isRunning) FooterActions.secondary(l10n.excessStock_action_end, n.endRequested ? null : n.requestEnd),
      ...switch (n.phase) {
        ExcessResolvePhase.selecting => [
          FooterActions.secondary(l10n.common_closeButton, () => Navigator.of(context).maybePop()),
          FooterActions.primary(
            l10n.excessStock_resolveButton(n.selectedIds.length),
            n.selectedIds.isEmpty || widget.cabin == null ? null : n.start,
          ),
        ],
        ExcessResolvePhase.drawerOpen when HardwareConfig.isMock && drawerStage is MobileDrawerOpened => [
          FooterActions.secondary(l10n.cabinOperation_action_closeDrawerMock, n.closeMockDrawer),
        ],
        ExcessResolvePhase.saving => [FooterActions.saving()],
        ExcessResolvePhase.stillPresent => [
          FooterActions.secondary(l10n.excessStock_action_skip, n.skipRemaining),
          FooterActions.primary(l10n.excessStock_action_reopen, n.reopenToFix),
        ],
        ExcessResolvePhase.error => [FooterActions.retry(n.retry)],
        ExcessResolvePhase.done || ExcessResolvePhase.fatal => [
          FooterActions.secondary(l10n.excessStock_action_back, n.backToSelection),
          FooterActions.primary(l10n.common_closeButton, () => Navigator.of(context).maybePop()),
        ],
        _ => const <Widget>[],
      },
    ];

    return Row(
      children: [
        if (progress != null) ...[
          MedChip(label: progress, style: MedChipStyle.info, size: MedChipSize.sm, showBorder: false, mono: false),
          const SizedBox(width: MedSpacing.md),
        ],
        Expanded(
          child: hint == null
              ? const SizedBox.shrink()
              : Text(hint, style: MedTextStyles.bodySm(color: MedColors.text3)),
        ),
        for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(width: 10), a],
      ],
    );
  }
}

enum _RowStatus { pending, removed, stillPresent, skipped }

class _ExcessStockRow extends StatelessWidget {
  const _ExcessStockRow({required this.item, this.selected = false, this.onToggle, this.status});

  final MobileExcessStock item;
  final bool selected;

  /// Seçim ekranında satır seçimi; `null` → seçilemez (etiket yok).
  final VoidCallback? onToggle;

  /// Çözüm sırasında satırın durumu; seçim ekranında `null`.
  final _RowStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = item.rfidTag;
    final details = [
      if (item.drawerOrderNo != null) l10n.excessStock_location(item.drawerOrderNo!, item.stepNo ?? 0),
      if (tag != null && tag.isNotEmpty) formatEpc(tag) else l10n.excessStock_noTag,
      if (item.reportedAt != null) item.reportedAt!.formattedDateTime,
    ];

    return InkWell(
      onTap: status == null ? onToggle : null,
      borderRadius: MedRadius.mdAll,
      child: Container(
        padding: MedSpacing.insetLg,
        decoration: BoxDecoration(
          color: MedColors.surface2,
          borderRadius: MedRadius.mdAll,
          border: Border.all(color: selected ? MedColors.blue : MedColors.border2),
        ),
        child: Row(
          spacing: MedSpacing.lg,
          children: [
            if (status == null)
              MedCheckbox(value: selected, enabled: onToggle != null, onChanged: (_) => onToggle?.call()),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MedSpacing.xs,
                children: [
                  Text(
                    item.materialName ?? '—',
                    style: MedTextStyles.titleSm(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    details.join('  ·  '),
                    style: MedTextStyles.bodySm(color: MedColors.text3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (status case final s?) _StatusChip(status: s),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final _RowStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, style) = switch (status) {
      _RowStatus.pending => (l10n.excessStock_status_pending, MedChipStyle.info),
      _RowStatus.removed => (l10n.excessStock_status_removed, MedChipStyle.success),
      _RowStatus.stillPresent => (l10n.excessStock_status_stillPresent, MedChipStyle.danger),
      _RowStatus.skipped => (l10n.excessStock_status_skipped, MedChipStyle.warning),
    };
    return MedChip(
      label: label,
      style: style,
      shape: MedChipShape.pill,
      size: MedChipSize.sm,
      showBorder: false,
      mono: false,
    );
  }
}
