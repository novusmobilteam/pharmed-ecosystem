// Hasta kaynakları: DemoPatient (kayıtlar) ve PharMed `/Patient`.
// İki uç da aynı modeli kullanır (PatientDto); mapper pharmed_data'dan gelir.

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// Liste ekranının veri kaynağı.
abstract interface class PatientSource {
  Future<Result<ApiResponse<List<Patient>>>> list({int? skip, int? take, String? search});

  /// Seçilen hastanın güncel kaydı. Kaynak tekil uç sunmuyorsa listedeki kayıt döner.
  Future<Result<Patient?>> detail(Patient patient);
}

/// `/DemoPatient` uçları (GET liste, GET {id}, POST).
class DemoPatientRemoteDataSource extends BaseRemoteDataSource {
  DemoPatientRemoteDataSource({required super.apiManager});

  static const _base = '/DemoPatient';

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

  Future<Result<PatientDto?>> createPatient(PatientDto dto) {
    return postRequest<PatientDto?>(
      path: _base,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.singleParser(PatientDto.fromJson),
      successLog: 'Demo patient created',
    );
  }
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

  Future<Result<Patient?>> create(Patient patient) async {
    final res = await _dataSource.createPatient(_mapper.toDto(patient));
    return res.when(ok: (dto) => Result.ok(_mapper.toEntityOrNull(dto)), error: Result.error);
  }
}

/// PharMed `/Patient` — salt okunur liste + aktarım (`POST /Patient`).
class PharmedPatientSource implements PatientSource {
  PharmedPatientSource(this._repository);

  final IPatientRepository _repository;

  @override
  Future<Result<ApiResponse<List<Patient>>>> list({int? skip, int? take, String? search}) =>
      _repository.getPatients(skip: skip, take: take, search: search);

  @override
  Future<Result<Patient?>> detail(Patient patient) async => Result.ok(patient);

  /// Kayıttaki hastayı PharMed'de yeni hasta olarak oluşturur. Kaynak kaydın
  /// id'si gönderilmez; PharMed kendi id'sini verir.
  Future<Result<Patient?>> transfer(Patient p) {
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
