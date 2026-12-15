// [SWREQ-UI-AUTH-001] [HAZ-009]
// Oturum yönetimi.
// Giriş, çıkış, oturum zaman aşımı sayacı.
// Sınıf: Class B

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_manager/core/config/auth_config.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import 'auth_state.dart';

class AuthNotifier extends ChangeNotifier {
  Timer? _sessionTimer;
  Timer? _countdownTimer;
  int _countdown = 0;
  bool _hasAccessedDashboard = false;

  final AuthConfig _config;
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final RefreshSessionUseCase _refreshSessionUseCase;
  final AuthCacheDataSource _cache;
  final TokenHolder _tokenHolder;

  AuthNotifier({
    required AuthConfig config,
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required RefreshSessionUseCase refreshSessionUseCase,
    required AuthCacheDataSource cache,
    required TokenHolder tokenHolder,
  }) : _config = config,
       _loginUseCase = loginUseCase,
       _logoutUseCase = logoutUseCase,
       _refreshSessionUseCase = refreshSessionUseCase,
       _cache = cache,
       _tokenHolder = tokenHolder {
    _restoreSession();
    _tokenHolder.setOnUnauthorized(onUnauthorized);
    // [SWREQ-DATA-AUTH-005] 401 → önce refresh token ile oturumu yenile.
    _tokenHolder.setRefreshHandler(() async => (await _refreshSessionUseCase()).isSuccess);
  }

  AuthState _state = const AuthLoggedOut();
  AuthState get state => _state;

  bool get hasAccessedDashboard => _hasAccessedDashboard;
  bool get isLoggedIn => _state is AuthLoggedIn || _state is AuthSessionExpiring;

  /// Kullanıcı istemeden kapanan (zaman aşımı / sunucu) oturumun sahibi.
  /// Yeniden giriş denemesi sürerken (AuthLoading / AuthError) de korunur;
  /// başarılı girişte ya da manuel çıkışta temizlenir.
  AppUser? _lockedUser;
  AuthLogoutReason _lockReason = AuthLogoutReason.manual;
  AppUser? get lockedUser => isLoggedIn ? null : _lockedUser;
  AuthLogoutReason get lockReason => _lockReason;

  /// Hareket bildirimlerini seyreltmek için (her fare hareketinde Timer
  /// yeniden kurulmasın).
  DateTime? _lastActivityAt;
  static const _activityThrottle = Duration(seconds: 5);

  AppUser? get currentUser => switch (_state) {
    AuthLoggedIn(:final user) => user,
    AuthSessionExpiring(:final user) => user,
    _ => null,
  };

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  /// Açılışta kayıtlı oturum okunuyor (giriş sayfası bu arada çizilmez).
  bool _isRestoring = true;
  bool get isRestoring => _isRestoring;

  Future<void> _restoreSession() async {
    try {
      final token = await _cache.readToken();
      final user = await _cache.readUser();

      if (token != null && user != null) {
        _tokenHolder.setToken(token);
        _isRestoring = false;
        _setState(
          AuthLoggedIn(
            user: user,
            sessionExpiresAt: DateTime.now().add(Duration(minutes: _config.inactivityTimeoutMinutes)),
          ),
        );
        _startSessionTimer();
      }
    } finally {
      if (_isRestoring) {
        _isRestoring = false;
        notifyListeners();
      }
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required ValueChanged<String> onError,
    String? macAddress,
  }) async {
    _setState(const AuthLoading());

    final result = await _loginUseCase(LoginParams(email: email, password: password, macAddress: macAddress));

    result.when(
      ok: (authToken) {
        _tokenHolder.setToken(authToken.accessToken);
        _lockedUser = null;
        _lockReason = AuthLogoutReason.manual;
        _setState(
          AuthLoggedIn(
            user: authToken.user,
            sessionExpiresAt: DateTime.now().add(Duration(minutes: _config.inactivityTimeoutMinutes)),
          ),
        );
        _startSessionTimer();
        _markDashboardAccessed();
      },
      error: (failure) {
        // #450 — ServiceException'da sunucunun/repo'nun mesajı, diğerlerinde tipe özgü metin.
        final msg = failure is ServiceException ? failure.message : failure.userMessage;
        _setState(AuthError(message: msg));
        onError(msg);
      },
    );
  }

