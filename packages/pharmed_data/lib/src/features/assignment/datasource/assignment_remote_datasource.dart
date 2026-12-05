import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/src/network/base_remote_datasource.dart';

// [SWREQ-DATA-ASSIGNMENT-001]
// Sınıf: Class B
class AssignmentRemoteDataSource extends BaseRemoteDataSource {
  AssignmentRemoteDataSource({required super.apiManager});

  static const _medicineBase = '/CabinDrawrQuantity';

  static const _patientBase = '/CabinMobileDrawrQuantity';

  String get logSwreq => 'SWREQ-DATA-ASSIGNMENT-001';

  String get logUnit => 'SW-UNIT-ASSIGNMENT';

  /// Belirtilen kabindeki tüm ilaç atamalarını getirir.
  Future<Result<List<MedicineAssignmentDto>>> getMedicineAssignments(int cabinId) async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/cabin/$cabinId',
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
      successLog: 'Atamalar getirildi',
      emptyLog: 'Atama bulunamadı',
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Bir çekmece gözüne yeni ilaç ataması oluşturur.
  Future<Result<void>> createMedicineAssignment(MedicineAssignmentDto dto) {
    return postRequest(
      path: _medicineBase,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Atama oluşturuldu',
    );
  }

  /// Mevcut bir ilaç atamasını günceller.
  Future<Result<void>> updateMedicineAssignment(MedicineAssignmentDto dto) {
    return putRequest(
      path: '$_medicineBase/${dto.id}',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Quantity updated',
    );
  }

  /// Belirtilen ID'ye sahip ilaç atamasını siler.
  Future<Result<void>> deleteMedicineAssignment(int id) {
    return deleteRequest<void>(
      path: '$_medicineBase/cabinDrawr/$id',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Quantity deleted',
    );
  }

  /// [#215] Tek bir atamayı kendi kimliğiyle siler (PUT /{id} ile aynı kaynak).
  /// Açık rafta birden fazla ilaç varken yalnız seçilen ilacın ataması için.
  Future<Result<void>> deleteMedicineAssignmentById(int assignmentId) {
    return deleteRequest<void>(
      path: '$_medicineBase/$assignmentId',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Atama silindi (id)',
    );
  }

  /// Serum kabininde tek bir avadanlığın (DrawerCell) atamasını siler.
  Future<Result<void>> deleteSerumTrayAssignment(int cabinDrawerDetailId) {
    return deleteRequest<void>(
      path: '$_medicineBase/cabinDrawrDetail/$cabinDrawerDetailId',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Serum avadanlık ataması silindi',
    );
  }

  /// Belirtilen ilaca ait tüm kabin atamalarını getirir.
  Future<Result<List<MedicineAssignmentDto>>> getMaterialAssignment(int materialId) async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/openCabinForMaterial/$materialId',
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
      successLog: 'Material Quantity fetched',
      emptyLog: 'No Quantity',
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Giriş yapılan istasyona ataması yapılmış ilaçları getirir.
  Future<Result<List<MedicineAssignmentDto>>> getStationAssignments() async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/cabinInMaterials',
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
      successLog: 'Cabin Materials fetched',
      emptyLog: 'No material',
      envelope: ResponseEnvelope.auto,
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Belirtilen kabine ataması yapılmış ilaçları getirir.
  Future<Result<List<MedicineAssignmentDto>>> getCabinAssignmentsWithCabinId(int cabinId) async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/cabinInMaterials/$cabinId',
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
      successLog: 'Cabin Materials fetched',
      emptyLog: 'No material',
      envelope: ResponseEnvelope.auto,
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Bağımsız (reçetesiz / serbest) malzemeleri getirir.
  /// [serviceId]: aktif servis — yalnızca bu servise tanımlı serbest ilaçlar döner.
  Future<Result<List<MedicineAssignmentDto>>> getIndependentMaterials({required int serviceId}) async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/cabinInMaterialsIndependent',
      query: {'serviceId': serviceId},
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Giriş yapmış kullanıcının ordersız alım yapabileceği ilaçları getirir.
  Future<Result<List<MedicineAssignmentDto>>> getOrderlessCabinAssignments() async {
    final res = await fetchRequest<List<MedicineAssignmentDto>>(
      path: '$_medicineBase/cabinInMaterialsOrderless',
      parser: BaseRemoteDataSource.listParser(MedicineAssignmentDto.fromJson),
    );

    return res.when(ok: (list) => Result.ok(list ?? const <MedicineAssignmentDto>[]), error: Result.error);
  }

  /// Belirtilen kabindeki tüm yatak atamalarını getirir.
  Future<Result<List<BedAssignmentDto>>> getBedAssignments() async {
    final res = await fetchRequest<List<BedAssignmentDto>>(
      path: '$_patientBase/currentStation',
      parser: BaseRemoteDataSource.listParser(BedAssignmentDto.fromJson),
      successLog: 'Atamalar getirildi',
      emptyLog: 'Atama bulunamadı',
    );

    return res.when(ok: (list) => Result.ok(list ?? const <BedAssignmentDto>[]), error: Result.error);
  }

  /// [#418] Belirtilen mobil kabindeki göz → hasta atamalarını, gözdeki
  /// ilaçlarla (`filledMaterials`) birlikte getirir. Manager İstasyon Stok Veri.
  Future<Result<List<BedAssignmentDto>>> getCabinBedAssignments(int cabinId) async {
    final res = await fetchRequest<List<BedAssignmentDto>>(
      path: '$_patientBase/cabin/$cabinId',
      parser: BaseRemoteDataSource.listParser(BedAssignmentDto.fromJson),
      successLog: 'Kabin hasta atamaları getirildi',
      emptyLog: 'Kabinde hasta ataması yok',
      envelope: ResponseEnvelope.auto,
    );

    return res.when(ok: (list) => Result.ok(list ?? const <BedAssignmentDto>[]), error: Result.error);
  }

  /// Mobil kabin gözüne yatak ataması yapar.
  Future<Result<void>> createBedAssignment(BedAssignmentDto dto) {
    return postRequest(
      path: '$_patientBase',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Atama oluşturuldu',
    );
  }

  /// Mevcut bir yatak atamasını günceller.
  Future<Result<void>> updateBedAssignment(BedAssignmentDto dto) {
    return putRequest(
      path: '$_patientBase/${dto.id}',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Hasta ataması güncellendi',
    );
  }

  /// Belirtilen ID'ye sahip yatağın atamasını siler.
  Future<Result<void>> deleteBedAssignment(int id) {
    return deleteRequest<void>(
      path: '$_patientBase/$id',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Hasta ataması silindi',
    );
  }
}
