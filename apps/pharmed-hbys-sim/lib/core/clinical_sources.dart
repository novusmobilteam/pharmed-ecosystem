// Demo yatış + reçete (simülatör tarafı) ve PharMed'e aktarım.
//
// Normal PharMed akışıyla aynı: reçete bir yatışa bağlıdır; önce reçete başlığı
// (`patientHospitalizationId`), sonra kalemler (bulk) kaydedilir. Adet bazlı
// kalemler CreatePrescriptionUseCase'teki kuralla kopyalara bölünür.

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

import '../l10n/l10n.dart';
import 'demo_endpoints.dart';
import 'patient_sources.dart';

// ── Ortak ───────────────────────────────────────────────────────────

/// Yatış listeleri servis/doktor/oda/yatağı yalnızca id olarak döndürebiliyor.
/// HospitalizationMapper.toEntity `doctorId`'yi taşımaz, toDto da id'leri iç içe
/// nesnelerden okur; boş kalmasınlar diye id'lerden nesne tamamlanır.
/// Simülatördeki yatış ile PharMed'deki karşılığının yeri (servis / oda / yatak)
/// ya da doktoru farklı mı? Fark varsa kartta "PharMed'e aktar" önerilir.
bool hospitalizationPlacementDiffers(Hospitalization demo, Hospitalization pharmed) {
  return (demo.physicalService?.id ?? demo.physicalServiceId) !=
          (pharmed.physicalService?.id ?? pharmed.physicalServiceId) ||
      (demo.inpatientService?.id ?? demo.inpatientServiceId) !=
          (pharmed.inpatientService?.id ?? pharmed.inpatientServiceId) ||
      (demo.roomId ?? demo.room?.id) != (pharmed.roomId ?? pharmed.room?.id) ||
      (demo.bedId ?? demo.bed?.id) != (pharmed.bedId ?? pharmed.bed?.id) ||
      demo.doctor?.id != pharmed.doctor?.id;
}

Hospitalization hospitalizationWithIds(HospitalizationDto d, HospitalizationMapper mapper) {
  final h = mapper.toEntity(d);
  return h.copyWith(
    patient: h.patient ?? (d.patientId != null ? Patient(id: d.patientId) : null),
    physicalService: h.physicalService ?? (d.physicalServiceId != null ? HospitalService(id: d.physicalServiceId) : null),
    inpatientService: h.inpatientService ?? (d.inpatientServiceId != null ? HospitalService(id: d.inpatientServiceId) : null),
    doctor: h.doctor ?? (d.doctorId != null ? User(id: d.doctorId) : null),
    room: h.room ?? (d.roomId != null ? Room(id: d.roomId) : null),
    bed: h.bed ?? (d.bedId != null ? Bed(id: d.bedId) : null),
  );
}

/// Kalemlerde ilaç nesnesi yoksa id'den çözer ve backend miktarını reçete
/// birimine çevirir (PrescriptionItemMapper ilaç varken bunu kendisi yapar).
/// Aktarımda ilaç nesnesi gönderildiği için toDto miktarı geri çevirir.
class MedicineResolver {
  MedicineResolver(this._repository);

  final IMedicineRepository _repository;
  final Map<int, Drug?> _cache = {};

  Future<List<PrescriptionItem>> resolve(List<PrescriptionItem> rows) async {
    final out = <PrescriptionItem>[];
    for (final r in rows) {
      final id = r.medicineId;
      if (r.medicine != null || id == null) {
        out.add(r);
        continue;
      }
      if (!_cache.containsKey(id)) {
        final rd = await _repository.getDrug(id);
        _cache[id] = rd.when(ok: (d) => d, error: (_) => null);
      }
      final drug = _cache[id];
      out.add(
        drug == null
            ? r
            : r.copyWith(medicine: drug, dosePiece: r.dosePiece == null ? null : drug.prescriptionUnitsOf(r.dosePiece)),
      );
    }
    return out;
  }
}

// ── Demo tarafı ─────────────────────────────────────────────────────

class DemoClinicalRemoteDataSource extends BaseRemoteDataSource {
  DemoClinicalRemoteDataSource({required super.apiManager});

  @override
  String get logSwreq => 'SWREQ-DATA-DEMOCLINICAL-001';

