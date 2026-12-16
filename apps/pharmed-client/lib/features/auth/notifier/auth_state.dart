import 'package:pharmed_core/pharmed_core.dart';

sealed class AuthState {
  const AuthState();
}

/// Kullanıcı giriş yapmamış veya oturum düşmüş.
final class AuthLoggedOut extends AuthState {
  /// `true` ise router LoginScreen yerine bekleme ekranını (ScreenSaverScreen)
  /// gösterir; ekrana dokunmak giriş dialogunu açar. Manuel çıkış, inactivity
  /// timeout ve 401 (`onUnauthorized`) sonrası `true`. Uygulama ilk
  /// açıldığında `false` (giriş ekranı).
  const AuthLoggedOut({this.showScreenSaver = false});

  final bool showScreenSaver;
}

/// Giriş işlemi devam ediyor.
final class AuthLoading extends AuthState {
  /// Giriş bekleme ekranındaki dialogdan yapılıyorsa `true` — router bu
  /// sürede bekleme ekranını korur.
  const AuthLoading({this.showScreenSaver = false});

  final bool showScreenSaver;
}

/// Giriş başarılı, oturum aktif.
final class AuthLoggedIn extends AuthState {
  const AuthLoggedIn({required this.user});

  final AppUser user;
}

/// Login endpoint hatası — ekranda mesaj gösterilir.
final class AuthError extends AuthState {
  const AuthError({required this.message, this.showScreenSaver = false});

  final String message;
  final bool showScreenSaver;
}
