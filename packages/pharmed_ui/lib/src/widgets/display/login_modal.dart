// [SWREQ-CLI-AUTH-001] [IEC 62304 §5.5]
// Kiosk giriş dialogu (Claude Design C05/C14): başlık + dil seçici, e-posta ve
// şifre, "Giriş yap"; "veya" altında yönetici kartı kutusu ve dışarıdan verilen
// ek giriş kutusu (parmak izi). Giriş hatası dialog içinde banttır.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../pharmed_ui.dart';

enum _LoginMode { form, badge }

class LoginModal extends StatefulWidget {
  const LoginModal({
    super.key,
    required this.onLogin,
    this.isLoading = false,
    this.onLoginWithBadge,
    this.currentLanguage,
    this.onLanguageChanged,
    this.alternativeMethod,
  });

  final Future<void> Function(String username, String password, ValueChanged<String> onError) onLogin;

  /// null ise yönetici kartı kutusu gösterilmez.
  final Future<void> Function(String cardData, ValueChanged<String> onError)? onLoginWithBadge;
  final bool isLoading;

  /// Şu an seçili dil. null gelirse dil seçici gösterilmez.
  final AppLanguage? currentLanguage;

  /// Kullanıcı dil seçtiğinde tetiklenir. null ise dil seçici gösterilmez.
  final ValueChanged<AppLanguage>? onLanguageChanged;

  /// Yönetici kartı kutusunun yanındaki ek giriş kutusu (örn. parmak izi).
  /// Kendi durumunu kendisi çizer; [LoginMethodTile] ile aynı ölçüde olmalı.
  final Widget? alternativeMethod;

  bool get _showLanguageBar => currentLanguage != null && onLanguageChanged != null;

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  final _formKey = GlobalKey<FormState>();
  final _badgeFormKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();
  _LoginMode _mode = _LoginMode.form;
  String? _error;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    if (!mounted) return;
    setState(() => _error = msg);
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _submit() async {
    _clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.onLogin(_userCtrl.text.trim(), _passCtrl.text, _showError);
  }

  Future<void> _submitWithBadge() async {
    if (widget.onLoginWithBadge == null) return;
    _clearError();
    if (!(_badgeFormKey.currentState?.validate() ?? false)) return;
    final cardData = _cardCtrl.text.trim();
    if (cardData.isEmpty) return;
    await widget.onLoginWithBadge!(cardData, (msg) {
      // Kart okuyucu klavye gibi yazar — hatalı okumadan sonra alan temizlenir
      // ki ikinci okutma eskisine eklenmesin.
      _cardCtrl.clear();
      _showError(msg);
    });
  }

