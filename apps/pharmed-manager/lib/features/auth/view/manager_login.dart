// [SWREQ-MGR-AUTH-001] [HAZ-009]
// Manager giriş ekranı (G04) ve kilitli oturumda yeniden giriş dialogu (G13).
// - Oturum yokken tam sayfa giriş.
// - Oturum kullanıcı istemeden kapanınca (hareketsizlik / sunucu) açık ekran
//   bulanık olarak arkada kalır, üstünde yeniden giriş dialogu açılır.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/core.dart';
import '../../settings/notifier/settings_notifier.dart';
import '../notifier/auth_notifier.dart';
import '../notifier/auth_state.dart';

/// Derleme sürümü (`--dart-define=APP_VERSION=v0.4.1`, README).
const String _appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

/// "Beni hatırla": yalnızca e-posta saklanır, şifre asla.
const String _rememberedEmailKey = 'manager.login.rememberedEmail';

/// Oturum yokken tam sayfa giriş (G04).
class ManagerLoginPage extends StatelessWidget {
  const ManagerLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [MedColors.bg, Color(0xFFE3E8F0)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: _ManagerLoginCard(title: context.l10n.managerLogin_title, showRememberMe: true),
        ),
      ),
    );
  }
}

/// Kilitlenen oturum için yeniden giriş dialogu (G13). Dışarı tıklayarak
/// kapanmaz; başarılı girişte kendini kapatır.
Future<void> showLockedSessionDialog(BuildContext context, {required AppUser user, required AuthLogoutReason reason}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.12),
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: Consumer<AuthNotifier>(
        builder: (ctx, auth, _) {
          if (auth.isLoggedIn) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
            });
          }
          final l10n = ctx.l10n;
          final serverExpired = reason == AuthLogoutReason.serverExpired;
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: _ManagerLoginCard(
              title: serverExpired ? l10n.session_expired_title : l10n.session_timeoutTitle,
              subtitle: serverExpired ? l10n.session_expired_message : l10n.session_lockedSubtitle,
              initialEmail: user.email,
              compactLanguage: true,
              showBrand: false,
            ),
          );
        },
      ),
    ),
  );
}

class _ManagerLoginCard extends StatefulWidget {
  const _ManagerLoginCard({
    required this.title,
    this.subtitle,
    this.initialEmail,
    this.showRememberMe = false,
    this.compactLanguage = false,
    this.showBrand = true,
  });

  final String title;
  final String? subtitle;

  /// Kilitli oturumda önceki kullanıcının e-postası (değiştirilebilir;
  /// başka kullanıcı girerse açık ekran korunmaz).
  final String? initialEmail;
  final bool showRememberMe;

  /// Dil seçimi kısa kodlarla (TR · EN · FR).
  final bool compactLanguage;
  final bool showBrand;

  @override
  State<_ManagerLoginCard> createState() => _ManagerLoginCardState();
}

class _ManagerLoginCardState extends State<_ManagerLoginCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    String? remembered;
    if (widget.showRememberMe) {
      remembered = context.read<SharedPreferences>().getString(_rememberedEmailKey);
      _rememberMe = remembered != null;
    }
    _emailCtrl = TextEditingController(text: widget.initialEmail ?? remembered ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    final email = _emailCtrl.text.trim();
    if (widget.showRememberMe) {
      final prefs = context.read<SharedPreferences>();
      if (_rememberMe) {
        await prefs.setString(_rememberedEmailKey, email);
      } else {
        await prefs.remove(_rememberedEmailKey);
      }
    }
    if (!mounted) return;
    await context.read<AuthNotifier>().login(
      email: email,
      password: _passwordCtrl.text,
      onError: (msg) {
        if (mounted) setState(() => _error = msg);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLoading = context.watch<AuthNotifier>().state is AuthLoading;
    final settings = context.watch<SettingsNotifier>();
    final hasInitialEmail = (widget.initialEmail ?? '').isNotEmpty;

    return Container(
      width: 440,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.lg,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showBrand) ...[
              Align(alignment: Alignment.centerLeft, child: PharmedLogo(label: l10n.managerShell_appLabel)),
              const SizedBox(height: 16),
            ],
            Text(
              widget.title,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, height: 1.45, color: MedColors.text3),
              ),
            ],
            const SizedBox(height: 16),
            if (_error != null) ...[
              MedBanner(title: _error!, tone: MedTone.error),
              const SizedBox(height: 16),
            ],
            MedTextInputField(
              controller: _emailCtrl,
              onChanged: (_) {},
              label: l10n.auth_emailLabel,
              keyboardType: TextInputType.emailAddress,
              autoFocus: !hasInitialEmail,
              validator: Validators.cannotBlankValidator,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            MedTextInputField(
              controller: _passwordCtrl,
              onChanged: (_) {},
              label: l10n.auth_passwordLabel,
              obscureText: _obscure,
              autoFocus: hasInitialEmail,
              validator: Validators.cannotBlankValidator,
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: IconButton(
                tooltip: _obscure ? l10n.managerLogin_showPassword : l10n.managerLogin_hidePassword,
                splashRadius: 16,
                icon: Icon(_obscure ? PhosphorIcons.eye() : PhosphorIcons.eyeSlash(), size: 16, color: MedColors.text3),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            if (widget.showRememberMe) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: MedCheckboxField(
                  value: _rememberMe,
                  label: l10n.managerLogin_rememberMe,
                  onChanged: (v) => setState(() => _rememberMe = v),
                ),
              ),
            ],
            const SizedBox(height: 16),
            MedButton(
              label: l10n.auth_loginButton,
              size: MedButtonSize.lg,
              fullWidth: true,
              isLoading: isLoading,
              onPressed: isLoading ? null : _submit,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  _appVersion,
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3),
                ),
                const Spacer(),
                Text(
                  l10n.managerLogin_language,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                ),
                const SizedBox(width: 8),
                MedSegmentedButton(
                  labels: [
                    for (final lang in AppLanguage.values)
                      widget.compactLanguage ? lang.code.toUpperCase() : lang.nativeName,
                  ],
                  selectedIndex: AppLanguage.values.indexOf(settings.language),
                  onChanged: (i) => settings.setLanguage(AppLanguage.values[i]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
