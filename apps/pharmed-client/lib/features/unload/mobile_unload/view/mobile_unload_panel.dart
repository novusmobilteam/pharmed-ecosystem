import 'package:flutter/material.dart';
import 'package:pharmed_client/widgets/widgets.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/hardware.dart';
import '../../unload.dart';

class MobileUnloadPanel extends StatelessWidget {
  const MobileUnloadPanel({
    super.key,
    required this.notifier,
    required this.state,
    required this.drawerStage,
    required this.onStartUnload,
    required this.onSelectAssignment,
    required this.onChangePatient,
  });

  final MobileUnloadNotifier notifier;
  final MobileUnloadState state;
  final MobileDrawerStage drawerStage;
  final VoidCallback onStartUnload;
  final ValueChanged<BedAssignment> onSelectAssignment;
  final VoidCallback onChangePatient;

  bool get _isProcessActive => drawerStage.isActive;

  @override
  Widget build(BuildContext context) {
    return OperationPanelBase(
      mode: CabinOperationMode.unload,
      child: switch (state) {
        MobileUnloadUninitialized() ||
        MobileUnloadLoading() => const Center(child: CircularProgressIndicator(strokeWidth: 2)),

        MobileUnloadIdle() || MobileUnloadSlotSelected() || MobileUnloadNoPatient() => CabinPatientPickerList(
          assignments: state.availableAssignments,
          onSelected: onSelectAssignment,
        ),

        _ when state.readyContext != null => _buildReady(context, notifier, state.readyContext!),

        _ => throw StateError('Unhandled MobileUnloadState: $state'),
      },
    );
  }

  Widget _buildReady(BuildContext context, MobileUnloadNotifier notifier, MobileUnloadReady ready) {
    final hasUnloadableItems = ready.prescriptionItems.any(
      (i) => i.id != null && i.status == PrescriptionMovementType.purchasePending,
    );

    return Column(
      spacing: 12.0,
      children: [
        CabinActivePatientCard(
          patient: ready.patient,
          bed: ready.bed,
          room: ready.room,
          onChange: _isProcessActive ? null : onChangePatient,
        ),
        if (!_isProcessActive) ...[
          MobileRxFilterBar(
          datePreset: ready.datePreset,
          onDatePresetChanged: notifier.onDatePresetChanged,
          statusOptions: [null, ...PrescriptionMovementType.intakeableTypes],
          statusFilter: ready.statusFilter,
          onStatusFilterChanged: notifier.onStatusFilterChanged,
        ),
        ],
        Expanded(child: _UnloadPrescriptionList(items: ready.prescriptionItems)),
        _UnloadActionBar(
          drawerStage: drawerStage,
          onStart: onStartUnload,
          hasUnloadableItems: hasUnloadableItems,
          baselineCompleted: ready.baselineCompleted,
        ),
      ],
    );
  }
}

class _UnloadPrescriptionList extends StatelessWidget {
  const _UnloadPrescriptionList({required this.items});

  final List<PrescriptionItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const EmptyStateWidget(variant: EmptyStateVariant.noPrescription);
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 6, bottom: 6, right: 2),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return RxOperationCard(
          mode: RxOperationCardMode.unload,
          item: items[index],
          isSelected: false,
          rfidStatus: null,
          isEligible: false,
          onTap: () {},
        );
      },
    );
  }
}

class _UnloadActionBar extends StatelessWidget {
  const _UnloadActionBar({
    required this.drawerStage,
    required this.hasUnloadableItems,
    required this.baselineCompleted,
    required this.onStart,
  });

  final MobileDrawerStage drawerStage;
  final bool hasUnloadableItems;
  final bool baselineCompleted;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    // Çekmece açılıyor VEYA açıldı ama baseline henüz alınmadı → loading.
    final isOpening = drawerStage is MobileDrawerOpening || (drawerStage is MobileDrawerOpened && !baselineCompleted);

    return switch (drawerStage) {
      // Idle + sayılacak item var → başlat butonu
      MobileDrawerIdle() when hasUnloadableItems => MobileOperationFooter(
        button: MedButton(
          prefixIcon: Icon(Icons.play_arrow_rounded),
          label: context.l10n.unload_action_start,
          onPressed: onStart,
          isLoading: false,
          size: MedButtonSize.lg,
        ),
      ),

      // Açılıyor / taranıyor → aynı buton ama loading, basılamaz
      MobileDrawerOpening() || MobileDrawerOpened() when isOpening => MobileOperationFooter(
        button: MedButton(
          prefixIcon: Icon(Icons.play_arrow_rounded),
          label: context.l10n.unload_action_start,
          onPressed: null,
          isLoading: true,
          size: MedButtonSize.lg,
        ),
      ),

      _ => const SizedBox.shrink(),
    };
  }
}
