// [SWREQ-DATA-AUTH-005] [HAZ-009]
// Sunucu tarafında sona eren oturum bildirimi.
// 401 alınıp refresh token ile yenileme de başarısız olduğunda
// (aynı hesapla başka yerden giriş, refresh token süresi dolması) gösterilir;
// tek aksiyonu kullanıcıyı giriş modalına yönlendirmektir.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Dialog'u açar. Dışarı tıklayarak kapatılamaz; "Giriş Yap" dialog'u
/// kapatıp [onLogin]'i çağırır.
Future<void> showSessionExpiredDialog(BuildContext context, {required VoidCallback onLogin}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: _SessionExpiredDialog(
        onLogin: () {
          Navigator.of(dialogContext).pop();
          onLogin();
        },
      ),
    ),
  );
}

class _SessionExpiredDialog extends StatelessWidget {
  const _SessionExpiredDialog({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(minWidth: 320, maxWidth: 460),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: MedRadius.xl2All,
          border: Border.all(color: MedColors.border),
          boxShadow: MedShadows.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(color: MedColors.amberLight, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(PhosphorIcons.clockCountdown(), color: MedColors.amberText, size: 28),
            ),
            const SizedBox(height: 20),
            Text(l10n.session_expired_title, textAlign: TextAlign.center, style: MedTextStyles.titleMd()),
            const SizedBox(height: 8),
            Text(
              l10n.session_expired_message,
              textAlign: TextAlign.center,
              style: MedTextStyles.bodySm(color: MedColors.text2),
            ),
            const SizedBox(height: 24),
            MedButton(
              label: l10n.auth_loginButton,
              prefixIcon: Icon(PhosphorIcons.signIn(), size: 16),
              fullWidth: true,
              onPressed: onLogin,
            ),
          ],
        ),
      ),
    );
  }
}
