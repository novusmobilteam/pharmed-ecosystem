import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

abstract class IInconsistencyRepository {
  /// Kabine göre tutarsızlık listesi
  Future<Result<ApiResponse<List<Inconsistency>>>> getInconsistencies(int stationId, {PagedQueryParams? params});

  Future<Result<void>> solveInconsistency(int inconsistencyId, {required String description});

  /// İşlem yapılan mobil kabine ait fazla stok tutarsızlıkları (#470).
  Future<Result<List<MobileExcessStock>>> getMobileExcessStocks();

  /// Kabinden çıkarıldığı doğrulanan fazla stok kayıtlarını kapatır (#470).
  Future<Result<void>> unloadMobileExcessStocks(List<int> inconsistencyIds);
}
