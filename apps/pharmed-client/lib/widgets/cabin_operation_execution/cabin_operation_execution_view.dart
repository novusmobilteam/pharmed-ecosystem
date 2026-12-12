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
        color: MedColors.red,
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

    return Row(
      spacing: 12.0,
      children: [
        Expanded(
          child: Column(
            spacing: 24.0,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StationCabinsOverview(cabins: stationContext.cabins, activeCabinId: job.cabinId),
              Expanded(
                child: CabinLayoutOverviewPanel(cabin: activeCabin, items: locationItems),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            spacing: 12.0,
            children: [
              if (activeItem != null)
                Expanded(
                  child: Column(
                    spacing: 24.0,
                    children: [
                      if (job.isKubik || job.isReturnDrawer || job.isSerumTrayJob) SizedBox(height: 220),
                      Expanded(flex: 3, child: DrawerLayoutOverviewPanel(item: activeItem)),
                    ],
                  ),
                ),
              Expanded(child: _buildPanel(context, job, target, drawerGroup)),
            ],
          ),
        ),
      ],
    );
  }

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
            if (takeGiveExpected != null) ...[
              CabinTakeGiveVerificationBar(
                expected: takeGiveExpected,
                reading: controller.takeGiveReading,
                isTrayPulled: controller.isTakeGiveTrayPulled,
                retryEntered: controller.takeGiveRetryEntered,
                onContinueWithoutEntry: controller.canContinueWithoutTakeGive
                    ? controller.continueWithoutTakeGive
                    : null,
              ),
              const SizedBox(height: 12),
            ],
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
      iconData: PhosphorIcons.warning(),
      color: MedColors.amberText,
      onConfirm: controller.confirmCurrent,
    );
  }
}