  void _setMode(_LoginMode mode) {
    setState(() {
      _mode = mode;
      _error = null;
      _cardCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasBadge = widget.onLoginWithBadge != null;
    final hasAlternatives = hasBadge || widget.alternativeMethod != null;

    return Dialog(
      backgroundColor: MedColors.surface,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.auth_loginTitle,
                      style: const TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                  ),
                  if (widget._showLanguageBar)
                    MedSegmentedButton(
                      selectedIndex: AppLanguage.values.indexOf(widget.currentLanguage!),
                      onChanged: (i) => widget.onLanguageChanged!(AppLanguage.values[i]),
                      labels: AppLanguage.values.map((l) => l.displayCode).toList(),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.topCenter,
                child: _mode == _LoginMode.form
                    ? KeyedSubtree(key: const ValueKey('login-form'), child: _form())
                    : KeyedSubtree(key: const ValueKey('login-badge'), child: _badge()),
              ),
              if (hasAlternatives && _mode == _LoginMode.form) ...[
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(child: Divider(color: MedColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.auth_orDivider,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                      ),
                    ),
                    const Expanded(child: Divider(color: MedColors.border)),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    if (hasBadge)
                      Expanded(
                        child: LoginMethodTile(
                          icon: PhosphorIcons.identificationCard(),
                          title: l10n.auth_badgeTileTitle,
                          subtitle: l10n.auth_badgeTileHint,
                          onTap: widget.isLoading ? null : () => _setMode(_LoginMode.badge),
                        ),
                      ),
                    if (widget.alternativeMethod != null) Expanded(child: widget.alternativeMethod!),
                  ],
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 22),
                _ErrorBanner(title: _error!, hint: l10n.auth_errorHint),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _form() {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          MedTextInputField(
            controller: _userCtrl,
            label: l10n.auth_emailLabel,
            onChanged: (_) => _clearError(),
            validator: Validators.cannotBlankValidator,
          ),
          MedTextInputField(
            controller: _passCtrl,
            obscureText: true,
            label: l10n.auth_passwordLabel,
            onChanged: (_) => _clearError(),
            validator: Validators.cannotBlankValidator,
            onFieldSubmitted: (_) => widget.isLoading ? null : _submit(),
          ),
          const SizedBox(height: 4),
          MedButton(
            label: l10n.auth_loginTitle,
            loadingLabel: l10n.auth_loggingIn,
            size: MedButtonSize.lg,
            fullWidth: true,
            prefixIcon: Icon(PhosphorIcons.signIn()),
            isLoading: widget.isLoading,
            onPressed: widget.isLoading ? null : _submit,
          ),
        ],
      ),
    );
  }

  /// Kart okuyucu klavye gibi yazar ve Enter gönderir; alan odakta beklenir.
  Widget _badge() {
    final l10n = context.l10n;
    return Form(
      key: _badgeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: MedColors.blueLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MedColors.blueMid),
            ),
            child: Row(
              spacing: 18,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(color: MedColors.surface, shape: BoxShape.circle),
                  child: widget.isLoading
                      ? const Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Icon(PhosphorIcons.identificationCard(), size: 30, color: MedColors.blueText),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        widget.isLoading ? l10n.auth_loggingIn : l10n.auth_badgeWaitingTitle,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      Text(
                        l10n.auth_badgeWaitingHint,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          MedTextInputField(
            controller: _cardCtrl,
            autoFocus: true,
            obscureText: true,
            label: l10n.auth_badgeFieldLabel,
            onChanged: (_) => _clearError(),
            validator: Validators.cannotBlankValidator,
            onFieldSubmitted: (_) => widget.isLoading ? null : _submitWithBadge(),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: MedButton(
                  label: l10n.common_dismissButton,
                  size: MedButtonSize.lg,
                  fullWidth: true,
                  variant: MedButtonVariant.secondary,
                  onPressed: widget.isLoading ? null : () => _setMode(_LoginMode.form),
                ),
              ),
              Expanded(
                child: MedButton(
                  label: l10n.auth_loginTitle,
                  size: MedButtonSize.lg,
                  fullWidth: true,
                  isLoading: widget.isLoading,
                  onPressed: widget.isLoading ? null : _submitWithBadge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "veya" altındaki büyük giriş yöntemi kutusu (yönetici kartı, parmak izi).
class LoginMethodTile extends StatelessWidget {
  const LoginMethodTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.tone,
    this.leading,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// Durum tonu (uyarı/hata/başarı). null → nötr mavi.
  final MedTone? tone;

  /// İkon yerine çizilecek özel öğe (ör. ilerleme göstergesi, nabız animasyonu).
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = tone == null ? null : MedSemanticColors.of(tone!);
    return Material(
      color: MedColors.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors?.border(alpha: 0.45) ?? MedColors.border, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 96),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: colors?.background ?? MedColors.blueLight, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: leading ?? Icon(icon, size: 26, color: colors?.foreground ?? MedColors.blueText),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(color: MedColors.redLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        spacing: 16,
        children: [
          Icon(PhosphorIcons.warningCircle(), size: 24, color: MedColors.redText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  hint,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
