part of 'master_refund_view.dart';

class MasterRefundSelectionView extends StatelessWidget {
  const MasterRefundSelectionView({
    super.key,
    required this.stationContext,
    required this.notifier,
    required this.onStartRefund,
  });

  final StationCabinsContext stationContext;
  final MasterRefundSelectionNotifier notifier;
  final VoidCallback onStartRefund;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: MedSpacing.xl,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenTitle(menu: stationContext.menu),
        Expanded(
          child: Row(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 4, child: _RefundPatientPanel(notifier: notifier)),
              Expanded(
                flex: 11,
                child: _RefundRightPanel(notifier: notifier, onStartRefund: onStartRefund),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sol panel. Şimdilik mevcut HospitalizationPanel ile devam ediyor —
/// alımdaki PatientSelectionView'a geçiş ayrı bir adım.
class _RefundPatientPanel extends StatelessWidget {
  const _RefundPatientPanel({required this.notifier});

  final MasterRefundSelectionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: notifier.isStartingRefund,
      child: HospitalizationPanel(
        cellBuilder: (hosp) => PatientSelectionCard(
          hospitalization: hosp,
          onTap: () => notifier.selectHospitalization(hosp),
          showChevron: false,
          isSelected: notifier.selectedHospitalization?.id == hosp.id,
        ),
        onTypeChanged: notifier.clearSelection,
      ),
    );
  }
}

class _RefundRightPanel extends StatelessWidget {
  const _RefundRightPanel({required this.notifier, required this.onStartRefund});

  final MasterRefundSelectionNotifier notifier;
  final VoidCallback onStartRefund;

  // M12: tek beyaz panel — hasta kartı, "İade edilebilir kalemler" başlığı,
  // kalem kartları, altta "n kalem · çekmece açılacak" + İadeyi Başlat.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hosp = notifier.selectedHospitalization;
    final count = notifier.selectedItems.length;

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
          if (hosp != null) ...[
            PatientDetailHeader(key: ValueKey(hosp.id), hospitalization: hosp, margin: EdgeInsets.zero),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.refund_listTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.refund_listHint,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Expanded(child: _RefundablesContent(notifier: notifier)),
          if (hosp != null) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1, color: MedColors.border2),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: count == 0
                      ? const SizedBox.shrink()
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: l10n.cabinSelection_summaryItems('$count'),
                                style: const TextStyle(fontWeight: FontWeight.w600, color: MedColors.text),
                              ),
                              TextSpan(text: ' · ${l10n.refund_footerDrawerHint}'),
                            ],
                          ),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
                        ),
                ),
                MedButton(
                  label: l10n.refund_action_start,
                  prefixIcon: Icon(PhosphorIcons.downloadSimple()),
                  size: MedButtonSize.lg,
                  isLoading: notifier.isStartingRefund,
                  onPressed: notifier.canStart ? onStartRefund : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RefundablesContent extends StatelessWidget {
  const _RefundablesContent({required this.notifier});

  final MasterRefundSelectionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    if (notifier.selectedHospitalization == null) {
      return EmptySelectionView(
        title: context.l10n.common_noPatientSelectedEmptyTitle,
        description: context.l10n.refund_selectionEmptyDescription,
      );
    }

    if (notifier.isFetchingRefundables) {
      return Center(child: MedLoadingIndicator());
    }

    // Hata artık tüm ekranı değil yalnızca bu paneli kaplar — hasta listesi
    // erişilebilir kalır, kullanıcı tekrar deneyebilir ya da başka hasta seçebilir.
    if (notifier.isFetchFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: MedSpacing.lg,
          children: [
            EmptyStateWidget(variant: EmptyStateVariant.networkError),
            MedButton(
              label: context.l10n.common_retryButton,
              size: MedButtonSize.sm,
              prefixIcon: Icon(PhosphorIcons.arrowClockwise()),
              onPressed: notifier.retryFetch,
            ),
          ],
        ),
      );
    }

    if (notifier.refundables.isEmpty) {
      return NoDataView(
        title: context.l10n.refund_noRefundableDrugs,
        subtitle: context.l10n.refund_selectPatient,
        iconData: PhosphorIcons.arrowUUpLeft(),
      );
    }

    return ListView.separated(
      itemCount: notifier.refundables.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final item = notifier.refundables[index];
        return RefundableItemCard(key: ValueKey(item.id), notifier: notifier, item: item);
      },
    );
  }
}