  Future<void> logout() async {
    _cancelTimers();
    _lockedUser = null;
    _lockReason = AuthLogoutReason.manual;
    _tokenHolder.setToken(null);
    await _cache.clear();
    _setState(const AuthLoggedOut());
  }

  /// Oturumu kullanıcı istemeden kapatır ve kilitler: token ve önbellek
  /// silinir (yeniden giriş şart), açık ekran arkada korunur.
  Future<void> _lock(AuthLogoutReason reason) async {
    final user = currentUser;
    _cancelTimers();
    _lockedUser = user;
    _lockReason = reason;
    _tokenHolder.setToken(null);
    _setState(AuthLoggedOut(reason: reason, previousUser: user));
    await _cache.clear();
  }

  /// [SWREQ-DATA-AUTH-005] 401 alındı ve refresh token ile yenileme de
  /// başarısız oldu (TokenInterceptor). Yalnızca açık bir oturum varken
  /// işlenir: eşzamanlı 401'lerin ikincisi ve sonrası no-op olur, böylece
  /// kullanıcıya tek bir "oturum sona erdi" dialog'u gösterilir.
  void onUnauthorized() {
    if (!isLoggedIn) return;

    MedLogger.warn(
      unit: LogUnit.auth,
      swreq: 'SWREQ-DATA-AUTH-005',
      message: 'Oturum sunucu tarafında sona erdi, kullanıcı çıkışa alındı',
      context: {'userId': currentUser?.id},
      event: 'auth.session_expired',
    );

    _logoutUseCase();
    _lock(AuthLogoutReason.serverExpired);
  }

  void extendSession() {
    final user = currentUser;
    if (user == null) return;

    _setState(
      AuthLoggedIn(
        user: user,
        sessionExpiresAt: DateTime.now().add(Duration(minutes: _config.inactivityTimeoutMinutes)),
      ),
    );
    _startSessionTimer();
  }

  /// Fare / klavye hareketi: hareketsizlik sayacını baştan başlatır.
  /// Uyarı açıkken ([AuthSessionExpiring]) sayılmaz — uyarı yalnızca
  /// "Devam Et" ile kapanır. En fazla 5 sn'de bir işlenir.
  void onUserActivity() {
    if (_state is! AuthLoggedIn) return;
    final now = DateTime.now();
    final last = _lastActivityAt;
    if (last != null && now.difference(last) < _activityThrottle) return;
    _lastActivityAt = now;
    _startSessionTimer();
  }

  void _startSessionTimer() {
    _cancelTimers();

    final warnDelay = Duration(minutes: _config.inactivityTimeoutMinutes) - Duration(seconds: _config.warningSeconds);

    _sessionTimer = Timer(warnDelay, _startCountdown);
  }

  void _startCountdown() {
    _countdown = _config.warningSeconds;
    final user = currentUser;
    if (user == null) return;

    _setState(AuthSessionExpiring(user: user, secondsRemaining: _countdown));

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      _countdown--;

      if (_countdown <= 0) {
        t.cancel();
        MedLogger.info(
          unit: LogUnit.auth,
          swreq: 'SWREQ-MGR-AUTH-001',
          message: 'Hareketsizlik nedeniyle oturum kilitlendi',
          context: {'userId': currentUser?.id},
          event: 'auth.inactivity_lock',
        );
        _lock(AuthLogoutReason.inactivity);
        return;
      }

      final u = currentUser;
      if (u != null) {
        _setState(AuthSessionExpiring(user: u, secondsRemaining: _countdown));
      }
    });
  }

  void _cancelTimers() {
    _sessionTimer?.cancel();
    _countdownTimer?.cancel();
    _sessionTimer = null;
    _countdownTimer = null;
  }

  void _markDashboardAccessed() {
    _hasAccessedDashboard = true;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
