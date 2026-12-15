// [SWREQ-MGR-AUTH-002]
// Şifre değiştir dialogu (G13): mevcut / yeni / yeni (tekrar).
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../notifier/change_password_notifier.dart';

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => const ChangePasswordView(),
    );
  }

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool _obscureConfirm = true;
  String? _error;

  Future<void> _submit(BuildContext context, ChangePasswordNotifier notifier) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    await notifier.changePassword();
    if (!context.mounted) return;
    if (notifier.isSuccess(notifier.submitOp)) {
      MessageUtils.showSuccessSnackbar(context, context.l10n.changePassword_successMessage);
      Navigator.pop(context, true);
    } else if (notifier.isFailed(notifier.submitOp)) {
      setState(() => _error = notifier.statusMessage ?? context.l10n.changePassword_errorFallback);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChangeNotifierProvider(
      create: (context) => ChangePasswordNotifier(changePasswordUseCase: context.read()),
      child: Consumer<ChangePasswordNotifier>(
        builder: (context, notifier, _) {
          return MedDialog(
            width: 440,
            icon: PhosphorIcons.key(),
            title: l10n.managerShell_changePassword,
            onClose: notifier.isSubmitting ? null : () => Navigator.pop(context),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    MedBanner(title: _error!, tone: MedTone.error),
                    const SizedBox(height: 16),
                  ],
                  _PasswordField(
                    label: l10n.changePassword_currentPasswordLabel,
                    obscure: notifier.obscureCurrent,
                    onToggle: notifier.toggleCurrent,
                    onChanged: notifier.changeCurrent,
                    autoFocus: true,
                    validator: Validators.cannotBlankValidator,
                  ),
                  const SizedBox(height: 16),
                  _PasswordField(
                    label: l10n.changePassword_newPasswordLabel,
                    obscure: notifier.obscureNew,
                    onToggle: notifier.toggleNew,
                    onChanged: notifier.changeNew,
                    validator: (v) {
                      final blank = Validators.cannotBlankValidator(v);
                      if (blank != null) return blank;
                      return (v ?? '').length < ChangePasswordNotifier.minLength
                          ? l10n.changePassword_minLengthHint('${ChangePasswordNotifier.minLength}')
                          : null;
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.changePassword_minLengthHint('${ChangePasswordNotifier.minLength}'),
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                  ),
                  const SizedBox(height: 16),
                  _PasswordField(
                    label: l10n.changePassword_confirmPasswordLabel,
                    obscure: _obscureConfirm,
                    onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    onChanged: notifier.changeConfirm,
                    validator: (v) => Validators.confirmPasswordValidator(v, notifier.newPassword),
                    onSubmitted: () => _submit(context, notifier),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      MedButton(
                        label: l10n.common_dismissButton,
                        variant: MedButtonVariant.secondary,
                        onPressed: notifier.isSubmitting ? null : () => Navigator.pop(context),
                      ),
                      MedButton(
                        label: l10n.common_saveButton,
                        isLoading: notifier.isSubmitting,
                        onPressed: notifier.isSubmitting ? null : () => _submit(context, notifier),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.obscure,
    required this.onToggle,
    required this.onChanged,
    this.validator,
    this.autoFocus = false,
    this.onSubmitted,
  });

  final String label;
  final bool obscure;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final bool autoFocus;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return MedTextInputField(
      label: label,
      obscureText: obscure,
      autoFocus: autoFocus,
      validator: validator,
      onChanged: (v) => onChanged(v ?? ''),
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      suffixIcon: IconButton(
        tooltip: obscure ? context.l10n.managerLogin_showPassword : context.l10n.managerLogin_hidePassword,
        splashRadius: 16,
        icon: Icon(obscure ? PhosphorIcons.eye() : PhosphorIcons.eyeSlash(), size: 16, color: MedColors.text3),
        onPressed: onToggle,
      ),
    );
  }
}
