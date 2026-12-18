import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../widgets/widgets.dart';

import '../../refund.dart';

class MobileRefundView extends ConsumerWidget {
  const MobileRefundView({super.key, required this.menu, this.cabinData});

  final MenuItem menu;
  final CabinVisualizerData? cabinData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cabinId = cabinData?.cabinId;

    if (cabinId == null) {
      return const EmptyStateWidget(variant: EmptyStateVariant.cabinData);
    }

    return _MobileRefundBodyView(cabinId: cabinId, menu: menu, data: cabinData!);
  }
}

class _MobileRefundBodyView extends ConsumerStatefulWidget {
  const _MobileRefundBodyView({required this.cabinId, required this.menu, required this.data});

  final int cabinId;
  final MenuItem menu;
  final CabinVisualizerData data;

  @override
  ConsumerState<_MobileRefundBodyView> createState() => _MobileRefundBodyViewState();
}

class _MobileRefundBodyViewState extends ConsumerState<_MobileRefundBodyView> {
  @override
  void initState() {
    super.initState();
    _initialize(widget.cabinId);
  }

  @override
  void didUpdateWidget(_MobileRefundBodyView old) {
    super.didUpdateWidget(old);
    _initialize(widget.cabinId);
  }

  void _initialize(int cabinId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(refundNotifierProvider.notifier).init(cabinId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(refundNotifierProvider);
    final notifier = ref.read(refundNotifierProvider.notifier);

    // Hata / başarı snackbar
    ref.listen(refundNotifierProvider, (_, next) {
      if (next is MobileRefundError) {
        MessageUtils.showErrorSnackbar(context, next.message);
        notifier.dismissError();
      } else if (next is MobileRefundSuccess) {
        MessageUtils.showSuccessDialog(
          context,
          context.l10n.refund_success_title,
          description: context.l10n.refund_success_message,
        );
        notifier.dismissSuccess();
      }
    });

    if (state is MobileRefundUninitialized || state is MobileRefundLoading) {
      return Center(child: MedLoadingIndicator());
    }

    if (state.hospitalizations.isEmpty) {
      return EmptyStateWidget(
        icon: PhosphorIcons.usersThree(),
        size: EmptyStateSize.normal,
        title: context.l10n.prescription_noPatients_title,
        description: context.l10n.prescription_noPatients_message,
      );
    }

    // Claude Design B07: üç panel — çekmeceler · gözler · hasta + kalemler.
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

  final MobileRefundState state;
  final RefundNotifier notifier;

  @override
  Widget build(BuildContext context) {
    if (state.isPrescriptionsLoading) {
      return Center(child: MedLoadingIndicator());
    }

    if (!state.isPatientSelected) {
      return const EmptyStateWidget(variant: EmptyStateVariant.noPatientSelected);
    }

    if (state.refundables.isEmpty) {
      return const EmptyStateWidget(variant: EmptyStateVariant.noRefundableDrugs);
    }

    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.mobileRefund_listTitle,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: FontWeight.w600, color: MedColors.text),
        ),
        Text(
          l10n.mobileRefund_listSubtitle,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: state.refundables.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final item = state.refundables[i];
              final isSelected = state.selectedItem?.id == item.id;
              void select() {
                if (!isSelected) notifier.onDrugTap(item);
              }

              return MobileActionItemCard(
                item: item,
                isSelected: isSelected,
                quantity: state.quantity ?? 1,
                maxQuantity: (item.dosePiece ?? 0).toDouble(),
                locked: state.isBusy,
                onSelect: select,
                onQuantityChanged: notifier.onQuantityChanged,
                actions: [
                  MedButton(
                    label: state.isChecking && isSelected
                        ? l10n.refund_action_checking
                        : l10n.refund_action_refund,
                    prefixIcon: Icon(PhosphorIcons.arrowCounterClockwise()),
                    isLoading: state.isBusy && isSelected,
                    onPressed: state.isBusy
                        ? null
                        : () {
                            select();
                            notifier.refund();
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
