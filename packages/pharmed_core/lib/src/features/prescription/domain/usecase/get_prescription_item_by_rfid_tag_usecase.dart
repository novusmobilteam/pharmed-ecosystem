// [SWREQ-CLI-RFID-SCAN-008] [IEC 62304 §5.5]
// RFID etiketinin bağlı olduğu reçete kalemini (ilacı) getirir (#467).
//
// Mobil kabin kapanış taramasında kabine giren yabancı etiketin hangi ilaca
// (ve hangi hastaya) ait olduğunu bulmak için kullanılır.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

class GetPrescriptionItemByRfidTagUseCase {
  const GetPrescriptionItemByRfidTagUseCase(this._prescriptionRepository);

  final IPrescriptionRepository _prescriptionRepository;

  /// Etiket hiçbir kaleme bağlı değilse `Result.ok(null)`.
  Future<Result<PrescriptionItem?>> call(String epc) => _prescriptionRepository.getPrescriptionItemByRfidTag(epc);
}
