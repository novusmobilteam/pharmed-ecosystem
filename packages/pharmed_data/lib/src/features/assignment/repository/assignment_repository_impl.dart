import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

// [SWREQ-DATA-ASSIGNMENT-002]
// ICabinAssignmentRepository implementasyonu.
// DTO → entity dönüşümü SttionMapper üzerinden yapılır.
// Sınıf: Class B
class AssignmentRepositoryImpl implements IAssignmentRepository {
  AssignmentRepositoryImpl({
    required AssignmentRemoteDataSource dataSource,
    required MedicineAssignmentMapper medicineAssignmentMapper,
    required PatientAssignmentMapper patientAssignmentMapper,
  }) : _dataSource = dataSource,
       _medicineAssignmentMapper = medicineAssignmentMapper,
       _patientAssignmentMapper = patientAssignmentMapper;

  final AssignmentRemoteDataSource _dataSource;
  final MedicineAssignmentMapper _medicineAssignmentMapper;
  final PatientAssignmentMapper _patientAssignmentMapper;

  @override
  Future<Result<List<MedicineAssignment>>> getMedicineAssignments(int cabinId) async {
    final result = await _dataSource.getMedicineAssignments(cabinId);
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<void>> createMedicineAssignment(MedicineAssignment entity) async {
    final dto = _medicineAssignmentMapper.toDto(entity);
    final result = await _dataSource.createMedicineAssignment(dto);

    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> deleteMedicineAssignment(int id) async {
    final result = await _dataSource.deleteMedicineAssignment(id);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> deleteMedicineAssignmentById(int assignmentId) async {
    final result = await _dataSource.deleteMedicineAssignmentById(assignmentId);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> deleteSerumTrayAssignment(int cabinDrawerDetailId) async {
    final result = await _dataSource.deleteSerumTrayAssignment(cabinDrawerDetailId);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> updateMedicineAssignment(MedicineAssignment entity) async {
    final dto = _medicineAssignmentMapper.toDto(entity);
    final result = await _dataSource.updateMedicineAssignment(dto);

    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<List<MedicineAssignment>>> getMaterialAssignment(int materialId) async {
    final result = await _dataSource.getMaterialAssignment(materialId);
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<MedicineAssignment>>> getStationAssignments() async {
    final result = await _dataSource.getStationAssignments();
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<MedicineAssignment>>> getCabinAssignmentsWithCabinId(int cabinId) async {
    final result = await _dataSource.getCabinAssignmentsWithCabinId(cabinId);
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<MedicineAssignment>>> getIndependentMaterials({required int serviceId}) async {
    final result = await _dataSource.getIndependentMaterials(serviceId: serviceId);
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<MedicineAssignment>>> getOrderlessCabinAssignments() async {
    final result = await _dataSource.getOrderlessCabinAssignments();
    return result.when(
      ok: (data) => Result.ok(_medicineAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<BedAssignment>>> getBedAssignments() async {
    final result = await _dataSource.getBedAssignments();
    return result.when(
      ok: (data) => Result.ok(_patientAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<BedAssignment>>> getCabinBedAssignments(int cabinId) async {
    final result = await _dataSource.getCabinBedAssignments(cabinId);
    return result.when(
      ok: (data) => Result.ok(_patientAssignmentMapper.toEntityList(data)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<void>> createBedAssignment(BedAssignment entity) async {
    final dto = _patientAssignmentMapper.toDto(entity);
    final result = await _dataSource.createBedAssignment(dto);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> updateBedAssignment(BedAssignment entity) async {
    final dto = _patientAssignmentMapper.toDto(entity);
    final result = await _dataSource.updateBedAssignment(dto);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }

  @override
  Future<Result<void>> deleteBedAssignment(int id) async {
    final result = await _dataSource.deleteBedAssignment(id);
    return result.when(ok: (_) => Result.ok(null), error: (e) => Result.error(e));
  }
}
