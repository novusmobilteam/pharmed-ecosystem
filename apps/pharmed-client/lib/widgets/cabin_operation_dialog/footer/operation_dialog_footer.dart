// footer/operation_dialog_footer.dart
import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Footer içeriği — her dialog kendi state'inden hesaplar.
class FooterContent {
  const FooterContent({required this.hint, required this.actions});
  final String hint;
  final List<Widget> actions;
}

/// Tüm kabin işlem dialog'larında ortak footer kabuğu.
class OperationDialogFooter extends StatelessWidget {
  const OperationDialogFooter({super.key, required this.content});

  final FooterContent content;

  @override
  Widget build(BuildContext context) {
    // B03: eylemler sağa hizalı, ipucu solda küçük metin.
    if (content.hint.isEmpty && content.actions.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(content.hint, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3)),
          ),
          if (content.actions.isNotEmpty) const SizedBox(width: 12),
          for (final (i, action) in content.actions.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            action,
          ],
        ],
      ),
    );
  }
}

/// Footer action butonu kısayolları — dört dialog'da tekrar eden kalıplar.
class FooterActions {
  /// Primary aksiyon (tamamla). [onPressed] null ise disabled.
  static Widget primary(String label, VoidCallback? onPressed) =>
      MedButton(label: label, size: MedButtonSize.md, onPressed: onPressed);

  static Widget secondary(String label, VoidCallback? onPressed) =>
      MedButton(label: label, size: MedButtonSize.md, onPressed: onPressed, variant: MedButtonVariant.secondary);

  /// "Tekrar Dene" — Error state'inde.
  static Widget retry(VoidCallback onPressed) =>
      MedButton(label: contextlessL10n().common_retryButton, size: MedButtonSize.md, onPressed: onPressed);

  /// "Tamam" — FatalError dismiss.
  static Widget dismiss(VoidCallback onPressed) => MedButton(
    label: contextlessL10n().common_okButton,
    size: MedButtonSize.md,
    variant: MedButtonVariant.danger,
    onPressed: onPressed,
  );

  /// Loading butonu — Saving.
  static Widget saving() =>
      MedButton(label: contextlessL10n().common_action_saving, size: MedButtonSize.md, isLoading: true, onPressed: null);
}
