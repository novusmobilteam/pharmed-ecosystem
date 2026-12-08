part of 'mobile_unload_dialog.dart';

/// Dialog footer'ı. RFID yalnızca çekmece kapalıyken okunur (#420):
/// açılış öncesi tarama → çekmece açık (işlem) → kapanış taraması →
/// olağan dışı hareket varsa "Bu haliyle tamamla" / "Çekmeceyi açıp düzelt".
FooterContent _unloadFooter(
  BuildContext context,
  MobileUnloadState state,
  MobileDrawerStage drawerStage,
  MobileUnloadReady ready,
  MobileUnloadNotifier notifier,
) {
  final l10n = context.l10n;

  // ── Hint ──
  final hint = switch (state) {
    MobileUnloadFatalError(:final failure) => failure.message(context),
    MobileUnloadSaving() => l10n.common_action_saving,
    MobileUnloadSuccess() => l10n.cabinOperation_hint_completed,
    MobileUnloadError() => l10n.cabinOperation_hint_error,
    MobileUnloadVerifying() => l10n.cabinOperation_hint_verifying,
    MobileUnloadAnomaly(:final blocksCompletion) =>
      blocksCompletion ? l10n.cabinOperation_hint_anomalyBlocking : l10n.cabinOperation_hint_anomaly,
    MobileUnloadDrawerOpening(:final ready) when !ready.baselineCompleted => l10n.cabinOperation_hint_scanningBeforeOpen,
    _ => switch (drawerStage) {
      MobileDrawerOpened() => l10n.cabinOperation_hint_doThenClose,
      _ => l10n.refill_status_drawerOpening,
    },
  };

  // ── Actions ──
  final List<Widget> actions = switch (state) {
    MobileUnloadFatalError() => [FooterActions.dismiss(notifier.dismissError)],
    MobileUnloadSuccess() => [FooterActions.dismiss(notifier.dismissSuccess)],
    MobileUnloadSaving() => [FooterActions.saving()],
    MobileUnloadError() => [FooterActions.retry(notifier.retryComplete)],
    // Engelleyen harekette yalnızca düzeltme; süre dolunca otomatik tamamlanır (#467).
    MobileUnloadAnomaly(blocksCompletion: true) => [
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    MobileUnloadAnomaly() => [
      FooterActions.secondary(l10n.cabinOperation_action_completeAsIs, notifier.completeAsIs),
      const SizedBox(width: 10),
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    // Sahte donanımda kapatılacak gerçek çekmece yok: kapanışı taklit et.
    MobileUnloadReady() when HardwareConfig.isMock && drawerStage is MobileDrawerOpened => [
      FooterActions.secondary(l10n.cabinOperation_action_closeDrawerMock, notifier.closeMockDrawer),
    ],
    _ => const [],
  };

  return FooterContent(hint: hint, actions: actions);
}
