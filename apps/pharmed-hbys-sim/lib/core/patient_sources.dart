// Hasta kaynakları: DemoPatient (kayıtlar) ve PharMed `/Patient`.
// İki uç da aynı modeli kullanır (PatientDto); mapper pharmed_data'dan gelir.

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

import 'demo_endpoints.dart';

/// Liste ekranının veri kaynağı.
abstract interface class PatientSource {
  Future<Result<ApiResponse<List<Patient>>>> list({int? skip, int? take, String? search});

  /// Seçilen hastanın güncel kaydı. Kaynak tekil uç sunmuyorsa listedeki kayıt döner.
  Future<Result<Patient?>> detail(Patient patient);

  /// Aynı TC kimlik numaralı kayıtlar (tam eşleşme).
  Future<Result<List<Patient>>> findByTcNo(String tcNo);
}

/// `GET <path>?filter=["tcNo","=",…]`; yanıt istemcide de tam eşleşmeye süzülür.
Future<Result<ApiResponse<List<PatientDto>>?>> _fetchByTcNo(BaseRemoteDataSource ds, String path, String tcNo) {
  return ds.fetchRequest(
    path: path,
    skip: 0,
    take: 20,
    searchQuery: tcNo,
    searchFields: ['tcNo'],
    searchOperator: '=',
    envelope: ResponseEnvelope.raw,
    parser: BaseRemoteDataSource.apiResponseListParser(PatientDto.fromJson),
    successLog: 'Patient lookup by TC',
    emptyLog: 'No patient with TC',
  );
}

List<Patient> _exactTc(List<PatientDto>? dtos, String tcNo, PatientMapper mapper) {
  final t = tcNo.trim();
  return mapper.toEntityList((dtos ?? const []).where((d) => d.tcNo?.trim() == t).toList());
}

/// `/DemoPatient` uçları (GET liste, GET {id}, POST).
class DemoPatientRemoteDataSource extends BaseRemoteDataSource {
  DemoPatientRemoteDataSource({required super.apiManager});

  static const _base = DemoEndpoints.patient;

  @override
  String get logSwreq => 'SWREQ-DATA-DEMOPATIENT-001';

  @override
  String get logUnit => 'SW-UNIT-DEMOPATIENT';

  Future<Result<ApiResponse<List<PatientDto>>?>> getPatients({int? skip, int? take, String? search}) {
    return fetchRequest(
      path: _base,
      skip: skip,
      take: take,
      searchQuery: search,
      searchFields: ['name'],
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PatientDto.fromJson),
      successLog: 'Demo patients fetched',
      emptyLog: 'No demo patients',
    );
  }

  Future<Result<PatientDto?>> getPatient(int id) {
    return fetchRequest(
      path: '$_base/$id',
      parser: BaseRemoteDataSource.singleParser(PatientDto.fromJson),
      successLog: 'Demo patient fetched',
      emptyLog: 'Demo patient not found',
    );
  }

  Future<Result<ApiResponse<List<PatientDto>>?>> findByTcNo(String tcNo) => _fetchByTcNo(this, _base, tcNo);

  Future<Result<PatientDto?>> createPatient(PatientDto dto) {
    return postRequest<PatientDto?>(
      path: _base,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.singleParser(PatientDto.fromJson),
      successLog: 'Demo patient created',
    );
  }

  Future<Result<void>> updatePatient(PatientDto dto) {
    return putRequest<void>(
      path: '$_base/${dto.id}',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Demo patient updated',
    );
  }

  /// Backend kaydı silinmiş olarak işaretler.
  Future<Result<void>> deletePatient(int id) {
    return deleteRequest<void>(
      path: '$_base/$id',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Demo patient deleted',
    );
  }
}

/// PharMed `/Patient` için TC araması (pharmed_data'daki datasource yalnızca isimle arar).
class PharmedPatientLookupDataSource extends BaseRemoteDataSource {
  PharmedPatientLookupDataSource({required super.apiManager});

  @override
  String get logSwreq => 'SWREQ-DATA-PATIENT-001';

  @override
  String get logUnit => 'SW-UNIT-PATIENT';

  Future<Result<ApiResponse<List<PatientDto>>?>> findByTcNo(String tcNo) => _fetchByTcNo(this, '/Patient', tcNo);
}

class DemoPatientRepository implements PatientSource {
  DemoPatientRepository(this._dataSource);

  final DemoPatientRemoteDataSource _dataSource;
  final _mapper = PatientMapper();

  @override
  Future<Result<ApiResponse<List<Patient>>>> list({int? skip, int? take, String? search}) async {
    final res = await _dataSource.getPatients(skip: skip, take: take, search: search);
    return res.when(
      ok: (r) => Result.ok(
        ApiResponse<List<Patient>>(
          data: r?.data != null ? _mapper.toEntityList(r!.data!) : const [],
          totalCount: r?.totalCount,
        ),
      ),
      error: Result.error,
    );
  }

