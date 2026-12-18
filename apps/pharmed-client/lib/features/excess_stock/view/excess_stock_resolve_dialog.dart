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

    final running = n.phase != ExcessResolvePhase.selecting && n.jobs.isNotEmpty;
    final dialog = MedDialog(
      title: running && n.phase != ExcessResolvePhase.done
          ? '${l10n.excessStock_runTitle} · ${l10n.excessStock_drawerProgress((n.jobIndex + 1).clamp(1, n.jobs.length), n.jobs.length)}'
          : l10n.excessStock_dialogTitle,
      subtitle: running ? null : l10n.excessStock_dialogSubtitle,
      icon: running ? PhosphorIcons.archive() : PhosphorIcons.warning(),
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
      if (n.phase == ExcessResolvePhase.done) ...[
        OperationStatusBlock(
          kind: OperationStatusKind.success,
          icon: PhosphorIcons.checkCircle(),
          title: l10n.excessStock_doneTitle,
          subtitle: l10n.excessStock_doneSummary(n.resolvedIds.length, n.skippedIds.length),
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            DsStatusPill.tone(label: '${l10n.excessStock_resolvedCount} ${n.resolvedIds.length}', tone: MedTone.success),
            if (n.skippedIds.isNotEmpty)
              DsStatusPill.tone(label: '${l10n.excessStock_status_skipped} ${n.skippedIds.length}', tone: MedTone.warning),
          ],
        ),
        const SizedBox(height: 14),
      ],
      ..._progress(context, n),
      if (n.unlocated.isNotEmpty && n.phase != ExcessResolvePhase.selecting)
        OperationBanner(
          tone: BannerTone.warning,
          icon: PhosphorIcons.warningCircle(),
          message: l10n.excessStock_unlocated(n.unlocated.length),
        ),
    ];
  }

  /// B12: çözüm sürerken adım çubuğu ve durum bloğu.
  List<Widget> _progress(BuildContext context, ExcessStockResolveNotifier n) {
    final l10n = context.l10n;
    final drawerStage = ref.watch(mobileDrawerSessionProvider.select((s) => s.stage));
    final (int step, bool failed) = switch (n.phase) {
      ExcessResolvePhase.scanningBefore => (0, false),
      ExcessResolvePhase.drawerOpen => (1, false),
      ExcessResolvePhase.verifying => (2, false),
      ExcessResolvePhase.stillPresent => (2, true),
      ExcessResolvePhase.saving => (3, false),
      ExcessResolvePhase.error || ExcessResolvePhase.fatal => (n.jobs.isEmpty ? 0 : 2, true),
      _ => (-1, false),
    };
    if (step < 0) return const [];
    final opened = drawerStage is MobileDrawerOpened;
    final (OperationStatusKind kind, IconData icon, String title, String? subtitle)? status = switch (n.phase) {
      ExcessResolvePhase.scanningBefore => (OperationStatusKind.waiting, PhosphorIcons.scan(), l10n.excessStock_hint_scanning, null),
      ExcessResolvePhase.drawerOpen when opened => (
        OperationStatusKind.action,
        PhosphorIcons.arrowLineUp(),
        l10n.excessStock_hint_drawerOpen,
        l10n.excessStock_drawerOpenSubtitle,
      ),
      ExcessResolvePhase.drawerOpen => (OperationStatusKind.waiting, PhosphorIcons.archive(), l10n.common_action_drawerOpening, null),
      ExcessResolvePhase.verifying => (OperationStatusKind.waiting, PhosphorIcons.scan(), l10n.excessStock_hint_verifying, null),
      ExcessResolvePhase.saving => (OperationStatusKind.waiting, PhosphorIcons.floppyDisk(), l10n.common_action_saving, null),
      _ => null,
    };
    return [
      OperationStepBar(current: step, failed: failed),
      const SizedBox(height: 16),
      if (status != null) ...[
        OperationStatusBlock(kind: status.$1, icon: status.$2, title: status.$3, subtitle: status.$4),
        const SizedBox(height: 14),
      ],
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
          Align(
            alignment: Alignment.centerRight,
            child: MedButton(
              label: context.l10n.excessStock_selectAll,
              variant: MedButtonVariant.text,
              size: MedButtonSize.sm,
              onPressed: n.toggleAll,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(12)),
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: MedColors.border),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: n.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1, color: MedColors.border2),
                itemBuilder: (context, i) {
                  final item = n.items[i];
                  final selectable = n.isSelectable(item);
                  return _ExcessStockRow(
                    item: item,
                    flat: true,
                    selected: n.selectedIds.contains(item.inconsistencyId),
                    onToggle: selectable ? () => n.toggle(item.inconsistencyId) : null,
                  );
                },
              ),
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
  const _ExcessStockRow({required this.item, this.selected = false, this.onToggle, this.status, this.flat = false});

  /// true → çerçevesiz satır (seçim listesinde tek çerçeve içinde).
  final bool flat;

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

    final content = Row(
      spacing: 14,
      children: [
        if (status == null)
          MedCheckbox(value: selected, enabled: onToggle != null, onChanged: (_) => onToggle?.call()),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                item.materialName ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              Text(
                details.join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3),
              ),
            ],
          ),
        ),
        if (status case final s?) _StatusChip(status: s),
      ],
    );

    return Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      borderRadius: flat ? null : BorderRadius.circular(10),
      child: InkWell(
        onTap: status == null ? onToggle : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          foregroundDecoration: flat
              ? null
              : BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: MedColors.border)),
          child: content,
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
