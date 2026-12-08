// [SWREQ-CLI-EXCESS-001] [IEC 62304 §5.5]
// İşlem yapılan mobil kabine ait fazla stok tutarsızlıklarını getirir (#470).
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

class GetMobileExcessStocksUseCase {
  const GetMobileExcessStocksUseCase(this._repository);

  final IInconsistencyRepository _repository;

  Future<Result<List<MobileExcessStock>>> call() => _repository.getMobileExcessStocks();
}
