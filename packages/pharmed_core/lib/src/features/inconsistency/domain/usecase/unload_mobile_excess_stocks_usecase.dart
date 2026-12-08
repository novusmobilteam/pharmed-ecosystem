// [SWREQ-CLI-EXCESS-002] [IEC 62304 §5.5]
// Kabinden çıkarıldığı doğrulanan fazla stok kayıtlarını kapatır (#470).
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

class UnloadMobileExcessStocksUseCase {
  const UnloadMobileExcessStocksUseCase(this._repository);

  final IInconsistencyRepository _repository;

  Future<Result<void>> call(List<int> inconsistencyIds) => _repository.unloadMobileExcessStocks(inconsistencyIds);
}