  @override
  Future<Result<Patient?>> detail(Patient patient) async {
    if (patient.id == null) return Result.ok(patient);
    final res = await _dataSource.getPatient(patient.id!);
    return res.when(ok: (dto) => Result.ok(_mapper.toEntityOrNull(dto) ?? patient), error: Result.error);
  }

  @override
  Future<Result<List<Patient>>> findByTcNo(String tcNo) async {
    final res = await _dataSource.findByTcNo(tcNo);
    return res.when(ok: (r) => Result.ok(_exactTc(r?.data, tcNo, _mapper)), error: Result.error);
  }

  /// Aynı TC'li başka kayıt varsa kaydetmez ([ValidationException]).
  Future<Result<Patient?>> create(Patient patient) async {
    final dup = await _duplicateMessage(patient);
    if (dup != null) return Result.error(ValidationException(message: dup, field: 'tcNo'));
    final res = await _dataSource.createPatient(_mapper.toDto(patient));
    return res.when(ok: (dto) => Result.ok(_mapper.toEntityOrNull(dto)), error: Result.error);
  }

  /// `PUT /DemoPatient/{id}`; aynı TC'li başka kayıt varsa kaydetmez. Güncel kaydı döndürür.
  Future<Result<Patient?>> update(Patient patient) async {
    final dup = await _duplicateMessage(patient);
    if (dup != null) return Result.error(ValidationException(message: dup, field: 'tcNo'));
    final res = await _dataSource.updatePatient(_mapper.toDto(patient));
    return res.when(ok: (_) => Result.ok(patient), error: Result.error);
  }

  Future<Result<void>> delete(Patient patient) async {
    if (patient.id == null) return const Result.ok(null);
    return _dataSource.deletePatient(patient.id!);
  }

  /// Aynı TC'li başka bir kayıt (kendisi hariç) varsa kullanıcı mesajı; yoksa null.
  /// Arama başarısız olursa kayda engel olmaz (backend son sözü söyler).
  Future<String?> _duplicateMessage(Patient patient) async {
    final tc = patient.tcNo?.trim();
    if (tc == null || tc.isEmpty) return null;
    final res = await findByTcNo(tc);
    final others = (res.data ?? const <Patient>[]).where((p) => p.id != patient.id).toList();
    if (others.isEmpty) return null;
    final o = others.first;
    return 'Bu TC kimlik numarasıyla kayıt zaten var: ${o.fullName} (Kayıt Id ${o.id ?? '-'}).';
  }
}

/// PharMed `/Patient` — salt okunur liste + aktarım (`POST /Patient`).
class PharmedPatientSource implements PatientSource {
  PharmedPatientSource(this._repository, this._lookup);

  final IPatientRepository _repository;
  final PharmedPatientLookupDataSource _lookup;
  final _mapper = PatientMapper();

  @override
  Future<Result<ApiResponse<List<Patient>>>> list({int? skip, int? take, String? search}) =>
      _repository.getPatients(skip: skip, take: take, search: search);

  @override
  Future<Result<Patient?>> detail(Patient patient) async => Result.ok(patient);

  @override
  Future<Result<List<Patient>>> findByTcNo(String tcNo) async {
    final res = await _lookup.findByTcNo(tcNo);
    return res.when(ok: (r) => Result.ok(_exactTc(r?.data, tcNo, _mapper)), error: Result.error);
  }

  /// Kayıttaki hastayı PharMed'de yeni hasta olarak oluşturur. Kaynak kaydın
  /// id'si gönderilmez; PharMed kendi id'sini verir. Aktarımdan hemen önce TC
  /// tekrar kontrol edilir: PharMed'de aynı TC varsa ya da kontrol yapılamazsa
  /// aktarılmaz.
  Future<Result<Patient?>> transfer(Patient p) async {
    final tc = p.tcNo?.trim();
    if (tc == null || tc.isEmpty) {
      return Result.error(ValidationException(message: 'TC kimlik numarası olmayan kayıt aktarılamaz.', field: 'tcNo'));
    }
    final check = await findByTcNo(tc);
    final checkError = check.when<AppException?>(ok: (_) => null, error: (e) => e);
    if (checkError != null) return Result.error(checkError);
    final existing = check.data ?? const <Patient>[];
    if (existing.isNotEmpty) {
      final e = existing.first;
      return Result.error(
        ValidationException(
          message: 'PharMed\'de bu TC ile hasta zaten var: ${e.fullName} (PharMed Id ${e.id ?? '-'}).',
          field: 'tcNo',
        ),
      );
    }
    return _repository.createPatient(
      Patient(
        tcNo: p.tcNo,
        weight: p.weight,
        name: p.name,
        surname: p.surname,
        birthDate: p.birthDate,
        gender: p.gender,
        motherName: p.motherName,
        fatherName: p.fatherName,
        phone: p.phone,
        address: p.address,
        description: p.description,
        protocolNo: p.protocolNo,
      ),
    );
  }
}
