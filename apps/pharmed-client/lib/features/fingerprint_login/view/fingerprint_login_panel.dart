// pharmed-client/lib/features/fingerprint_login/view/fingerprint_login_panel.dart
//
// [SWREQ-FP-103] [SWREQ-FP-105]
// Giriş dialogundaki parmak izi kutusu (LoginModal.alternativeMethod, C14 durumları).
// Pencere açık olduğu sürece okuyucu dinlenir; pencere kapanınca okuma iptal edilir.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../fingerprint_enrollment/view/fingerprint_labels.dart';
import '../notifier/fingerprint_login_notifier.dart';

class FingerprintLoginPanel extends ConsumerStatefulWidget {
  const FingerprintLoginPanel({super.key, this.onLoggedIn});

  /// Parmak iziyle giriş başarılı olunca çağrılır (örn. pencereyi kapatmak için).
  final VoidCallback? onLoggedIn;

  @override
  ConsumerState<FingerprintLoginPanel> createState() => _FingerprintLoginPanelState();
}

class _FingerprintLoginPanelState extends ConsumerState<FingerprintLoginPanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(fingerprintLoginNotifierProvider).start();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(fingerprintLoginNotifierProvider.select((n) => n.status), (prev, next) {
      if (next == FingerprintLoginStatus.success && prev != next) widget.onLoggedIn?.call();
    });

    final n = ref.watch(fingerprintLoginNotifierProvider);
    final l = context.l10n;

    // C14 durum metinleri: başlık + açıklama + ton.
    final (String title, String subtitle, MedTone? tone) = switch (n.status) {
      FingerprintLoginStatus.opening => (l.fingerprint_tile_openingTitle, l.fingerprint_tile_openingHint, null),
      FingerprintLoginStatus.unavailable => (
        l.fingerprint_tile_unavailableTitle,
        n.scannerFailure?.label(context) ?? l.fingerprint_tile_unavailableHint,
        MedTone.error,
      ),
      FingerprintLoginStatus.waitingLift => (
        l.fingerprint_enroll_liftFinger,
        l.fingerprint_tile_liftHint,
        MedTone.warning,
      ),
      FingerprintLoginStatus.listening => (l.fingerprint_tile_listeningTitle, l.fingerprint_tile_listeningHint, null),
      FingerprintLoginStatus.checking => (l.fingerprint_tile_checkingTitle, l.fingerprint_tile_checkingHint, null),
      FingerprintLoginStatus.cooldown => (
        l.fingerprint_tile_cooldownTitle,
        l.fingerprint_tile_cooldownHint(n.cooldownSecondsLeft.toString()),
        MedTone.error,
      ),
      FingerprintLoginStatus.idle => (l.fingerprint_tile_idleTitle, l.fingerprint_tile_idleHint, null),
      FingerprintLoginStatus.success => (l.fingerprint_login_success, l.fingerprint_tile_successHint, MedTone.success),
    };

    // Son okuma/sunucu hatası açıklamanın yerine geçer (ör. eşleşme yok).
    final detail = switch (n.status) {
      FingerprintLoginStatus.checking || FingerprintLoginStatus.success => subtitle,
      FingerprintLoginStatus.listening => n.message ?? n.lastCaptureFailure?.label(context) ?? subtitle,
      _ => n.message ?? subtitle,
    };

    final canRetry = n.status == FingerprintLoginStatus.unavailable || n.status == FingerprintLoginStatus.idle;
    final busy = n.status == FingerprintLoginStatus.opening || n.status == FingerprintLoginStatus.checking;
    final iconColor = tone == null ? MedColors.blueText : MedSemanticColors.of(tone).foreground;

    return LoginMethodTile(
      icon: Icons.fingerprint,
      title: title,
      subtitle: detail,
      tone: tone,
      onTap: canRetry ? n.retry : null,
      leading: busy
          ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
          : n.status == FingerprintLoginStatus.cooldown
          ? Text(
              '${n.cooldownSecondsLeft}',
              style: TextStyle(fontFamily: MedFonts.mono, fontSize: 20, fontWeight: FontWeight.w600, color: iconColor),
            )
          : _PulsingIcon(color: iconColor, pulse: n.status == FingerprintLoginStatus.listening),
      trailing: canRetry
          ? MedButton(
              label: n.status == FingerprintLoginStatus.idle
                  ? l.fingerprint_login_resumeButton
                  : l.fingerprint_enroll_scannerRetryButton,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
              onPressed: n.retry,
            )
          : null,
    );
  }
}

/// Dinleme sırasında hafifçe nefes alan parmak izi simgesi.
class _PulsingIcon extends StatefulWidget {
  const _PulsingIcon({required this.color, required this.pulse});
  final Color color;
  final bool pulse;

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _PulsingIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulse != widget.pulse) _sync();
  }

  void _sync() {
    if (widget.pulse) {
      _c.repeat(reverse: true);
    } else {
      _c
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_c),
      child: Icon(Icons.fingerprint, size: 28, color: widget.color),
    );
  }
}
