import 'package:pharmed_core/pharmed_core.dart';

class ReportExcessStockParams {
  final int? hospitalizationId;
  final int? medicineId;
  final num? quantity;

  /// Kabine konan ilacın okunan RFID etiketi (#467). Fazla stok tutarsızlığı
  /// client'ta bu etiketle çözülür (#470). Manuel bildirimde (etiketsiz) `null`.
  final String? rfidCardTag;

  ReportExcessStockParams({this.hospitalizationId, this.medicineId, this.quantity, this.rfidCardTag});

  Map<String, dynamic> toJson() {
    return {
      'patientHospitalizationId': hospitalizationId,
      'materialId': medicineId,
      'quantity': quantity,
      'rfidCardTag': rfidCardTag,
    };
  }
}

class ReportExcessStockUseCase {
  final ICabinStockRepository _repository;

  ReportExcessStockUseCase(this._repository);

  Future<Result<void>> call({required ReportExcessStockParams params, required CabinInventoryType type}) {
    return _repository.reportExcessStock(data: params.toJson(), cabinInventoryTypeId: type.id);
  }
}
