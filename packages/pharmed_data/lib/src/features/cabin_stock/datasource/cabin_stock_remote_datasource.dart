import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class CabinStockRemoteDataSource extends BaseRemoteDataSource {
  CabinStockRemoteDataSource({required super.apiManager});

  static const _base = '/CabinDrawrStock';

  @override
  String get logSwreq => 'SWREQ-DATA-CABINSTOCK-001';

  @override
  String get logUnit => 'SW-UNIT-CABINSTOCK';

  /// Belirtilen kabindeki tüm materyal stoklarını çeker.
  Future<Result<List<CabinStockDTO>>> getStocks(int cabinId) async {
    final res = await fetchRequest<List<CabinStockDTO>>(
      path: '$_base/allMaterial/$cabinId',
      parser: BaseRemoteDataSource.listParser(CabinStockDTO.fromJson),
      successLog: 'Cabin Drawer Stocks fetched',
      emptyLog: 'No drawers found',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <CabinStockDTO>[]), error: Result.error);
  }

  /// Son kullanma tarihi [days] gün içinde dolan ürünleri sayfalı olarak getirir.
  Future<Result<ApiResponse<List<CabinStockDTO>>?>> getExpiringStocks({PagedQueryParams? params, int days = 14}) async {
    return await fetchRequest(
      path: '$_base/expirationDate/$days',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,

      parser: BaseRemoteDataSource.apiResponseListParser(CabinStockDTO.fromJson),
      successLog: 'Expiring materials fetched',
      emptyLog: 'No expiring materials found',
    );
  }

  /// Tekil bir ilacın dolum/stok bilgisini getirir.
  Future<Result<CabinStockDTO?>> getMedicineInfo(int medicineId) async {
    final res = await fetchRequest<CabinStockDTO>(
      path: '$_base/materialInfo/$medicineId',
      parser: BaseRemoteDataSource.singleParser(CabinStockDTO.fromJson),
      successLog: 'Medicine info fetched',
    );

    return res.when(ok: (data) => Result.ok(data), error: Result.error);
  }

  /// Master kabin dolum işlemi — sunucu işlem kaydının operationId'sini döner.
  Future<Result<int?>> refillMasterCabin(List<dynamic> data) async {
    return await postRequest(
      path: _base,
      idempotent: true,
      parser: BaseRemoteDataSource.operationIdParser(),
      envelope: ResponseEnvelope.apiResponseRoot,
      body: data.map((e) => e.toJson()).toList(),
      successLog: 'Filling process completed',
    );
  }

  /// Mobil kabin dolum işlemi
  Future<Result<void>> refillMobileCabin(List<dynamic> data) async {
    //return Result.error(CustomException(message: 'message'));
    return await postRequest(
      path: '$_base/mobileCabin',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
      body: data.map((e) => e.toJson()).toList(),
      successLog: 'Filling process completed',
    );
  }

  Future<Result<List<CabinStockDTO>>> getCurrentCabinStock() async {
    final res = await fetchRequest<List<CabinStockDTO>>(
      path: '$_base/currentStationStock',
      parser: BaseRemoteDataSource.listParser(CabinStockDTO.fromJson),
    );

    return res.when(ok: (data) => Result.ok(data ?? []), error: Result.error);
  }

  /// Master kabinli istasyonun stok listesi.
  Future<Result<List<StationStockDTO>>> getStationStocks(int stationId) async {
    final res = await fetchRequest<List<StationStockDTO>>(
      path: '$_base/stock/$stationId',
      parser: BaseRemoteDataSource.listParser(StationStockDTO.fromJson),
      successLog: 'Station stocks fetched',
      emptyLog: 'No station stocks',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <StationStockDTO>[]), error: Result.error);
  }

  /// Mobil kabinli istasyonun stok listesi.
  ///
  /// Yanıt aynı [StationStockDTO] şemasındadır; ancak yalnızca
  /// `currentQuantity` gelir — max/rezerve/kalan/dolum alanları null kalır.
  Future<Result<List<StationStockDTO>>> getMobileStationStocks(int stationId) async {
    final res = await fetchRequest<List<StationStockDTO>>(
      path: '$_base/mobileStock/$stationId',
      parser: BaseRemoteDataSource.listParser(StationStockDTO.fromJson),
      successLog: 'Mobile station stocks fetched',
      emptyLog: 'No mobile station stocks',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <StationStockDTO>[]), error: Result.error);
  }

  Future<Result<void>> reportMissingStock({required int prescriptionItemId, required int cabinInventoryTypeId}) async {
    return await postRequest(
      path: '/CabinDrawrStock/mobileStockShortageReported/$prescriptionItemId',
      idempotent: true,
      query: {'stockNotificationType': cabinInventoryTypeId},
      parser: BaseRemoteDataSource.voidParser(),
    );
  }

  Future<Result<void>> reportExcessStock({
    required Map<String, dynamic> data,
    required int cabinInventoryTypeId,
  }) async {
    return await postRequest(
      path: '/CabinDrawrStock/mobileExcessStockReported',
      idempotent: true,
      body: data,
      query: {'stockNotificationType': cabinInventoryTypeId},
      parser: BaseRemoteDataSource.voidParser(),
    );
  }

  Future<Result<void>> approveMissingStock(int prescriptionItemId) async {
    final res = await postRequest(
      path: '$_base/mobileStockShortageReportedApprove/$prescriptionItemId',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
    );

    return res.when(ok: (data) => Result.ok(data ?? const <StationStockDTO>[]), error: Result.error);
  }

  Future<Result<void>> rejectMissingStock(int prescriptionItemId) async {
    final res = await postRequest(
      path: '$_base/mobileStockShortageReportedReject/$prescriptionItemId',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
    );

    return res.when(ok: (data) => Result.ok(data ?? const <StationStockDTO>[]), error: Result.error);
  }

  /// GET /CabinDrawrStockRfidTag?cabinId={id}
  ///
  /// Response: { statusCode, isSuccess, data: List<String> }
  Future<Result<List<CabinExpectedEpcDto>>> getExpectedEpcs(int cabinId) async {
    final res = await fetchRequest<List<CabinExpectedEpcDto>>(
      path: '/CabinDrawrStockRfidTag/$cabinId',
      parser: BaseRemoteDataSource.listParser(CabinExpectedEpcDto.fromJson),
      successLog: 'Station stocks fetched',
      emptyLog: 'No station stocks',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <CabinExpectedEpcDto>[]), error: Result.error);
  }
}
