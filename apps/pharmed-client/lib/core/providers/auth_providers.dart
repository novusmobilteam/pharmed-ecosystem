// [SWREQ-UI-AUTH-001]
// Auth katmanı provider'ları.
// Sınıf: Class B

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/flavor/app_flavor.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import '../flavor/auth_config.dart';
import 'providers.dart';

// ── Config ────────────────────────────────────────────────────────

final authConfigProvider = Provider<AuthConfig>((ref) {
  return AuthConfig(inactivityTimeoutMinutes: 10, warningSeconds: 60);
});

// ── Plain Dio — login endpoint'i token gerektirmez ────────────────

final plainDioProvider = Provider<Dio>((ref) {
  final config = FlavorConfig.instance;
  return Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: Duration(milliseconds: config.connectTimeoutMs),
      receiveTimeout: Duration(milliseconds: config.receiveTimeoutMs),
      headers: {'Content-Type': 'application/json'},
    ),
  )
  // [SWREQ-NET-006] Login / yaka kartı / parmak izi / token yenileme istekleri de
  // loglanır (#452); parola, token, kart değeri ve parmak izi şablonu maskelenir.
  ..interceptors.add(NetworkLogInterceptor());
});

// ── Auth datasource'ları ──────────────────────────────────────────

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(dio: ref.read(plainDioProvider));
});

final Provider<IAuthRepository> authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.read(authRemoteDataSourceProvider),
    cacheDataSource: ref.read(authCacheProvider),
    userReader: ref.read(userRepositoryProvider),
    tokenHolder: ref.read(tokenHolderProvider),
  );
});

final userMapperProvider = Provider<UserMapper>((ref) {
  return const UserMapper();
});

// ── Use case'ler ──────────────────────────────────────────────────

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.read(authRepositoryProvider));
});

final loginWithBadgeUseCaseProvider = Provider<LoginWithBadgeUseCase>((ref) {
  return LoginWithBadgeUseCase(ref.read(authRepositoryProvider));
});

/// [SWREQ-FP-103] FingerprintApi.isAvailable = false iken sunucuya gitmeden "servis hazır değil" döner.
final loginWithFingerprintUseCaseProvider = Provider<LoginWithFingerprintUseCase>((ref) {
  return LoginWithFingerprintUseCase(ref.read(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.read(authRepositoryProvider));
});

/// [SWREQ-CORE-AUTH-005] TokenHolder'ın refresh handler'ı (network_providers).
final Provider<RefreshSessionUseCase> refreshSessionUseCaseProvider = Provider<RefreshSessionUseCase>((ref) {
  return RefreshSessionUseCase(ref.read(authRepositoryProvider));
});
