import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/widgets.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../waste.dart';

class MobileWasteView extends ConsumerWidget {
  const MobileWasteView({super.key, required this.menu, this.cabinData});

  final MenuItem menu;
  final CabinVisualizerData? cabinData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cabinId = cabinData?.cabinId;

    if (cabinId == null) {
      return const EmptyStateWidget(variant: EmptyStateVariant.cabinData);
    }

    return _MobileWasteBodyView(cabinId: cabinId, menu: menu, data: cabinData!);
  }
}

class _MobileWasteBodyView extends ConsumerStatefulWidget {
  const _MobileWasteBodyView({required this.cabinId, required this.menu, required this.data});

  final int cabinId;
  final MenuItem menu;
  final CabinVisualizerData data;

  @override
  ConsumerState<_MobileWasteBodyView> createState() => _MobileWasteBodyViewState();
}

class _MobileWasteBodyViewState extends ConsumerState<_MobileWasteBodyView> {
  @override
  void initState() {
    super.initState();
    _initialize(widget.cabinId);
  }

  @override
  void didUpdateWidget(_MobileWasteBodyView old) {
    super.didUpdateWidget(old);
    if (widget.cabinId != old.cabinId) _initialize(widget.cabinId);
  }

  void _initialize(int cabinId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mobileWasteNotifierProvider.notifier).init(cabinId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mobileWasteNotifierProvider);
    final notifier = ref.read(mobileWasteNotifierProvider.notifier);

    // Hata / başarı snackbar
    ref.listen(mobileWasteNotifierProvider, (_, next) {
      if (next is MobileWasteError) {
        MessageUtils.showErrorSnackbar(context, next.message);
        notifier.dismissError();
      } else if (next is MobileWasteSuccess) {
        final msg = next.isWastage ? context.l10n.wastage_success_title : context.l10n.destruction_success_title;
        final description = next.isWastage
            ? context.l10n.wastage_success_message
            : context.l10n.destruction_success_message;
        MessageUtils.showSuccessDialog(context, msg, description: description);
        notifier.dismissSuccess();
      }
    });

    if (state is MobileWasteUninitialized || state is MobileWasteLoading) {
      return Center(child: MedLoadingIndicator());
    }

    // Kabine atanmış hasta yoksa boş durum
    if (state.hospitalizations.isEmpty) {
      return EmptyStateWidget(
        icon: PhosphorIcons.usersThree(),
        size: EmptyStateSize.normal,
        title: context.l10n.prescription_noPatients_title,
        description: context.l10n.prescription_noPatients_message,
      );
    }

    // Claude Design B08: üç panel — çekmeceler · gözler · hasta + kalemler.
    return MobileOperationPage(
      menu: widget.menu,
      child: MobileBedCabinLayout(
        data: widget.data,
        mode: CabinOperationMode.assign,
        selectedPatient: state.selectedPatient,
        onPatientSelected: notifier.onPatientTap,
        patientContent: _RightPanel(state: state, notifier: notifier),
      ),
    );
  }
}

class _RightPanel extends StatelessWidget {
  const _RightPanel({required this.state, required this.notifier});

  final MobileWasteState state;
  final MobileWasteNotifier notifier;

  @override
  Widget build(BuildContext context) {
    if (state.isPrescriptionsLoading) {
      return Center(child: MedLoadingIndicator());
    }

    if (!state.isPatientSelected) {
      return const EmptyStateWidget(variant: EmptyStateVariant.noPatientSelected);
    }

    if (state.disposables.isEmpty) {
      return const EmptyStateWidget(variant: EmptyStateVariant.noWastableDrugs);
    }

    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.mobileWaste_listTitle,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: FontWeight.w600, color: MedColors.text),
        ),
        Text(
          l10n.mobileWaste_listSubtitle,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: state.disposables.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final item = state.disposables[i];
              final isSelected = state.selectedItem?.id == item.id;
              final saving = state.isSaving && isSelected;
              void select() {
                if (!isSelected) notifier.onDrugTap(item);
              }

              return MobileActionItemCard(
                item: item,
                isSelected: isSelected,
                quantity: state.quantity ?? 1,
                maxQuantity: (item.dosePiece ?? 0).toDouble(),
                subtitle: l10n.waste_label_applied(
                  item.medicine?.prescriptionDoseText(context, item.dosePiece) ?? item.dosePiece.formatFractional,
                ),
                locked: state.isSaving,
                onSelect: select,
                onQuantityChanged: notifier.onQuantityChanged,
                actions: [
                  MedButton(
                    label: l10n.waste_action_wastage,
                    variant: MedButtonVariant.secondary,
                    prefixIcon: Icon(PhosphorIcons.fire()),
                    isLoading: saving,
                    onPressed: state.isSaving
                        ? null
                        : () {
                            select();
                            notifier.wastage();
                          },
                  ),
                  MedButton(
                    label: l10n.waste_action_destruction,
                    variant: MedButtonVariant.danger,
                    prefixIcon: Icon(PhosphorIcons.trash()),
                    onPressed: state.isSaving
                        ? null
                        : () {
                            select();
                            notifier.destruction();
                          },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

