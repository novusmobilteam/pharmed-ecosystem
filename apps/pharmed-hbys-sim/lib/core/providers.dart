// Bağımlılıklar: ağ + giriş + hasta kaynakları (DemoPatient ve PharMed /Patient).
// Riverpod yalnızca DI ve yaşam döngüsü içindir; ekran durumu ChangeNotifier'da
// tutulur (ADR 0001).

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

import 'clinical_sources.dart';
import 'env.dart';
import 'patient_sources.dart';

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

// ── Hasta kaynakları ──────────────────────────────────────────────

/// Kayıtlar: `/DemoPatient`.
final demoPatientRepositoryProvider = Provider<DemoPatientRepository>((ref) {
  return DemoPatientRepository(DemoPatientRemoteDataSource(apiManager: ref.read(apiManagerProvider)));
});

/// PharMed hastaları: `/Patient` (liste + aktarım).
final pharmedPatientSourceProvider = Provider<PharmedPatientSource>((ref) {
  final api = ref.read(apiManagerProvider);
  return PharmedPatientSource(
    PatientRepositoryImpl(
      dataSource: PatientRemoteDataSource(apiManager: api),
      patientMapper: PatientMapper(),
      myPatientMapper: MyPatientMapper(),
      hospitalizationMapper: HospitalizationMapper(),
      urgentPatientMapper: UrgentPatientMapper(),
    ),
    PharmedPatientLookupDataSource(apiManager: api),
  );
});

// ── PharMed tanımları (servis/oda/yatak, ilaç) ────────────────────

final serviceRepositoryProvider = Provider<IServiceRepository>((ref) {
  return ServiceRepositoryImpl(
    dataSource: ServiceRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: ServiceMapper(),
    roomMapper: RoomMapper(),
    bedMapper: BedMapper(),
  );
});

final medicineRepositoryProvider = Provider<IMedicineRepository>((ref) {
  return MedicineRepositoryImpl(
    dataSource: MedicineRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: MedicineMapper(),
    drugMapper: DrugMapper(),
    mcMapper: MedicalConsumableMapper(),
  );
});

// ── Yatış + reçete ────────────────────────────────────────────────

/// Simülatör tarafı yatış/reçete (demo uçlar).
final demoClinicalRepositoryProvider = Provider<DemoClinicalRepository>((ref) {
  return DemoClinicalRepository(
    DemoClinicalRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    ref.read(medicineResolverProvider),
  );
});

/// İlaç id → ilaç (oturum boyunca önbellekte).
final medicineResolverProvider = Provider<MedicineResolver>((ref) {
  ref.watch(sessionProvider);
  return MedicineResolver(ref.read(medicineRepositoryProvider));
});

final pharmedPrescriptionRepositoryProvider = Provider<IPrescriptionRepository>((ref) {
  return PrescriptionRepositoryImpl(
    dataSource: PrescriptionRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    prescriptionMapper: PrescriptionMapper(),
    prescriptionItemMapper: PrescriptionItemMapper(),
    prescriptionItemMovementMapper: PrescriptionItemMovementMapper(),
  );
});

final pharmedClinicalLookupProvider = Provider<PharmedClinicalLookupDataSource>((ref) {
  return PharmedClinicalLookupDataSource(apiManager: ref.read(apiManagerProvider));
});

/// PharMed'deki yatış / reçete / kalemler (PharMed hastaları sekmesi).
final pharmedClinicalRepositoryProvider = Provider<PharmedClinicalRepository>((ref) {
  return PharmedClinicalRepository(
    lookup: ref.read(pharmedClinicalLookupProvider),
    prescriptions: ref.read(pharmedPrescriptionRepositoryProvider),
    medicines: ref.read(medicineResolverProvider),
  );
});

/// Servis/doktor adları (oturum boyunca önbellekte).
final referenceNamesProvider = Provider<ReferenceNames>((ref) {
  ref.watch(sessionProvider);
  return ReferenceNames(services: ref.read(serviceRepositoryProvider), users: ref.read(userRepositoryProvider));
});

/// PharMed yatış servisi (`/Patient/hospitalization`): aktarım ve PharMed
/// sekmesindeki yatış düzenleme.
final pharmedHospitalizationRepositoryProvider = Provider<IHospitalizationRepository>((ref) {
  return HospitalizationRepositoryImpl(
    dataSource: HospitalizationRemoteDataSource(apiManager: ref.read(apiManagerProvider)),
    mapper: HospitalizationMapper(),
  );
});

/// PharMed'de yapılan yatış değişikliğini simülatördeki kayda yansıtır.
final demoMirrorProvider = Provider<DemoMirrorService>((ref) {
  return DemoMirrorService(
    patients: ref.read(demoPatientRepositoryProvider),
    clinical: ref.read(demoClinicalRepositoryProvider),
  );
});

/// PharMed'e hasta / yatış / reçete aktarımı.
final pharmedTransferProvider = Provider<PharmedTransferService>((ref) {
  return PharmedTransferService(
    patients: ref.read(pharmedPatientSourceProvider),
    hospitalizations: ref.read(pharmedHospitalizationRepositoryProvider),
    prescriptions: ref.read(pharmedPrescriptionRepositoryProvider),
    lookup: ref.read(pharmedClinicalLookupProvider),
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
