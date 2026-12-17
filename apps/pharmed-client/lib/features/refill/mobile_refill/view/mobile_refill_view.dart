import 'package:flutter/material.dart';
import 'package:pharmed_client/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../notifier/mobile_refill_notifier.dart';
import '../notifier/mobile_refill_state.dart';
import 'mobile_refill_dialog.dart';
import 'mobile_refill_panel.dart';

class MobileRefillView extends ConsumerStatefulWidget {
  const MobileRefillView({super.key, this.data});

  final CabinVisualizerData? data;

  @override
  ConsumerState<MobileRefillView> createState() => _MobileRefillViewState();
}

class _MobileRefillViewState extends ConsumerState<MobileRefillView> {
  /// Dialog şu an ekranda mı? Çift açma / yanlış pop'lamayı engeller.
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _initialize(widget.data);
  }

  @override
  void didUpdateWidget(MobileRefillView old) {
    super.didUpdateWidget(old);
    if (widget.data?.cabinId != old.data?.cabinId) {
      _initialize(widget.data);
    }
  }

  void _initialize(CabinVisualizerData? data) {
    if (data == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mobileRefillNotifierProvider.notifier).init(data);
    });
  }

  void _syncDialog(BuildContext context) {
    final state = ref.read(mobileRefillNotifierProvider);
    final stage = ref.read(mobileDrawerSessionProvider).stage;
    final shouldBeOpen = state.shouldKeepDialog(stage);

    if (shouldBeOpen && !_isDialogOpen) {
      _isDialogOpen = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const MobileRefillDialog(),
      ).then((_) => _isDialogOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mobileRefillNotifierProvider);
    final notifier = ref.read(mobileRefillNotifierProvider.notifier);
    final drawerStage = ref.watch(mobileDrawerSessionProvider).stage;

    // Dialog sync — notifier veya drawer session değişimi her ikisini de tetikler
    ref.listen<MobileRefillState>(mobileRefillNotifierProvider, (_, _) {
      _syncDialog(context);
    });
    ref.listen<MobileDrawerSessionState>(mobileDrawerSessionProvider, (_, _) {
      _syncDialog(context);
    });

    ref.listen(mobileRefillNotifierProvider, (_, next) {
      if (next is MobileRefillError) {
        final stage = ref.read(mobileDrawerSessionProvider).stage;
        if (!next.shouldKeepDialog(stage)) {
          MessageUtils.showErrorSnackbar(context, next.message);
          notifier.dismissError();
        }
      } else if (next is MobileRefillFatalError) {
        MessageUtils.showErrorSnackbar(context, next.failure.message(context));
        notifier.dismissError();
      } else if (next is MobileRefillSuccess) {
        MessageUtils.showSuccessSnackbar(context, context.l10n.refill_success_completedMobile);
        notifier.dismissSuccess();
      }
    });

    if (widget.data == null || state is MobileRefillUninitialized) {
      return const EmptyStateWidget(variant: EmptyStateVariant.cabinData);
    }

    return CabinOperationScaffold(
      leftPanel: MobileCabinOverviewPanel(
        slots: state.slots,
        selectedSlotId: state.selectedSlotId,
        mode: CabinOperationMode.refill,
        onSlotTap: notifier.onSlotTap,
      ),
      centerPanel: MobileCabinDrawerPanel(
        drawerNo: mobileDrawerNo(state.slots, state.selectedSlotId),
        mode: CabinOperationMode.refill,
        slot: state.selectedSlot,
        selectedCell: state.selectedCell,
        onCellTap: notifier.onCellTap,
        assignmentByCoord: state.assignmentByCoord,
      ),
      rightPanel: MobileRefillPanel(
        state: state,
        notifier: notifier,
        drawerStage: drawerStage,
        onStartRefill: notifier.startRefill,
        onSelectAssignment: notifier.selectAssignment,
        onChangePatient: notifier.clearPatientSelection,
        onToggleItem: notifier.toggleItemSelection,
      ),
    );
  }
}
