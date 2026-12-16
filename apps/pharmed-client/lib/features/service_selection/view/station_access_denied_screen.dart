// [SWREQ-CORE-AUTH-002] [IEC 62304 §5.5]
// Kapı durum ekranları (Claude Design C18): yetki kontrol ediliyor, yetkisiz,
// cihaz kayıtlı değil, yetki doğrulanamadı. Yetkisiz durumda akış kilitlidir —
// servis seçimi gösterilmez, yalnızca oturum kapatılabilir.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'gate_shell.dart';

class StationAccessCheckingScreen extends StatelessWidget {
  const StationAccessCheckingScreen({super.key, this.station});

  final Station? station;

  @override
  Widget build(BuildContext context) {
    return GateShell(
      stationName: station?.name,
      child: GateStatusView(busy: true, title: context.l10n.stationAccess_checkingTitle, message: station?.name),
    );
  }
}

class StationAccessDeniedScreen extends StatelessWidget {
  const StationAccessDeniedScreen({super.key, required this.user, required this.station, required this.onLogout});

  final AppUser user;
  final Station? station;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stationName = station?.name ?? '—';
    return GateShell(
      stationName: station?.name,
      child: GateStatusView(
        icon: PhosphorIcons.lockKey(),
        tone: MedTone.error,
        title: l10n.stationAccess_deniedHeading,
        message: l10n.stationAccess_deniedBody(stationName),
        actions: [
          MedButton(
            label: l10n.stationAccess_logoutButton,
            size: MedButtonSize.lg,
            prefixIcon: Icon(PhosphorIcons.signOut()),
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class StationNotRegisteredScreen extends StatelessWidget {
  const StationNotRegisteredScreen({super.key, required this.onGoToSetup, required this.onLogout});

  final VoidCallback onGoToSetup;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GateShell(
      stationName: null,
      child: GateStatusView(
        icon: PhosphorIcons.linkBreak(),
        tone: MedTone.warning,
        title: l10n.stationAccess_notRegisteredHeading,
        message: l10n.stationAccess_notRegisteredBody,
        actions: [
          MedButton(
            label: l10n.stationAccess_logoutButton,
            size: MedButtonSize.lg,
            variant: MedButtonVariant.secondary,
            prefixIcon: Icon(PhosphorIcons.signOut()),
            onPressed: onLogout,
          ),
          MedButton(
            label: l10n.stationAccess_goToSetupButton,
            size: MedButtonSize.lg,
            prefixIcon: Icon(PhosphorIcons.gearSix()),
            onPressed: onGoToSetup,
          ),
        ],
      ),
    );
  }
}

class StationAccessVerifyErrorScreen extends StatelessWidget {
  const StationAccessVerifyErrorScreen({super.key, required this.onRetry, required this.onLogout});

  final VoidCallback onRetry;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GateShell(
      stationName: null,
      child: GateStatusView(
        icon: PhosphorIcons.cloudSlash(),
        tone: MedTone.warning,
        title: l10n.stationAccess_verifyErrorHeading,
        message: l10n.stationAccess_verifyErrorBody,
        actions: [
          MedButton(
            label: l10n.stationAccess_logoutButton,
            size: MedButtonSize.lg,
            variant: MedButtonVariant.secondary,
            prefixIcon: Icon(PhosphorIcons.signOut()),
            onPressed: onLogout,
          ),
          MedButton(
            label: l10n.common_retryButton,
            size: MedButtonSize.lg,
            prefixIcon: Icon(PhosphorIcons.arrowsCounterClockwise()),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
