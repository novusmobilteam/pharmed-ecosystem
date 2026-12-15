// [SWREQ-MGR-AUTH-001] [HAZ-009]
// Hareketsizlik zaman aşımı uyarısı (G13): "Oturumunuz kapanmak üzere" +
// geri sayım. "Devam Et" süreyi yeniler; "Oturumu kapat" çıkış yapar.
// Süre dolarsa AuthNotifier oturumu kilitler, dialog kendini kapatır.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../notifier/auth_notifier.dart';
import '../notifier/auth_state.dart';

/// Dialog'u açar; [AuthSessionExpiring] dışına çıkılınca kendiliğinden kapanır.
Future<void> showSessionWarningDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => const PopScope(canPop: false, child: _SessionWarningDialog()),
  );
}

/// "0:48" biçimi.
String formatSessionCountdown(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

class _SessionWarningDialog extends StatelessWidget {
  const _SessionWarningDialog();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final state = auth.state;
    if (state is! AuthSessionExpiring) {
      // Devam Et / çıkış / kilit: uyarı artık geçersiz.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    // Süre metni cümlenin içinde kalın: çeviride yeri değişebileceği için
    // yer tutucuyla bölünür.
    const marker = '\u0000';
    final parts = l10n.session_warningMessage(marker).split(marker);
    const base = TextStyle(fontFamily: MedFonts.sans, fontSize: 13, height: 1.45, color: MedColors.text2);

    return MedAlertDialog(
      icon: PhosphorIcons.clockCountdown(),
      tone: MedTone.warning,
      title: l10n.session_warningTitle,
      content: Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: parts.first),
            TextSpan(
              text: formatSessionCountdown(state.secondsRemaining),
              style: const TextStyle(fontFamily: MedFonts.mono, fontWeight: FontWeight.w600, color: MedColors.text),
            ),
            if (parts.length > 1) TextSpan(text: parts.sublist(1).join()),
          ],
        ),
      ),
      cancelLabel: l10n.managerShell_logout,
      onCancel: auth.logout,
      confirmLabel: l10n.session_timeout_continueButton,
      onConfirm: auth.extendSession,
    );
  }
}
