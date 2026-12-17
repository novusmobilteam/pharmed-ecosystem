// [SWREQ-CLI-CABINEXEC-001] [SWREQ-UI-NAV-001]
// Dolum, dolum listesi, sayım, boşaltma ve imhanın ortak yürütme ekranı. Sol:
// kabin şeridi + kabin yerleşimi. Sağ: (kübikte) çekmece yerleşimi + başlık/
// gövde/footer. Kuyruk hatası dialog'unu da kendisi yönetir. Ekrana özgü
// tek şey başlıktaki bilgilerdir (headerValues / headerTrailing).
//
// Kuyruk yürütülürken (controller.isExecuting) ana navigasyonu kilitler.
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/hardware/hardware.dart';
import '../../core/router/navigation_lock_notifier.dart';
import '../../features/dashboard/dashboard.dart';
import '../cabin_shell_widgets/selection/cabin_assignment_list_view.dart';
import '../cabin_shell_widgets/selection/station_cabin_selection_panel.dart';
import '../design_atoms.dart';
import 'cabin_operation_execution.dart';

class CabinOperationExecutionView extends ConsumerStatefulWidget {
  const CabinOperationExecutionView({
    super.key,
    required this.controller,
    required this.stationContext,
    this.headerValues,
    this.headerTrailing,
  });

  final CabinOperationExecutionController controller;
  final StationCabinsContext stationContext;

  final List<CabinExecutionInfoValue> Function(BuildContext context, CabinOperationTarget target)? headerValues;
  final Widget? Function(BuildContext context, CabinOperationTarget target)? headerTrailing;

  @override
  ConsumerState<CabinOperationExecutionView> createState() => _CabinOperationExecutionViewState();
}

class _CabinOperationExecutionViewState extends ConsumerState<CabinOperationExecutionView> {
  CabinOperationFailure? _lastFailure;

  // dispose'da ref kullanılamadığı için referans saklanır.
  late final NavigationLockNotifier _navigationLock;

  @override
  void initState() {
    super.initState();
    _navigationLock = ref.read(navigationLockProvider);
    _lastFailure = widget.controller.failure;
    widget.controller.addListener(_onControllerChanged);
    _syncNavigationLock();
  }

  @override
  void didUpdateWidget(covariant CabinOperationExecutionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _syncNavigationLock();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _navigationLock.release(this);
    super.dispose();
  }

  /// [SWREQ-UI-NAV-001] Kilit, widget'ın ağaçta olmasına değil kuyruğun
  /// yürütülüyor olmasına bağlı — view Offstage ile seçim fazında da ağaçta
  /// durabildiği için. acquire/release idempotent, her notify'da güvenle
  /// çağrılabilir.
  void _syncNavigationLock() {
    if (widget.controller.isExecuting) {
      _navigationLock.acquire(this);
    } else {
      _navigationLock.release(this);
    }
  }

  void _onControllerChanged() {
    _syncNavigationLock();
    _handleFailure();
  }

