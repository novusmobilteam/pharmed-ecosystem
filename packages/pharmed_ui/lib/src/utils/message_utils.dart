import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:pharmed_ui/pharmed_ui.dart'; // MedButton buradan gelir

enum MessageType { success, error, warning, info }

enum ConfirmAction { delete, exit, save, discard, custom }

class MessageUtils {
  // === TOAST INITIALIZATION ===

  static void initFToast(BuildContext context) {
    FToast fToast = FToast();
    fToast.init(context);
  }

  // === CONFIRM DIALOG METHODS ===

  static void showConfirmDialog({
    required BuildContext context,
    required ConfirmAction action,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    String? customTitle,
    String? customMessage,
    String? confirmButtonText,
    String? cancelButtonText,
    Color? color,
    IconData? iconData,
    bool barrierDismissible = false,
    MedTone? tone,
    MedButtonVariant? confirmVariant,
    IconData? confirmIcon,
    Widget? content,
  }) {
    final dialogContent = _getConfirmDialogContent(action, context);
    final resolvedConfirmButtonText = confirmButtonText ?? context.l10n.common_confirmButton;
    final resolvedCancelButtonText = cancelButtonText ?? context.l10n.common_dismissButton;

    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: MedColors.scrim,
      builder: (dialogContext) => MedAlertDialog(
        title: customTitle ?? dialogContent.title,
        message: customMessage ?? dialogContent.message,
        icon: iconData ?? dialogContent.icon,
        tone: tone ?? dialogContent.tone,
        // Ton verildiyse renkler tondan gelir; eski `color` yalnızca tonsuz çağrılarda.
        iconColor: tone == null ? color : null,
        iconBackground: tone == null ? color?.withValues(alpha: 0.1) : null,
        content: content,
        confirmIcon: confirmIcon == null ? null : Icon(confirmIcon),
        cancelLabel: resolvedCancelButtonText,
        onCancel: () {
          Navigator.of(dialogContext).pop();
          onCancel?.call();
        },
        confirmLabel: resolvedConfirmButtonText,
        confirmVariant: confirmVariant ?? dialogContent.buttonVariant,
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          onConfirm();
        },
      ),
    );
  }

  // === SHORTCUT METHODS FOR COMMON ACTIONS ===

  static void showConfirmDeleteDialog({
    required BuildContext context,
    required VoidCallback onConfirm,
    String? itemName,
  }) {
    showConfirmDialog(
      context: context,
      action: ConfirmAction.delete,
      onConfirm: onConfirm,
      confirmButtonText: context.l10n.common_deleteTooltip,
      customMessage: itemName != null ? context.l10n.dialog_deleteItemMessage(itemName) : null,
    );
  }

  static void showConfirmExitDialog({
    required BuildContext context,
    required VoidCallback onConfirm,
    bool hasUnsavedChanges = true,
  }) {
    showConfirmDialog(
      context: context,
      action: ConfirmAction.exit,
      onConfirm: onConfirm,
      confirmButtonText: context.l10n.dialog_exitConfirmButtonText,
      customMessage: hasUnsavedChanges
          ? context.l10n.dialog_exitConfirmMessage
          : context.l10n.dialog_exitConfirmMessageNoChanges,
    );
  }

  static void showConfirmSaveDialog({required BuildContext context, required VoidCallback onConfirm}) {
    showConfirmDialog(
      context: context,
      action: ConfirmAction.save,
      onConfirm: onConfirm,
      confirmButtonText: context.l10n.common_saveButton,
    );
  }

  static void showConfirmDiscardDialog({required BuildContext context, required VoidCallback onConfirm}) {
    showConfirmDialog(
      context: context,
      action: ConfirmAction.discard,
      onConfirm: onConfirm,
      confirmButtonText: context.l10n.dialog_confirmDiscardButton,
    );
  }

  static void showConfirmLogoutDialog({required BuildContext context, required VoidCallback onConfirm}) {
    showConfirmDialog(
      context: context,
      customTitle: context.l10n.dialog_logoutTitle,
      customMessage: context.l10n.dialog_logoutMessage,
      iconData: PhosphorIcons.signOut(),
      action: ConfirmAction.exit,
      onConfirm: onConfirm,
      confirmButtonText: context.l10n.dialog_exitConfirmButtonText,
    );
  }

  // === SNACKBAR / TOAST MESSAGE METHODS ===

  /// Ekranın altında [MedToast] gösterir (tasarım "05", #502).
  /// [actionLabel] + [onAction] verilirse sağda eylem ("Geri al") çizilir.
  static void showSnackbar({
    required BuildContext context,
    required String message,
    required MessageType type,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final fToast = FToast()..init(context);
    fToast.showToast(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: MedToast(
          message: message,
          tone: _toneOf(type),
          actionLabel: actionLabel,
          onAction: onAction == null
              ? null
              : () {
                  fToast.removeCustomToast();
                  onAction();
                },
        ),
      ),
      gravity: ToastGravity.BOTTOM,
      toastDuration: duration,
      fadeDuration: const Duration(milliseconds: 250),
    );
  }

  static MedTone _toneOf(MessageType type) => switch (type) {
    MessageType.success => MedTone.success,
    MessageType.error => MedTone.error,
    MessageType.warning => MedTone.warning,
    MessageType.info => MedTone.info,
  };

  static void showSuccessSnackbar(BuildContext context, String? message) {
    showSnackbar(
      context: context,
      message: message ?? context.l10n.common_operationSuccessMessage,
      type: MessageType.success,
    );
  }

  static void showErrorSnackbar(BuildContext context, String? message) {
    showSnackbar(
      context: context,
      message: message ?? context.l10n.core_genericErrorRetryMessage,
      type: MessageType.error,
    );
  }

  static void showWarningSnackbar(BuildContext context, String message) {
    showSnackbar(context: context, message: message, type: MessageType.warning);
  }

  static void showInfoSnackbar(BuildContext context, String message) {
    showSnackbar(context: context, message: message, type: MessageType.info);
  }

  // === DIALOG MESSAGE METHODS ===

  static void showErrorDialog(BuildContext context, String? message, {String? description}) {
    final resolvedMessage = message ?? context.l10n.core_genericErrorRetryMessage;
    showDialog(
      context: context,
      barrierColor: MedColors.scrim,
      builder: (context) =>
          _CustomMessageDialog(message: resolvedMessage, type: MessageType.error, description: description),
    );
  }

  static void showSuccessDialog(BuildContext context, String? message, {String? description}) {
    final resolvedMessage = message ?? context.l10n.common_operationSuccessMessage;
    showDialog(
      context: context,
      barrierColor: MedColors.scrim,
      builder: (context) =>
          _CustomMessageDialog(message: resolvedMessage, type: MessageType.success, description: description),
    );
  }

  static void showWarningDialog(BuildContext context, String? message, {String? description}) {
    final resolvedMessage = message ?? context.l10n.common_warningTitle;
    showDialog(
      context: context,
      barrierColor: MedColors.scrim,
      builder: (context) =>
          _CustomMessageDialog(message: resolvedMessage, type: MessageType.warning, description: description),
    );
  }

  // === PRIVATE HELPERS ===

  static _ConfirmDialogContent _getConfirmDialogContent(ConfirmAction action, BuildContext context) {
    switch (action) {
      case ConfirmAction.delete:
        return _ConfirmDialogContent(
          title: context.l10n.dialog_deleteTitle,
          message: context.l10n.dialog_deleteDefaultMessage,
          icon: PhosphorIcons.trash(),
          tone: MedTone.error,
          buttonVariant: MedButtonVariant.danger,
        );
      case ConfirmAction.exit:
        return _ConfirmDialogContent(
          title: context.l10n.dialog_exitTitle,
          message: context.l10n.dialog_exitMessage,
          icon: PhosphorIcons.signOut(),
          tone: MedTone.warning,
          buttonVariant: MedButtonVariant.secondary,
        );
      case ConfirmAction.save:
        return _ConfirmDialogContent(
          title: context.l10n.dialog_saveTitle,
          message: context.l10n.dialog_saveMessage,
          icon: PhosphorIcons.floppyDisk(),
          tone: MedTone.info,
          buttonVariant: MedButtonVariant.primary,
        );
      case ConfirmAction.discard:
        return _ConfirmDialogContent(
          title: context.l10n.dialog_discardTitle,
          message: context.l10n.dialog_discardMessage,
          icon: PhosphorIcons.xCircle(),
          tone: MedTone.warning,
          buttonVariant: MedButtonVariant.secondary,
        );
      case ConfirmAction.custom:
        return _ConfirmDialogContent(
          title: context.l10n.dialog_customConfirmTitle,
          message: context.l10n.dialog_customConfirmMessage,
          icon: PhosphorIcons.question(),
          tone: MedTone.info,
          buttonVariant: MedButtonVariant.primary,
        );
    }
  }
}

// === SUPPORTING CLASSES ===

class _ConfirmDialogContent {
  final String title;
  final String message;
  final IconData icon;
  final MedTone tone;
  final MedButtonVariant buttonVariant;

  _ConfirmDialogContent({
    required this.title,
    required this.message,
    required this.icon,
    required this.tone,
    required this.buttonVariant,
  });
}

class _CustomMessageDialog extends StatelessWidget {
  final String message;
  final MessageType type;
  final String? description;

  const _CustomMessageDialog({required this.message, required this.type, this.description});

  @override
  Widget build(BuildContext context) {
    return MedAlertDialog(
      title: message,
      message: description,
      tone: MessageUtils._toneOf(type),
      confirmLabel: context.l10n.common_okButton,
      onConfirm: () => Navigator.of(context).pop(),
    );
  }
}
