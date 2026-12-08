part of 'mobile_census_dialog.dart';

/// Dialog footer'ı. RFID yalnızca çekmece kapalıyken okunur (#420):
/// açılış öncesi tarama → çekmece açık (işlem) → kapanış taraması →
/// olağan dışı hareket varsa "Bu haliyle tamamla" / "Çekmeceyi açıp düzelt".
FooterContent _censusFooter(
  BuildContext context,
  MobileCensusState state,
  MobileDrawerStage drawerStage,
  MobileCensusReady ready,
  MobileCensusNotifier notifier,
) {
  final l10n = context.l10n;

  // ── Hint ──
  final hint = switch (state) {
    MobileCensusFatalError(:final failure) => failure.message(context),
    MobileCensusSaving() => l10n.common_action_saving,
    MobileCensusSuccess() => l10n.cabinOperation_hint_completed,
    MobileCensusError() => l10n.cabinOperation_hint_error,
    MobileCensusVerifying() => l10n.cabinOperation_hint_verifying,
    MobileCensusAnomaly(:final blocksCompletion) =>
      blocksCompletion ? l10n.cabinOperation_hint_anomalyBlocking : l10n.cabinOperation_hint_anomaly,
    MobileCensusDrawerOpening(:final ready) when !ready.baselineCompleted => l10n.cabinOperation_hint_scanningBeforeOpen,
    _ => switch (drawerStage) {
      MobileDrawerOpened() => l10n.cabinOperation_hint_doThenClose,
      _ => l10n.refill_status_drawerOpening,
    },
  };

  // ── Actions ──
  final List<Widget> actions = switch (state) {
    MobileCensusFatalError() => [FooterActions.dismiss(notifier.dismissError)],
    MobileCensusSuccess() => [FooterActions.dismiss(notifier.dismissSuccess)],
    MobileCensusSaving() => [FooterActions.saving()],
    MobileCensusError() => [FooterActions.retry(notifier.retryComplete)],
    // Engelleyen harekette yalnızca düzeltme; süre dolunca otomatik tamamlanır (#467).
    MobileCensusAnomaly(blocksCompletion: true) => [
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    MobileCensusAnomaly() => [
      FooterActions.secondary(l10n.cabinOperation_action_completeAsIs, notifier.completeAsIs),
      const SizedBox(width: 10),
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    // Sahte donanımda kapatılacak gerçek çekmece yok: kapanışı taklit et.
    MobileCensusReady() when HardwareConfig.isMock && drawerStage is MobileDrawerOpened => [
      FooterActions.secondary(l10n.cabinOperation_action_closeDrawerMock, notifier.closeMockDrawer),
    ],
    _ => const [],
  };

  return FooterContent(hint: hint, actions: actions);
}
