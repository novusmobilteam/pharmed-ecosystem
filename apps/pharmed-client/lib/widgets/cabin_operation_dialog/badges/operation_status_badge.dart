import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../core/hardware/hardware.dart';

enum OperationPhase {
  normal,
  saving,
  error,
  fatal,
  rollback,

  /// Çekmece kapandı, RFID ile kapanış doğrulaması sürüyor (#414).
  verifying,
}

/// Dialog üst durum rozeti için tip-agnostik state özeti.
class OperationStatusInput {
  const OperationStatusInput({
    required this.phase,
    required this.drawerStage,
    required this.baselineCompleted,
    required this.canComplete,
    this.rollbackSettling = false, // rollback'te sonlanma anı (rfid boş)
  });

  final OperationPhase phase;
  final MobileDrawerStage drawerStage;
  final bool baselineCompleted;
  final bool canComplete;
  final bool rollbackSettling;
}

class OperationStatusBadge extends StatelessWidget {
  const OperationStatusBadge({super.key, required this.input});

  final OperationStatusInput input;

  @override
  Widget build(BuildContext context) {
    final (label, icon, bg, fg) = resolve(context, input);
    return MedChip(label: label, icon: icon, background: bg, foreground: fg, showBorder: false, mono: false);
  }

  /// Etiket, ikon, zemin ve ön plan rengi — dialog'un durum bloğu da kullanır.
  static (String, IconData, Color, Color) resolve(BuildContext context, OperationStatusInput i) {
    final stage = i.drawerStage;
    final l10n = context.l10n;

    // ── Özel fazlar ──
    if (i.phase == OperationPhase.fatal) {
      return (
        l10n.operationStatus_fatalErrorLabel,
        PhosphorIcons.warningOctagon(PhosphorIconsStyle.bold),
        MedColors.redLight,
        MedColors.red,
      );
    }
    if (i.phase == OperationPhase.saving) {
      return (
        l10n.common_action_saving,
        PhosphorIcons.circleNotch(PhosphorIconsStyle.bold),
        MedColors.blueLight,
        MedColors.blue,
      );
    }
    if (i.phase == OperationPhase.verifying) {
      return (
        l10n.operationStatus_verifyingLabel,
        PhosphorIcons.circleNotch(PhosphorIconsStyle.bold),
        MedColors.blueLight,
        MedColors.blue,
      );
    }
    if (i.phase == OperationPhase.error) {
      return (
        l10n.operationStatus_errorLabel,
        PhosphorIcons.warningCircle(PhosphorIconsStyle.bold),
        MedColors.redLight,
        MedColors.red,
      );
    }
    if (i.phase == OperationPhase.rollback) {
      if (stage is MobileDrawerOpening) {
        return (
          l10n.common_action_drawerOpening,
          PhosphorIcons.circleNotch(PhosphorIconsStyle.bold),
          MedColors.amberLight,
          MedColors.amber,
        );
      }
      if (stage is MobileDrawerOpened) {
        return (
          l10n.operationStatus_rollingBackLabel,
          PhosphorIcons.handPalm(PhosphorIconsStyle.bold),
          MedColors.amberLight,
          MedColors.amber,
        );
      }
      if (stage is MobileDrawerClosed && i.rollbackSettling) {
        return (
          l10n.operationStatus_finalizingLabel,
          PhosphorIcons.clock(PhosphorIconsStyle.bold),
          MedColors.amberLight,
          MedColors.amber,
        );
      }
      return (
        l10n.operationStatus_drugsStillInCabinetLabel,
        PhosphorIcons.warning(PhosphorIconsStyle.bold),
        MedColors.amberLight,
        MedColors.amber,
      );
    }

    // ── Normal (Ready ailesi) — drawerStage'e göre ──
    if (stage is MobileDrawerOpening) {
      return (
        l10n.common_action_drawerOpening,
        PhosphorIcons.circleNotch(PhosphorIconsStyle.bold),
        MedColors.blueLight,
        MedColors.blue,
      );
    }
    if (stage is MobileDrawerClosed) {
      return i.canComplete
          ? (
              l10n.common_action_drawerClosed,
              PhosphorIcons.checkCircle(PhosphorIconsStyle.bold),
              MedColors.greenLight,
              MedColors.green,
            )
          : (
              l10n.operationStatus_incompleteLabel,
              PhosphorIcons.warning(PhosphorIconsStyle.bold),
              MedColors.amberLight,
              MedColors.amber,
            );
    }
    if (!i.baselineCompleted) {
      return (
        l10n.operationStatus_scanningLabel,
        PhosphorIcons.tag(PhosphorIconsStyle.bold),
        MedColors.blueLight,
        MedColors.blue,
      );
    }
    return (
      l10n.refill_status_drawerOpen,
      PhosphorIcons.lockOpen(PhosphorIconsStyle.bold),
      MedColors.greenLight,
      MedColors.green,
    );
  }
}


/// Durum bloğunun türü (Claude Design B03/M08): bekleme mavi + dönen
/// gösterge, eylem amber, hata kırmızı, başarı yeşil.
enum OperationStatusKind { waiting, action, success, error }

extension OperationStatusInputX on OperationStatusInput {
  OperationStatusKind get kind {
    final stage = drawerStage;
    return switch (phase) {
      OperationPhase.fatal || OperationPhase.error => OperationStatusKind.error,
      OperationPhase.saving || OperationPhase.verifying => OperationStatusKind.waiting,
      OperationPhase.rollback => stage is MobileDrawerOpening ? OperationStatusKind.waiting : OperationStatusKind.action,
      OperationPhase.normal => switch (stage) {
        MobileDrawerOpening() => OperationStatusKind.waiting,
        MobileDrawerClosed() => canComplete ? OperationStatusKind.success : OperationStatusKind.action,
        _ when !baselineCompleted => OperationStatusKind.waiting,
        _ => OperationStatusKind.action,
      },
    };
  }

  /// Adım çubuğundaki etkin adım (0: ön tarama, 1: çekmece açık,
  /// 2: kapanış taraması, 3: kayıt).
  int get step {
    final stage = drawerStage;
    if (phase == OperationPhase.saving) return 3;
    if (phase == OperationPhase.verifying) return 2;
    if (stage is MobileDrawerOpening) return 0;
    if (stage is MobileDrawerOpened) return baselineCompleted ? 1 : 0;
    if (stage is MobileDrawerClosed) return phase == OperationPhase.normal && canComplete ? 3 : 2;
    return 0;
  }

  bool get stepFailed => phase == OperationPhase.error || phase == OperationPhase.fatal;
}
