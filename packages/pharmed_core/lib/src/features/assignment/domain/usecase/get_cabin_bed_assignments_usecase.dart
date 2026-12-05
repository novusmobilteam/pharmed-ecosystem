// [SWREQ-CORE-ASSIGNMENT-UC-006]
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

/// [#418] Bir mobil kabindeki göz → hasta atamalarını, gözdeki ilaçlarla
/// birlikte getirir (`GET /CabinMobileDrawrQuantity/cabin/{cabinId}`).
///
/// [GetBedAssignmentsUseCase] giriş yapılan istasyonun atamalarını döner;
/// bu use case ise manager'da seçilen herhangi bir kabin için kullanılır.
class GetCabinBedAssignmentsUseCase {
  final IAssignmentRepository _assignmentRepository;

  GetCabinBedAssignmentsUseCase(this._assignmentRepository);

  Future<Result<List<BedAssignment>>> call(int cabinId) async {
    return await _assignmentRepository.getCabinBedAssignments(cabinId);
  }
}