  /// Yalnızca YENİ hata anında dialog/snackbar — her notify'da değil.
  void _handleFailure() {
    final failure = widget.controller.failure;
    final isNew = failure != null && _lastFailure == null;
    _lastFailure = failure;
    if (!isNew || !mounted) return;

    final controller = widget.controller;
    final message = failure.message(context);

    if (controller.isQueueError) {
      MessageUtils.showConfirmDialog(
        context: context,
        action: ConfirmAction.custom,
        customTitle: context.l10n.cabinExecution_errorTitle,
        customMessage: message.isNotEmpty ? message : context.l10n.cabinExecution_errorTitle,
        iconData: PhosphorIcons.warning(),
        tone: MedTone.error,
        confirmIcon: PhosphorIcons.caretRight(),
        confirmButtonText: context.l10n.cabinExecution_errorSkipButton,
        cancelButtonText: context.l10n.cabinExecution_errorAbortButton,
        onConfirm: controller.continueAfterError,
        onCancel: controller.abortAfterError,
      );
    } else {
      MessageUtils.showErrorSnackbar(context, message);
      controller.dismissQueueError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: widget.controller, builder: (context, _) => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    final controller = widget.controller;
    final job = controller.currentJob;
    final target = controller.currentTarget;
    if (!controller.isExecuting || job == null || target == null) return const SizedBox.shrink();

    final stationContext = widget.stationContext;
    final activeCabin = stationContext.cabinFor(job.cabinId);
    if (activeCabin == null) return const SizedBox.shrink();

    final allGroups = stationContext.dataFor(job.cabinId)?.groups ?? const <DrawerGroup>[];
    final drawerGroup = allGroups.firstWhereOrNull((g) => g.slot.id == job.cabinDrawerId);
    final locationItems = controller.toLocationItems(allGroups);
    final activeItem = locationItems.firstWhereOrNull((i) => i.cabinDrawerId == job.cabinDrawerId);

    final drawerCode = _drawerCode(drawerGroup);

    // Claude Design M04/M05: başlık + üç kart — Konum (kabinler + kuyruk
    // yerleşimi) · Çekmece detayı · işlem paneli.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MedPageHeader(
          title: stationContext.menu.name ?? '',
          subtitle: context.l10n.cabinExecution_subtitleOpen(activeCabin.name ?? '—', drawerCode),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 4,
                child: _ExecCard(
                  title: context.l10n.cabinExecution_locationTitle,
                  subtitle: context.l10n.cabinExecution_locationSubtitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StationCabinStrip(
                        cabins: stationContext.cabins,
                        viewedCabinId: job.cabinId,
                        onCabinTap: (_) {},
                        fitWidth: true,
                        subtitleOf: (cabin) => cabin.id == job.cabinId
                            ? context.l10n.cabinExecution_cabinActive
                            : context.l10n.cabinExecution_cabinWaiting,
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, thickness: 1, color: MedColors.border2),
                      const SizedBox(height: 12),
                      const _QueueLegend(),
                      const SizedBox(height: 12),
                      Expanded(
                        child: CabinLayoutOverviewPanel(cabin: activeCabin, items: locationItems, embedded: true),
                      ),
                    ],
                  ),
                ),
              ),
              if (activeItem != null)
                Expanded(
                  flex: 5,
                  child: _ExecCard(
                    title: context.l10n.cabinExecution_drawerDetailTitle,
                    subtitle: [activeCabin.name, drawerCode, drawerGroup?.drawerType?.name]
                        .whereType<String>()
                        .where((s) => s.isNotEmpty)
                        .join(' · '),
                    child: job.isKubik || job.isSerumTrayJob || job.targets.length < 2
                        ? DrawerLayoutOverviewPanel(item: activeItem, embedded: true)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: DrawerLayoutOverviewPanel(item: activeItem, embedded: true)),
                              const SizedBox(height: 16),
                              _DrawerTargets(job: job, current: target),
                            ],
                          ),
                  ),
                ),
              Expanded(flex: 9, child: _buildPanel(context, job, target, drawerGroup)),
            ],
          ),
        ),
      ],
    );
  }

  /// "Ç2" — Konum ve Çekmece detayı kartlarıyla aynı kod.
  String _drawerCode(DrawerGroup? group) => group == null ? 'Ç?' : drawerGroupCode(context, group);

  Widget _buildPanel(
    BuildContext context,
    CabinOperationDrawerJob job,
    CabinOperationTarget target,
    DrawerGroup? drawerGroup,
  ) {
    final controller = widget.controller;
    final jobs = controller.jobs;
    final completed = jobs.where((j) => j.status == CabinOperationJobStatus.completed).length;
    // Serum avadanlığı "Tamamla"dan önce yerine itilmiş olabilir (LidClosed).
    final stage = controller.drawerStage;
    final isOpened = stage is MasterDrawerOpened || (job.isSerumTrayJob && stage is MasterDrawerLidClosed);
    final canConfirm =
        isOpened &&
        !controller.isSaving &&
        !controller.isStopping &&
        target.isValid &&
        controller.isTakeGiveSatisfied;
    final takeGiveExpected = controller.takeGiveExpected;

    return CabinExecutionPanel(
      header: CabinExecutionHeader(
        code: compactAssignmentLocation(context, drawerGroup == null ? const [] : [drawerGroup], target.assignment),
        medicine: target.assignment.medicine,
        values: widget.headerValues?.call(context, target) ?? const [],
        trailing: widget.headerTrailing?.call(context, target),
      ),
      body: CabinDrawerStageOverlay(
        stage: controller.drawerStage,
        isStopping: controller.isStopping,
        isLastJob: controller.currentIndex >= jobs.length - 1,
        onRetryLid: controller.retryCubicLid,
        onSkipLid: controller.skipCurrentLid,
        onAcknowledgeLidClosed: controller.acknowledgeLidClosedManually,
        isSerumTray: target.serumTray != null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CabinOperationEntryBody(
                job: job,
                target: target,
                handlers: controller,
                drawerGroup: drawerGroup,
                enabled: !controller.isSaving,
                isPerCellMiadEnabled: controller.isPerCellMiadEnabled,
              ),
            ),
            if (takeGiveExpected != null) ...[
              const SizedBox(height: 12),
              CabinTakeGiveVerificationBar(
                expected: takeGiveExpected,
                reading: controller.takeGiveReading,
                isTrayPulled: controller.isTakeGiveTrayPulled,
                retryEntered: controller.takeGiveRetryEntered,
                onContinueWithoutEntry: controller.canContinueWithoutTakeGive
                    ? controller.continueWithoutTakeGive
                    : null,
              ),
            ],
          ],
        ),
      ),
      footer: CabinExecutionFooter(
        currentDrawer: (completed + 1).clamp(1, jobs.length),
        totalDrawers: jobs.length,
        isSaving: controller.isSaving,
        onStop: controller.isStopping ? null : controller.requestStop,
        onConfirm: canConfirm ? () => _confirmCurrent(target) : null,
      ),
    );
  }

  /// [SWREQ-CORE-MED-UNIT-001] Ölçü birimli ilaç boşaltılırken / imha
  /// edilirken açık şişe de işleme dahil olur — önce kullanıcıdan onay
  /// alınır (#301). Açık şişe yoksa doğrudan kaydedilir.
  void _confirmCurrent(CabinOperationTarget target) {
    final controller = widget.controller;
    final openAmount = target.removedOpenBottleAmount;
    final medicine = target.assignment.medicine;
    if (openAmount <= 0 || medicine is! Drug) {
      controller.confirmCurrent();
      return;
    }
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.custom,
      customTitle: context.l10n.cabinOperation_openBottle_dialogTitle,
      customMessage: context.l10n.cabinOperation_openBottle_dialogMessage(
        medicine.name ?? '',
        openAmount.formatFractional,
        medicine.doseUnit?.name ?? 'ml',
      ),
      iconData: PhosphorIcons.drop(),
      tone: MedTone.warning,
      confirmButtonText: context.l10n.cabinExecution_confirmAndSave,
      onConfirm: controller.confirmCurrent,
    );
  }
}

