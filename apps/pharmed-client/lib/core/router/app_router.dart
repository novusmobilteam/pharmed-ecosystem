// [SWREQ-CORE-004] [IEC 62304 §5.5]
// Uygulama giriş yönlendirici.
// Önce auth kontrolü, ardından setup kontrolü yapılır.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../features/auth/auth.dart';
import '../../features/screen_saver/screen_saver.dart';
import '../../features/service_selection/notifier/active_service_gate.dart';
import '../setup/app_setup_notifier.dart';
import '../../features/setup_wizard/view/setup_wizard_screen.dart';

class AppRouter extends ConsumerWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final setupState = ref.watch(appSetupStatusProvider);

    return switch ((authState, setupState)) {
      // Oturum açık — geri sayım sırasında da bu dal çalışır (countdown
      // AuthState'te değil), ağaç yapısı sabit kalır.
      (AuthLoggedIn(), AsyncData(value: true)) => const ActiveServiceGate(),
      (AuthLoggedIn(), AsyncData(value: false)) => const SetupWizardScreen(),
      (AuthLoggedIn(), AsyncError()) => const SetupWizardScreen(),
      (AuthLoggedIn(), _) => const Scaffold(body: Center(child: MedLoadingIndicator())),

      // [SWREQ-CLI-AUTH-005] Çıkış / timeout / 401 sonrası bekleme ekranı;
      // oradan yapılan giriş denemesi (yükleniyor/hata) boyunca korunur.
      (AuthLoggedOut(showScreenSaver: true), _) ||
      (AuthLoading(showScreenSaver: true), _) ||
      (AuthError(showScreenSaver: true), _) => const ScreenSaverScreen(),

      // Diğer her durum → login
      _ => const LoginScreen(),
    };
  }
}
