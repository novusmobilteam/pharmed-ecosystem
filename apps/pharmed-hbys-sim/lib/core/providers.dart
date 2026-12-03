// Bağımlılıklar: ağ + giriş + hasta/yatış/servis/kullanıcı repository'leri.
// Riverpod yalnızca DI ve yaşam döngüsü içindir; ekran durumu ChangeNotifier'da
// tutulur (ADR 0001). Manager/client ile aynı pharmed_data sınıfları kullanılır,
// HBYS simülatörü için ayrı bir backend ucu yoktur.

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

import 'env.dart';

// ── Ağ ve giriş ───────────────────────────────────────────────────

final Provider<TokenHolder> tokenHolderProvider = Provider<TokenHolder>((ref) {
  final holder = TokenHolder();
  // [SWREQ-DATA-AUTH-005] 401 → refresh token ile oturumu yenile, isteği tekrar dene.
  holder.setRefreshHandler(() async => (await ref.read(authRepositoryProvider).refreshSession()).isSuccess);
  return holder;
});

final Provider<APIManager> apiManagerProvider = Provider<APIManager>((ref) {
  return APIManager(
    baseUrl: AppEnv.instance.baseUrl,
    tokenProvider: ref.read(tokenHolderProvider),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
  );
});

final Provider<UserRepositoryImpl> userRepositoryProvider = Provider<UserRepositoryImpl>((ref) {
  return UserRepositoryImpl(
    dataSource: UserRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: UserMapper(),
  );
});

final Provider<IAuthRepository> authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final plainDio = Dio(
    BaseOptions(
      baseUrl: AppEnv.instance.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  return AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(dio: plainDio),
    cacheDataSource: AuthCacheDataSource(boxPrefix: 'hbyssim_'),
    userReader: ref.read(userRepositoryProvider),
    tokenHolder: ref.read(tokenHolderProvider),
  );
});

// ── HBYS verisi ───────────────────────────────────────────────────

final patientRepositoryProvider = Provider<IPatientRepository>((ref) {
  return PatientRepositoryImpl(
    dataSource: PatientRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    patientMapper: PatientMapper(),
    myPatientMapper: MyPatientMapper(),
    hospitalizationMapper: HospitalizationMapper(),
    urgentPatientMapper: UrgentPatientMapper(),
  );
});

final hospitalizationRepositoryProvider = Provider<IHospitalizationRepository>((ref) {
  return HospitalizationRepositoryImpl(
    dataSource: HospitalizationRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: HospitalizationMapper(),
  );
});

final serviceRepositoryProvider = Provider<IServiceRepository>((ref) {
  return ServiceRepositoryImpl(
    dataSource: ServiceRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: ServiceMapper(),
    roomMapper: RoomMapper(),
    bedMapper: BedMapper(),
  );
});

// ── Oturum ────────────────────────────────────────────────────────

class SessionNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  void setUser(AppUser user) => state = user;

  void clear() => state = null;
}

/// Giriş yapan kullanıcı; null ise giriş ekranı gösterilir.
final sessionProvider = NotifierProvider<SessionNotifier, AppUser?>(SessionNotifier.new);

/// Oturumu kapatır: token ve oturum temizlenir.
Future<void> signOut(WidgetRef ref) async {
  await ref.read(authRepositoryProvider).logout();
  ref.read(tokenHolderProvider).setToken(null);
  ref.read(sessionProvider.notifier).clear();
}