  @override
  String get logUnit => 'SW-UNIT-DEMOCLINICAL';

  Future<Result<ApiResponse<List<HospitalizationDto>>?>> getHospitalizations(int patientId) {
    return fetchRequest(
      path: DemoEndpoints.hospitalization,
      skip: 0,
      take: 200,
      query: {DemoEndpoints.hospitalizationPatientIdParam: patientId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(HospitalizationDto.fromJson),
      successLog: 'Demo hospitalizations fetched',
      emptyLog: 'No demo hospitalizations',
    );
  }

  Future<Result<void>> createHospitalization(HospitalizationDto dto) {
    return postRequest<void>(
      path: DemoEndpoints.hospitalization,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Demo hospitalization created',
    );
  }

  /// Servis / oda / yatak / doktor değişikliği (`PUT /DemoPatientHospitalization/{id}`).
  Future<Result<void>> updateHospitalization(HospitalizationDto dto) {
    if (dto.id == null) {
      return Future.value(Result.error(CustomException(message: simL10n().admissionEdit_noIdError)));
    }
    return putRequest(
      path: '${DemoEndpoints.hospitalization}/${dto.id}',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Demo hospitalization updated',
    );
  }

  Future<Result<ApiResponse<List<PrescriptionDto>>?>> getPrescriptions(int hospitalizationId) {
    return fetchRequest(
      path: DemoEndpoints.prescription,
      skip: 0,
      take: 200,
      query: {DemoEndpoints.prescriptionHospitalizationIdParam: hospitalizationId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionDto.fromJson),
      successLog: 'Demo prescriptions fetched',
      emptyLog: 'No demo prescriptions',
    );
  }

  Future<Result<PrescriptionDto?>> createPrescription(PrescriptionDto dto) {
    return postRequest<PrescriptionDto?>(
      path: DemoEndpoints.prescription,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.singleParser(PrescriptionDto.fromJson),
      successLog: 'Demo prescription created',
      envelope: ResponseEnvelope.apiResponse,
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getItems(int prescriptionId) {
    return fetchRequest(
      path: DemoEndpoints.prescriptionDetail,
      skip: 0,
      take: 500,
      query: {DemoEndpoints.prescriptionDetailPrescriptionIdParam: prescriptionId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
      successLog: 'Demo prescription items fetched',
      emptyLog: 'No demo prescription items',
    );
  }

  Future<Result<void>> createItems(List<PrescriptionItemDto> items) {
    return postRequest<void>(
      path: DemoEndpoints.prescriptionDetailBulk,
      body: {'prescriptionDetails': items.map((e) => e.toJson()).toList()},
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Demo prescription items created',
    );
  }
}

class DemoClinicalRepository {
  DemoClinicalRepository(this._ds, this._medicines);

  final DemoClinicalRemoteDataSource _ds;
  final MedicineResolver _medicines;
  final _hosp = const HospitalizationMapper();
  final _rx = const PrescriptionMapper();
  final _item = const PrescriptionItemMapper();

  Future<Result<List<Hospitalization>>> hospitalizationsOf(Patient patient) async {
    if (patient.id == null) return const Result.ok([]);
    final res = await _ds.getHospitalizations(patient.id!);
    return res.when(
      ok: (r) {
        // Filtre uygulanmasa bile yalnızca bu hastanınkiler.
        final list = (r?.data ?? const <HospitalizationDto>[]).map((d) => hospitalizationWithIds(d, _hosp)).toList();
        return Result.ok(list.where((h) => h.patient?.id == null || h.patient!.id == patient.id).toList());
      },
      error: Result.error,
    );
  }

  Future<Result<void>> createHospitalization(Hospitalization h) => _ds.createHospitalization(_hosp.toDto(h));

  Future<Result<void>> updateHospitalization(Hospitalization h) => _ds.updateHospitalization(_hosp.toDto(h));

  Future<Result<List<Prescription>>> prescriptionsOf(Hospitalization h) async {
    if (h.id == null) return const Result.ok([]);
    final res = await _ds.getPrescriptions(h.id!);
    return res.when(
      // Sunucu filtrelese de yalnızca bu yatışınkiler.
      ok: (r) => Result.ok(
        _rx.toEntityList(r?.data ?? const []).where((p) => p.hospitalizationId == null || p.hospitalizationId == h.id).toList(),
      ),
      error: Result.error,
    );
  }

  Future<Result<List<PrescriptionItem>>> itemsOf(Prescription p) async {
    if (p.id == null) return const Result.ok([]);
    final res = await _ds.getItems(p.id!);
    final err = res.when<AppException?>(ok: (_) => null, error: (e) => e);
    if (err != null) return Result.error(err);
    final rows = _item
        .toEntityList(res.data?.data ?? const [])
        .where((i) => i.prescriptionId == null || i.prescriptionId == p.id)
        .toList();
    return Result.ok(await _medicines.resolve(rows));
  }

  /// Normal akış: reçete başlığı → (adet bazlı kalemleri böl) → kalemler.
  Future<Result<Prescription?>> createPrescription(Prescription prescription, List<PrescriptionItem> items) async {
    final rCreate = await _ds.createPrescription(_rx.toDto(prescription));
    return rCreate.when(
      error: Result.error,
      ok: (dto) async {
        final id = dto?.id;
        if (id == null) {
          return Result.error(CustomException(message: simL10n().demoClinical_prescriptionIdMissingError));
        }
        final expanded = expandPrescriptionItems(items).map((e) => e.copyWith(prescriptionId: id)).toList();
        final rItems = await _ds.createItems(_item.toDtoList(expanded));
        return rItems.when(ok: (_) => Result.ok(_rx.toEntity(dto!)), error: Result.error);
      },
    );
  }
}

/// CreatePrescriptionUseCase._expandItems ile aynı kural: adet bazlı ilaçta
/// `dosePiece > 1` olan kalem `dosePiece` adet 1'lik kaleme bölünür; ölçü
/// birimli (isMeasureUnit) ilaçlar bölünmez. Saatler tüm kopyalara aynen geçer.
List<PrescriptionItem> expandPrescriptionItems(List<PrescriptionItem> items) {
  final result = <PrescriptionItem>[];
  for (final item in items) {
    final medicine = item.medicine;
    final dose = item.dosePiece ?? 1;
    final isMeasureUnit = medicine is Drug && medicine.isMeasureUnit;
    if (isMeasureUnit || dose <= 1) {
      result.add(item);
      continue;
    }
    for (var i = 0; i < dose.round(); i++) {
      result.add(item.copyWith(dosePiece: 1.0));
    }
  }
  return result;
}

/// Satırın uygulama saatleri. Sunucu her saati ayrı satırda tekil `time` ile
/// döndürür; gönderirken ise `time: [..]` listesi kullanılır.
List<DateTime> itemTimes(PrescriptionItem i) =>
    (i.times?.isNotEmpty ?? false) ? i.times! : (i.time != null ? [i.time!] : const []);

/// Tam sayıysa ondalıksız: 100.0 → "100", 2.5 → "2.5".
String formatAmount(num? v) {
  if (v == null) return '-';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

/// Detay görünümü için mantıksal kalem: aynı ilaç/doz/istem/bayrak/açıklamalı
/// satırlar (sunucuda saat başına ve adet bazlı bölmede kopya başına bir satır).
class PrescriptionLine {
  PrescriptionLine(this.sample, this.times, this.copies, {this.rows = const []});

  final PrescriptionItem sample;

  /// Bu mantıksal kalemi oluşturan sunucu satırları (saat/kopya başına; PharMed'de
  /// her birinin kendi durumu vardır).
  final List<PrescriptionItem> rows;

  /// Farklı uygulama saatleri (sıralı).
  final List<DateTime> times;

  /// Saat başına satır sayısı (adet bazlı bölmede kopya sayısı).
  final int copies;

  /// Toplam doz (reçete birimi): kalem dozu × kopya.
  num? get totalDose => sample.dosePiece == null ? null : sample.dosePiece! * copies;
}

List<PrescriptionLine> groupPrescriptionItems(List<PrescriptionItem> rows) {
  String key(PrescriptionItem i) => [
    i.medicineId ?? i.medicine?.id,
    i.dosePiece,
    i.requestType?.name,
    i.firstDoseEmergency,
    i.askDoctor,
    i.inCaseOfNecessity,
    i.description ?? '',
    i.doctorId ?? i.doctor?.id,
  ].join('|');

  final groups = <String, List<PrescriptionItem>>{};
  for (final r in rows) {
    groups.putIfAbsent(key(r), () => []).add(r);
  }
  return groups.values.map((g) {
    final all = g.expand(itemTimes).toList();
    final distinct = <String, DateTime>{for (final t in all) '${t.hour}:${t.minute}': t}.values.toList()
      ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    final copies = distinct.isEmpty ? g.length : (all.length / distinct.length).round().clamp(1, 1 << 20);
    return PrescriptionLine(g.first, distinct, copies, rows: g);
  }).toList();
}

// ── PharMed tarafı: arama + aktarım ─────────────────────────────────

/// PharMed'de yatış koduyla yatış arama (`/Patient/hospitalization/all`, `code =`).
class PharmedClinicalLookupDataSource extends BaseRemoteDataSource {
  PharmedClinicalLookupDataSource({required super.apiManager});

  @override
  String get logSwreq => 'SWREQ-DATA-HOSPITALIZATION-001';

  @override
  String get logUnit => 'SW-UNIT-HOSPITALIZATION';

  Future<Result<ApiResponse<List<HospitalizationDto>>?>> findHospitalizationsByPatient(int patientId) {
    return fetchRequest(
      path: '/Patient/hospitalization/all',
      skip: 0,
      take: 200,
      searchQuery: '$patientId',
      searchFields: ['patientId'],
      searchOperator: '=',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(HospitalizationDto.fromJson),
      successLog: 'Hospitalizations of patient',
      emptyLog: 'No hospitalizations of patient',
    );
  }

  Future<Result<ApiResponse<List<HospitalizationDto>>?>> findHospitalizationsByCode(int code) {
    return fetchRequest(
      path: '/Patient/hospitalization/all',
      skip: 0,
      take: 20,
      searchQuery: '$code',
      searchFields: ['code'],
      searchOperator: '=',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(HospitalizationDto.fromJson),
      successLog: 'Hospitalization lookup by code',
      emptyLog: 'No hospitalization with code',
    );
  }
}

/// Bir demo kaydın PharMed'deki karşılığı (yoksa null).
class PharmedLinks {
  const PharmedLinks({this.patient, this.hospitalizations = const {}, this.prescriptions = const {}});

  final Patient? patient;

  /// demo yatış kodu → PharMed yatışı
  final Map<int, Hospitalization> hospitalizations;

  /// demo reçete kodu → PharMed reçetesi
  final Map<int, Prescription> prescriptions;
}

/// Demo hasta / yatış / reçeteyi PharMed'e aktarır. Eşleştirme anahtarları:
/// hasta → TC, yatış → yatış kodu (`code`), reçete → reçete kodu (`code`).
/// Eksik üst kayıt (reçete için yatış, yatış için hasta) önce aktarılır;
/// PharMed'de zaten olan kayıt tekrar oluşturulmaz.
class PharmedTransferService {
  PharmedTransferService({
    required PharmedPatientSource patients,
    required IHospitalizationRepository hospitalizations,
    required IPrescriptionRepository prescriptions,
    required PharmedClinicalLookupDataSource lookup,
  }) : _patients = patients,
       _hospitalizations = hospitalizations,
       _prescriptions = prescriptions,
       _lookup = lookup;

  final PharmedPatientSource _patients;
  final IHospitalizationRepository _hospitalizations;
  final IPrescriptionRepository _prescriptions;
  final PharmedClinicalLookupDataSource _lookup;
  final _hosp = const HospitalizationMapper();

  // ── Arama ─────────────────────────────────────────────────────────

  Future<Result<Patient?>> findPatient(Patient demo) async {
    final tc = demo.tcNo?.trim() ?? '';
    if (tc.isEmpty) return const Result.ok(null);
    final res = await _patients.findByTcNo(tc);
    return res.when(ok: (l) => Result.ok(l.firstOrNull), error: Result.error);
  }

  Future<Result<Hospitalization?>> findHospitalization(Hospitalization demo, Patient pharmedPatient) async {
    final code = demo.code;
    if (code == null) return const Result.ok(null);
    final res = await _lookup.findHospitalizationsByCode(code);
    return res.when(
      ok: (r) {
        // Servis/doktor/oda/yatak id'leri nesne gelmese de korunur (fark karşılaştırması için).
        final list = (r?.data ?? const <HospitalizationDto>[]).map((d) => hospitalizationWithIds(d, _hosp));
        final match = list.where((h) => h.code == code && (h.patient?.id == null || h.patient!.id == pharmedPatient.id));
        return Result.ok(match.firstOrNull);
      },
      error: Result.error,
    );
  }

  Future<Result<Prescription?>> findPrescription(Prescription demo, Hospitalization pharmedHosp) async {
    final code = demo.code;
    if (code == null || pharmedHosp.id == null) return const Result.ok(null);
    final res = await _prescriptions.getPatientPrescriptions(pharmedHosp.id!);
    return res.when(ok: (l) => Result.ok(l.where((p) => p.code == code).firstOrNull), error: Result.error);
  }

  /// Hastanın, yatışlarının ve reçetelerinin PharMed karşılıkları.
  Future<Result<PharmedLinks>> links(Patient demo, Map<Hospitalization, List<Prescription>> tree) async {
    final rp = await findPatient(demo);
    final pp = rp.when<Patient?>(ok: (p) => p, error: (_) => null);
    if (rp.isError) return Result.error(_err(rp));
    if (pp == null) return const Result.ok(PharmedLinks());

    final hosps = <int, Hospitalization>{};
    final rxs = <int, Prescription>{};
    for (final entry in tree.entries) {
      final rh = await findHospitalization(entry.key, pp);
      if (rh.isError) return Result.error(_err(rh));
      final ph = rh.data;
      if (ph == null || entry.key.code == null) continue;
      hosps[entry.key.code!] = ph;
      for (final rx in entry.value) {
        final rr = await findPrescription(rx, ph);
        if (rr.isError) return Result.error(_err(rr));
        if (rr.data != null && rx.code != null) rxs[rx.code!] = rr.data!;
      }
    }
    return Result.ok(PharmedLinks(patient: pp, hospitalizations: hosps, prescriptions: rxs));
  }

  // ── Aktarım ───────────────────────────────────────────────────────

  /// Hasta: PharMed'de aynı TC varsa onu döndürür, yoksa oluşturur.
  Future<Result<Patient>> ensurePatient(Patient demo) async {
    final found = await findPatient(demo);
    if (found.isError) return Result.error(_err(found));
    if (found.data != null) return Result.ok(found.data!);

    final created = await _patients.transfer(demo);
    if (created.isError) return Result.error(_err(created));
    // POST yanıtı boş olabilir: TC ile tekrar bul.
    final again = await findPatient(demo);
    if (again.isError) return Result.error(_err(again));
    final p = again.data ?? created.data;
    if (p?.id == null) {
      return Result.error(CustomException(message: simL10n().transfer_patientIdMissingError));
    }
    return Result.ok(p!);
  }

  /// Yatış: önce hasta; PharMed'de aynı kodlu yatış varsa onu döndürür, yoksa açar.
  Future<Result<Hospitalization>> ensureHospitalization(Patient demoPatient, Hospitalization demo) async {
    if (demo.code == null) {
      return Result.error(ValidationException(message: simL10n().transfer_hospitalizationNoCodeError, field: 'code'));
    }
    final s = simL10n();
    final missing = [
      if (demo.physicalService?.id == null) s.transfer_fieldPhysicalService,
      if (demo.inpatientService?.id == null) s.transfer_fieldInpatientService,
      if (demo.doctor?.id == null) s.transfer_fieldDoctor,
    ];
    if (missing.isNotEmpty) {
      return Result.error(
        ValidationException(message: s.transfer_hospitalizationMissingFieldsError(missing.join(', ')), field: 'hospitalization'),
      );
    }
    final rp = await ensurePatient(demoPatient);
    if (rp.isError) return Result.error(_err(rp));
    final patient = rp.data!;

    final found = await findHospitalization(demo, patient);
    if (found.isError) return Result.error(_err(found));
    if (found.data != null) return Result.ok(found.data!);

    // Servis/oda/yatak/doktor PharMed'in kendi tanımlarından seçildiği için id'ler aynıdır.
    final created = await _hospitalizations.createHospitalization(
      Hospitalization(
        code: demo.code,
        patient: patient,
        // HospitalizationMapper.toDto id'leri bu nesnelerden okur.
        physicalService: demo.physicalService,
        physicalServiceId: demo.physicalService?.id,
        inpatientService: demo.inpatientService,
        inpatientServiceId: demo.inpatientService?.id,
        doctor: demo.doctor,
        roomId: demo.roomId ?? demo.room?.id,
        bedId: demo.bedId ?? demo.bed?.id,
        admissionDate: demo.admissionDate,
        description: demo.description,
        isBaby: demo.isBaby,
      ),
    );
    if (created.isError) return Result.error(_err(created));
    final again = await findHospitalization(demo, patient);
    if (again.isError) return Result.error(_err(again));
    if (again.data?.id == null) {
      return Result.error(CustomException(message: simL10n().transfer_hospitalizationNotFoundError));
    }
    return Result.ok(again.data!);
  }

  /// Simülatörde güncellenen yatışı (servis / oda / yatak / doktor / yatış tarihi /
  /// açıklama / bebek) PharMed'deki karşılığına yazar — manager'daki yatış
  /// düzenlemeyle aynı `PUT /Patient/hospitalization/{id}`. PharMed'e özgü alanlar
  /// (çıkış tarihi, renk, acil vb.) korunur. Karşılık yoksa dokunmaz: `false`.
  Future<Result<bool>> syncHospitalization(Patient demoPatient, Hospitalization demo) async {
    final rp = await findPatient(demoPatient);
    if (rp.isError) return Result.error(_err(rp));
    final patient = rp.data;
    if (patient == null) return const Result.ok(false);

    final found = await findHospitalization(demo, patient);
    if (found.isError) return Result.error(_err(found));
    final ph = found.data;
    if (ph?.id == null) return const Result.ok(false);

    final updated = await _hospitalizations.updateHospitalization(
      Hospitalization(
        id: ph!.id,
        code: ph.code,
        patient: patient,
        physicalService: demo.physicalService,
        physicalServiceId: demo.physicalService?.id,
        inpatientService: demo.inpatientService,
        inpatientServiceId: demo.inpatientService?.id,
        doctor: demo.doctor,
        roomId: demo.roomId ?? demo.room?.id,
        bedId: demo.bedId ?? demo.bed?.id,
        admissionDate: demo.admissionDate,
        description: demo.description,
        isBaby: demo.isBaby,
        exitDate: ph.exitDate,
        waitingQuantity: ph.waitingQuantity,
        lastApproveDate: ph.lastApproveDate,
        colorId: ph.colorId,
        isUrgent: ph.isUrgent,
      ),
    );
    if (updated.isError) return Result.error(_err(updated));
    return const Result.ok(true);
  }

  /// Reçete: önce yatış (ve hasta); PharMed'de aynı kodlu reçete varsa atlar.
  /// Kalemler demo tarafta zaten bölünmüş ve PharMed birimine çevrilmiş olduğu
  /// için yeniden bölünmez/çevrilmez (ilaç nesnesi gönderilmez, yalnızca id).
  Future<Result<bool>> transferPrescription(
    Patient demoPatient,
    Hospitalization demoHosp,
    Prescription demo,
    List<PrescriptionItem> items,
  ) async {
    if (demo.code == null) {
      return Result.error(ValidationException(message: simL10n().transfer_prescriptionNoCodeError, field: 'code'));
    }
    if (items.isEmpty) {
      return Result.error(ValidationException(message: simL10n().transfer_prescriptionNoItemsError, field: 'items'));
    }
    if (items.any((i) => itemTimes(i).isEmpty)) {
      return Result.error(
        ValidationException(message: simL10n().transfer_itemWithoutTimesError, field: 'times'),
      );
    }
    final rh = await ensureHospitalization(demoPatient, demoHosp);
    if (rh.isError) return Result.error(_err(rh));
    final hosp = rh.data!;

    final found = await findPrescription(demo, hosp);
    if (found.isError) return Result.error(_err(found));
    if (found.data != null) return const Result.ok(false);

    final rCreate = await _prescriptions.createPrescription(
      Prescription(code: demo.code, hospitalizationId: hosp.id, hospitalization: hosp, prescriptionDate: demo.prescriptionDate),
    );
    if (rCreate.isError) return Result.error(_err(rCreate));
    final prescId = rCreate.data?.id;
    if (prescId == null) {
      return Result.error(CustomException(message: simL10n().transfer_prescriptionIdMissingError));
    }
    final rItems = await _prescriptions.createPrescriptionDetail(
      items
          .map(
            // Satır başına bir kalem, kendi saat(ler)iyle. İlaç nesnesi verilir ki
            // toDto reçete birimini PharMed miktarına çevirsin (yoksa olduğu gibi gider).
            (i) => PrescriptionItem(
              prescriptionId: prescId,
              medicine: i.medicine,
              medicineId: i.medicineId ?? i.medicine?.id,
              doctorId: i.doctorId ?? i.doctor?.id,
              dosePiece: i.dosePiece,
              requestType: i.requestType,
              firstDoseEmergency: i.firstDoseEmergency,
              askDoctor: i.askDoctor,
              inCaseOfNecessity: i.inCaseOfNecessity,
              times: itemTimes(i),
              description: i.description,
            ),
          )
          .toList(),
    );
    if (rItems.isError) return Result.error(_err(rItems));
    return const Result.ok(true);
  }

  AppException _err(Result<Object?> r) => r.when<AppException>(
    ok: (_) => CustomException(message: simL10n().common_unexpectedError),
    error: (e) => e,
  );
}

/// Servis ve doktor adları (demo yatışlarda yalnızca id gelir).
class ReferenceNames {
  ReferenceNames({required IServiceRepository services, required IUserManager users})
    : _services = services,
      _users = users;

  final IServiceRepository _services;
  final IUserManager _users;

  Map<int, String> services = const {};
  Map<int, String> doctors = const {};
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    final rs = await GetServicesUseCase(_services)(PagedQueryParams(skip: 0, take: 1000));
    rs.when(
      ok: (r) => services = {for (final s in r.data ?? const <HospitalService>[]) if (s.id != null) s.id!: s.name ?? ''},
      error: (_) => _loaded = false,
    );
    final rd = await GetDoctorsUseCase(_users)(GetDoctorsParams(skip: 0, take: 1000));
    rd.when(
      ok: (r) => doctors = {for (final u in r?.data ?? const <User>[]) if (u.id != null) u.id!: u.fullName},
      error: (_) => _loaded = false,
    );
  }

  String service(HospitalService? s) {
    if (s == null) return '-';
    final n = (s.name?.isNotEmpty ?? false) ? s.name! : services[s.id];
    return (n == null || n.isEmpty) ? simL10n().common_serviceFallback(s.id ?? '-') : n;
  }

  String doctor(User? u) {
    if (u == null) return '-';
    final full = '${u.name ?? ''} ${u.surname ?? ''}'.trim();
    if (full.isNotEmpty) return full;
    return doctors[u.id] ?? simL10n().common_doctorFallback(u.id ?? '-');
  }

  /// "Dahiliye · Oda 12 / Yatak 3" (dile göre).
  String placeOf(Hospitalization h) {
    final room = h.room?.name ?? (h.roomId != null ? '#${h.roomId}' : '-');
    final bed = h.bed?.name ?? (h.bedId != null ? '#${h.bedId}' : '-');
    return simL10n().common_placeLabel(service(h.physicalService), room, bed);
  }
}

/// PharMed'de düzenlenen yatışı simülatördeki karşılığına yansıtır — aktarımın
/// tersi. Eşleştirme aynı anahtarlarla: hasta → TC, yatış → yatış kodu.
/// Karşılık yoksa (ör. hasta PharMed'de doğrudan açılmış) bir şey yapmaz.
class DemoMirrorService {
  DemoMirrorService({required DemoPatientRepository patients, required DemoClinicalRepository clinical})
    : _patients = patients,
      _clinical = clinical;

  final DemoPatientRepository _patients;
  final DemoClinicalRepository _clinical;

  /// PharMed hastasının simülatördeki yatışları, yatış koduna göre.
  Future<Result<Map<int, Hospitalization>>> hospitalizationsOf(Patient pharmedPatient) async {
    final tc = pharmedPatient.tcNo?.trim();
    if (tc == null || tc.isEmpty) return const Result.ok({});
    final rp = await _patients.findByTcNo(tc);
    if (rp.isError) return Result.error(_err(rp));
    final demo = rp.data?.firstOrNull;
    if (demo == null) return const Result.ok({});
    final rh = await _clinical.hospitalizationsOf(demo);
    if (rh.isError) return Result.error(_err(rh));
    return Result.ok({
      for (final h in rh.data ?? const <Hospitalization>[])
        if (h.code != null) h.code!: h.copyWith(patient: h.patient?.tcNo == null ? demo : h.patient),
    });
  }

  /// PharMed yatışının servis / oda / yatak / doktor / yatış tarihi / açıklama /
  /// bebek alanlarını simülatördeki karşılığına yazar. Karşılık yoksa `false`.
  Future<Result<bool>> syncHospitalization(Patient pharmedPatient, Hospitalization pharmed) async {
    final code = pharmed.code;
    if (code == null) return const Result.ok(false);
    final rm = await hospitalizationsOf(pharmedPatient);
    if (rm.isError) return Result.error(_err(rm));
    final demo = rm.data?[code];
    if (demo?.id == null) return const Result.ok(false);

    final updated = await _clinical.updateHospitalization(
      Hospitalization(
        id: demo!.id,
        code: demo.code,
        patient: demo.patient,
        physicalService: pharmed.physicalService,
        physicalServiceId: pharmed.physicalService?.id ?? pharmed.physicalServiceId,
        inpatientService: pharmed.inpatientService,
        inpatientServiceId: pharmed.inpatientService?.id ?? pharmed.inpatientServiceId,
        doctor: pharmed.doctor,
        roomId: pharmed.roomId ?? pharmed.room?.id,
        bedId: pharmed.bedId ?? pharmed.bed?.id,
        admissionDate: pharmed.admissionDate,
        description: pharmed.description,
        isBaby: pharmed.isBaby,
        exitDate: demo.exitDate,
      ),
    );
    if (updated.isError) return Result.error(_err(updated));
    return const Result.ok(true);
  }

  AppException _err(Result<Object?> r) => r.when<AppException>(
    ok: (_) => CustomException(message: simL10n().common_unexpectedError),
    error: (e) => e,
  );
}

/// PharMed'deki yatış / reçete / kalemler (PharMed hastaları sekmesi; yatış
/// düzenleme dışında salt okunur).
class PharmedClinicalRepository {
  PharmedClinicalRepository({
    required PharmedClinicalLookupDataSource lookup,
    required IPrescriptionRepository prescriptions,
    required MedicineResolver medicines,
  }) : _lookup = lookup,
       _prescriptions = prescriptions,
       _medicines = medicines;

  final PharmedClinicalLookupDataSource _lookup;
  final IPrescriptionRepository _prescriptions;
  final MedicineResolver _medicines;
  final _hosp = const HospitalizationMapper();

  Future<Result<List<Hospitalization>>> hospitalizationsOf(Patient p) async {
    if (p.id == null) return const Result.ok([]);
    final res = await _lookup.findHospitalizationsByPatient(p.id!);
    return res.when(
      // Filtre uygulanmasa bile yalnızca bu hastanınkiler.
      ok: (r) => Result.ok(
        (r?.data ?? const <HospitalizationDto>[])
            .map((d) => hospitalizationWithIds(d, _hosp))
            .where((h) => h.patient?.id == p.id)
            .toList(),
      ),
      error: Result.error,
    );
  }

  Future<Result<List<Prescription>>> prescriptionsOf(Hospitalization h) async {
    if (h.id == null) return const Result.ok([]);
    return _prescriptions.getPatientPrescriptions(h.id!);
  }

  /// Hastanın tüm reçete kalemleri (`/Prescription/prescriptionByPatientId`).
  Future<Result<List<PrescriptionItem>>> itemsOf(Patient p) async {
    if (p.id == null) return const Result.ok([]);
    final res = await _prescriptions.getPatientPrescriptionHistory(p.id!, params: PagedQueryParams(skip: 0, take: 2000));
    final err = res.when<AppException?>(ok: (_) => null, error: (e) => e);
    if (err != null) return Result.error(err);
    return Result.ok(await _medicines.resolve(res.data?.data ?? const []));
  }
}