/// Yürütme ekranı kartı: başlık + alt satır + içerik (M04).
class _ExecCard extends StatelessWidget {
  const _ExecCard({required this.title, required this.subtitle, required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(subtitle, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3)),
          const SizedBox(height: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Kuyruk yerleşimi lejantı: Aktif · Tamamlandı · Başarısız · Bekliyor · Kuyrukta değil.
class _QueueLegend extends StatelessWidget {
  const _QueueLegend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color border, Color bg, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(
          width: 16,
          height: 12,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: border, width: 1.5),
          ),
        ),
        Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text2)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(MedColors.blue, MedColors.blueLight, l10n.cabinExecution_legendActive),
        item(MedColors.green, MedColors.greenLight, l10n.cabinExecution_legendCompleted),
        item(MedColors.red, MedColors.redLight, l10n.cabinExecution_legendFailed),
        item(MedColors.border, MedColors.surface, l10n.cabinExecution_legendPending),
        item(MedColors.border2, MedColors.surface2, l10n.cabinExecution_legendNotInQueue),
      ],
    );
  }
}

/// M04 "BU ÇEKMECEDEKİ HEDEFLER": aynı çekmecedeki hedefler ve durumları.
class _DrawerTargets extends StatelessWidget {
  const _DrawerTargets({required this.job, required this.current});

  final CabinOperationDrawerJob job;
  final CabinOperationTarget current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final targets = job.targets;
    final currentIndex = targets.indexWhere((t) => t.assignment.id == current.assignment.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.cabinExecution_drawerTargets,
          style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.5, color: MedColors.text2),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 190),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: targets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, i) {
              final t = targets[i];
              final active = i == currentIndex;
              final done = currentIndex >= 0 && i < currentIndex;
              final (String label, MedTone tone) = active
                  ? (l10n.cabinExecution_targetProcessing, MedTone.info)
                  : done
                  ? (l10n.cabinExecution_targetDone, MedTone.success)
                  : (l10n.cabinExecution_targetQueued, MedTone.neutral);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: active ? MedColors.blueLight : MedColors.surface2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(
                      '${i + 1}/${targets.length}',
                      style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t.assignment.medicine?.name ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 15,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                          color: MedColors.text,
                        ),
                      ),
                    ),
                    DsStatusPill.tone(label: label, tone: tone),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
