part of 'mobile_intake_dialog.dart';

/// Dialog footer'ı. RFID yalnızca çekmece kapalıyken okunur (#420):
/// açılış öncesi tarama → çekmece açık (işlem) → kapanış taraması →
/// olağan dışı hareket varsa "Bu haliyle tamamla" / "Çekmeceyi açıp düzelt".
FooterContent _intakeFooter(
  BuildContext context,
  MobileIntakeState state,
  MobileDrawerStage stage,
  MobileIntakeReady ready,
  MobileIntakeNotifier notifier,
) {
  final l10n = context.l10n;

  // ── Hint ──
  final hint = switch (state) {
    MobileIntakeFatalError(:final failure) => failure.message(context),
    MobileIntakeSaving() => l10n.common_action_saving,
    MobileIntakeSuccess() => l10n.cabinOperation_hint_completed,
    MobileIntakeError() => l10n.cabinOperation_hint_error,
    MobileIntakeVerifying() => l10n.cabinOperation_hint_verifying,
    MobileIntakeAnomaly(:final blocksCompletion) =>
      blocksCompletion ? l10n.cabinOperation_hint_anomalyBlocking : l10n.cabinOperation_hint_anomaly,
    MobileIntakeDrawerOpening(:final ready) when !ready.baselineCompleted => l10n.cabinOperation_hint_scanningBeforeOpen,
    _ => switch (stage) {
      MobileDrawerOpened() => l10n.cabinOperation_hint_doThenClose,
      _ => l10n.refill_status_drawerOpening,
    },
  };

  // ── Actions ──
  final List<Widget> actions = switch (state) {
    MobileIntakeFatalError() => [FooterActions.dismiss(notifier.dismissError)],
    MobileIntakeSuccess() => [FooterActions.dismiss(notifier.dismissSuccess)],
    MobileIntakeSaving() => [FooterActions.saving()],
    MobileIntakeError() => [FooterActions.retry(notifier.retryComplete)],
    // Engelleyen harekette yalnızca düzeltme; süre dolunca otomatik tamamlanır (#467).
    MobileIntakeAnomaly(blocksCompletion: true) => [
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    MobileIntakeAnomaly() => [
      FooterActions.secondary(l10n.cabinOperation_action_completeAsIs, notifier.completeAsIs),
      const SizedBox(width: 10),
      FooterActions.primary(l10n.cabinOperation_action_openAndFix, notifier.openToFix),
    ],
    // Sahte donanımda kapatılacak gerçek çekmece yok: kapanışı taklit et.
    MobileIntakeReady() when HardwareConfig.isMock && stage is MobileDrawerOpened => [
      FooterActions.secondary(l10n.cabinOperation_action_closeDrawerMock, notifier.closeMockDrawer),
    ],
    _ => const [],
  };

  return FooterContent(hint: hint, actions: actions);
}
