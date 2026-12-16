import 'package:pharmed_core/pharmed_core.dart';

sealed class AuthState {
  const AuthState();
}

/// Kullanıcı giriş yapmamış veya oturum düşmüş (çıkış, zaman aşımı, 401).
/// Router bu durumda — uygulamanın ilk açılışı dahil — bekleme ekranını
/// (ScreenSaverScreen) gösterir; ekrana dokunmak giriş dialogunu açar.
final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

/// Giriş işlemi devam ediyor (bekleme ekranı + giriş dialogu korunur).
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Giriş başarılı, oturum aktif.
final class AuthLoggedIn extends AuthState {
  const AuthLoggedIn({required this.user});

  final AppUser user;
}

/// Login endpoint hatası — giriş dialogunda mesaj gösterilir.
final class AuthError extends AuthState {
  const AuthError({required this.message});

  final String message;
}
