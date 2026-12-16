// [SWREQ-CLI-AUTH-001] [IEC 62304 §5.5]
// Oturum kapalıyken (bekleme ekranı, dashboard) açılan giriş dialogu:
// e-posta/şifre, yönetici kartı ve parmak izi. Başarılı girişte kapanır;
// yönlendirme auth durumuna göre router'da yapılır.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../fingerprint_login/fingerprint_login.dart';
import '../../settings/notifier/settings_notifier.dart';
import '../notifier/auth_notifier.dart';
import '../notifier/auth_state.dart';

bool _isOpen = false;

/// Giriş dialogunu açar. Ardışık hızlı dokunuşlarda ikinci bir dialog açılmaz.
Future<void> showLoginDialog(BuildContext context) async {
  if (_isOpen) return;
  _isOpen = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final isLoading = ref.watch(authNotifierProvider) is AuthLoading;

          void closeIfLoggedIn() {
            if (ref.read(authNotifierProvider) is AuthLoggedIn && ctx.mounted) Navigator.of(ctx).pop();
          }

          return LoginModal(
            isLoading: isLoading,
            onLogin: (username, password, onError) async {
              await ref.read(authNotifierProvider.notifier).login(email: username, password: password, onError: onError);
              closeIfLoggedIn();
            },
            onLoginWithBadge: (cardData, onError) async {
              await ref.read(authNotifierProvider.notifier).loginWithBadge(cardData: cardData, onError: onError);
              closeIfLoggedIn();
            },
            currentLanguage: ref.watch(settingsNotifierProvider.select((s) => s.language)),
            onLanguageChanged: (lang) => ref.read(settingsNotifierProvider.notifier).setLanguage(lang),
            // [SWREQ-FP-103]
            alternativeMethod: FingerprintLoginPanel(
              onLoggedIn: () {
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          );
        },
      ),
    );
  } finally {
    _isOpen = false;
  }
}
