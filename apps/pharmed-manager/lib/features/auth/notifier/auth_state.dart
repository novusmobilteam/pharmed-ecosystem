import 'package:pharmed_core/pharmed_core.dart';

sealed class AuthState {
  const AuthState();
}

/// Oturumun neden kapandığı.
enum AuthLogoutReason {
  /// Kullanıcı "Oturumu kapat" dedi ya da hiç giriş yapılmadı.
  manual,

  /// [HAZ-009] Hareketsizlik zaman aşımı (uyarıda "Devam Et" denmedi).
  inactivity,

  /// [SWREQ-DATA-AUTH-005] 401 + başarısız refresh: sunucu tarafında sona erdi
  /// (aynı hesapla başka yerden giriş, refresh token süresi doldu).
  serverExpired,
}

/// Kullanıcı giriş yapmamış veya oturum düşmüş.
final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut({this.reason = AuthLogoutReason.manual, this.previousUser});

  final AuthLogoutReason reason;

  /// Kilitlenen oturumun kullanıcısı (manuel çıkışta null).
  final AppUser? previousUser;

  bool get sessionExpired => reason == AuthLogoutReason.serverExpired;

  /// Oturum kullanıcı istemeden kapandı: açık ekran arkada korunur, üstünde
  /// yeniden giriş dialogu açılır (G13).
  bool get isLocked => reason != AuthLogoutReason.manual && previousUser != null;
}

/// Giriş işlemi devam ediyor.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Giriş başarılı, oturum aktif.
final class AuthLoggedIn extends AuthState {
  const AuthLoggedIn({required this.user, required this.sessionExpiresAt});

  final AppUser user;
  final DateTime sessionExpiresAt;
}

/// [HAZ-009] Oturum süresi bitiyor — kullanıcı uyarılmalı
final class AuthSessionExpiring extends AuthState {
  const AuthSessionExpiring({required this.user, required this.secondsRemaining});
  final AppUser user;
  final int secondsRemaining;
}

/// Login endpoint hatası — ekranda mesaj gösterilir.
final class AuthError extends AuthState {
  const AuthError({required this.message});

  final String message;
}
