import 'package:pharmed_core/pharmed_core.dart';

abstract class IAssignmentRepository {
  /// Belirtilen kabindeki tüm ilaç atamalarını getirir.
  Future<Result<List<MedicineAssignment>>> getMedicineAssignments(int cabinId);

  /// Bir çekmece gözüne yeni ilaç ataması oluşturur.
  Future<Result<void>> createMedicineAssignment(MedicineAssignment entity);

  /// Mevcut bir ilaç atamasını günceller.
  Future<Result<void>> updateMedicineAssignment(MedicineAssignment entity);

  /// Belirtilen ID'ye sahip ilaç atamasını siler.
  Future<Result<void>> deleteMedicineAssignment(int id);

  /// Serum kabininde tek bir avadanlığın atamasını siler.
  /// [cabinDrawerDetailId]: avadanlığın DrawerCell.id'si.
  Future<Result<void>> deleteSerumTrayAssignment(int cabinDrawerDetailId);

  /// [#215] Tek atamayı kendi kimliğiyle siler (DELETE /CabinDrawrQuantity/{id}).
  Future<Result<void>> deleteMedicineAssignmentById(int assignmentId);

  /// Belirtilen ilaca ait tüm kabin atamalarını getirir.
  Future<Result<List<MedicineAssignment>>> getMaterialAssignment(int materialId);

  /// Giriş yapılan istasyona ataması yapılmış ilaçları getirir.
  Future<Result<List<MedicineAssignment>>> getStationAssignments();

  /// Belirtilen kabine ataması yapılmış ilaçları getirir.
  Future<Result<List<MedicineAssignment>>> getCabinAssignmentsWithCabinId(int cabinId);

  /// Giriş yapmış kullanıcının ordersız alım yapabileceği ilaçları getirir.
  Future<Result<List<MedicineAssignment>>> getOrderlessCabinAssignments();

  /// Bağımsız (reçetesiz / serbest) malzemelerden [serviceId] servisine
  /// tanımlı olanları getirir.
  Future<Result<List<MedicineAssignment>>> getIndependentMaterials({required int serviceId});

  /// Belirtilen kabindeki tüm yatak atamalarını getirir.
  Future<Result<List<BedAssignment>>> getBedAssignments();

  /// [#418] Belirtilen mobil kabindeki göz → hasta atamalarını, gözdeki
  /// ilaçlarla birlikte getirir.
  Future<Result<List<BedAssignment>>> getCabinBedAssignments(int cabinId);

  /// Mobil kabin gözüne yatak ataması yapar.
  Future<Result<void>> createBedAssignment(BedAssignment entity);

  /// Mevcut bir yatak atamasını günceller.
  Future<Result<void>> updateBedAssignment(BedAssignment entity);

  /// Belirtilen ID'ye sahip yatak atamasını siler.
  Future<Result<void>> deleteBedAssignment(int id);
}
