part of 'mobile_refill_dialog.dart';

/// Dialog footer'ı. RFID yalnızca çekmece kapalıyken okunur (#420):
/// açılış öncesi tarama → çekmece açık (işlem) → kapanış taraması →
/// olağan dışı hareket varsa "Bu haliyle tamamla" / "Çekmeceyi açıp düzelt".
FooterContent _refillFooter(
  BuildContext context,
  MobileRefillState state,
  MobileDrawerStage stage,
  MobileRefillReady ready,
  MobileRefillNotifier notifier,
) {
  final l10n = context.l10n;

  // ── Hint ──
  final hint = switch (state) {
    MobileRefillFatalError(:final failure) => failure.message(context),
    MobileRefillSaving() => l10n.common_action_saving,
    MobileRefillSuccess() => l10n.cabinOperation_hint_completed,
    MobileRefillError() => l10n.cabinOperation_hint_error,
    MobileRefillVerifying() => l10n.cabinOperation_hint_verifying,
    MobileRefillAnomaly(:final blocksCompletion) =>
      blocksCompletion ? l10n.cabinOperation_hint_anomalyBlocking : l10n.cabinOperation_hint_anomaly,
    MobileRefillDrawerOpening(:final ready) when !ready.baselineCompleted => l10n.cabinOperation_hint_scanningBeforeOpen,
    _ => switch (stage) {
      MobileDrawerOpened() => l10n.cabinOperation_hint_doThenClose,
      _ => l10n.refill_status_drawerOpening,
    },
  };

  // ── Actions ──
  final List<Widget> actions = switch (state) {
    MobileRefillFatalError() => [FooterActions.dismiss(notifier.dismissError)],
    MobileRefillSuccess() => [FooterActions.dismiss(notifier.dismissSuccess)],
    MobileRefillSaving() => [FooterActions.saving()],
    MobileRefillError() => [FooterActions.retry(notifier.retryComplete)],
    // Engelleyen harekette yalnızca düzeltme; süre dolunca otomatik tamamlanır (#467).
    MobileRefillAnomaly(blocksCompletion: true) => [
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    MobileRefillAnomaly() => [
      FooterActions.secondary(l10n.cabinOperation_action_completeAsIs, notifier.completeAsIs),
      const SizedBox(width: 10),
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    // Sahte donanımda kapatılacak gerçek çekmece yok: kapanışı taklit et.
    MobileRefillReady() when HardwareConfig.isMock && stage is MobileDrawerOpened => [
      FooterActions.secondary(l10n.cabinOperation_action_closeDrawerMock, notifier.closeMockDrawer),
    ],
    _ => const [],
  };

  return FooterContent(hint: hint, actions: actions);
}
