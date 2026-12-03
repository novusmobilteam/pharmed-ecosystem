import 'package:pharmed_core/pharmed_core.dart';

/// İstasyon stok listesini getirir.
///
/// Master kabinli istasyonlar `CabinDrawrStock/stock/{stationId}`,
/// mobil kabinli istasyonlar `CabinDrawrStock/mobileStock/{stationId}`
/// servisinden beslenir; seçim [isMobile] ile yapılır.
class GetStationStocksUseCase {
  final ICabinStockRepository _repository;

  GetStationStocksUseCase(this._repository);

  Future<Result<List<StationStock>>> call(int stationId, {bool isMobile = false}) {
    return isMobile ? _repository.getMobileStationStocks(stationId) : _repository.getStationStocks(stationId);
  }
}
