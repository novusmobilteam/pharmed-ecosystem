// [SWREQ-MGR-REPORT-REFUND-001]
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

/// Seçilen türdeki iade raporunu getirir (#305). İstasyon ve tarih aralığı
/// servise query parametresi olarak gönderilir.
class GetRefundReportsUseCase {
  final IReportRepository _repository;

  GetRefundReportsUseCase(this._repository);

  Future<Result<ApiResponse<List<RefundReport>>?>> call(
    PagedQueryParams params, {
    required RefundReportType type,
    required int stationId,
  }) => _repository.getRefundReports(
    type: type,
    stationId: stationId,
    params: params.copyWith(
      searchFields: ['materialName', 'materialCode', 'barcode', 'patientFullName', 'patientTcNo'],
    ),
  );
}
