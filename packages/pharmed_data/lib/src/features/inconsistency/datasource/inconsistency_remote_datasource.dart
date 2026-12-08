// [SWREQ-DATA-INCONSISTENCY-001]
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class InconsistencyRemoteDataSource extends BaseRemoteDataSource {
  InconsistencyRemoteDataSource({required super.apiManager});

  static const String _base = '/CabinDrawrStock/allInconsistency';

  @override
  String get logSwreq => 'SWREQ-DATA-INCONSISTENCY-001';

  @override
  String get logUnit => 'SW-UNIT-INCONSISTENCY';

  Future<Result<ApiResponse<List<InconsistencyDTO>>>> getInconsistencies(
    int stationId, {
    PagedQueryParams? params,
  }) async {
    final res = await fetchRequest<ApiResponse<List<InconsistencyDTO>>>(
      path: _base,
      skip: params?.skip,
      take: params?.take,
      startDate: params?.startDate,
      endDate: params?.endDate,
      searchQuery: params?.searchQuery,
      searchFields: ['drugName'],
      dateField: 'createDate',
      query: {'stationId': stationId},
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(InconsistencyDTO.fromJson),
      successLog: 'Inconsistencies fetched',
      emptyLog: 'No inconsistencies',
    );

    return res.when(
      ok: (data) => Result.ok(data ?? const ApiResponse(data: [], totalCount: 0)),
      error: Result.error,
    );
  }

  Future<Result<void>> solveInconsistency(int inconsistencyId, {required String description}) async {
    return await putRequest(
      path: '/CabinDrawrStock/inconsistencySolve',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
      body: {'inconsistencyId': inconsistencyId, 'description': description},
    );
  }

  /// İşlem yapılan mobil kabine ait fazla stok tutarsızlıkları (#470).
  Future<Result<List<MobileExcessStockDto>>> getMobileExcessStocks() async {
    final res = await fetchRequest<List<MobileExcessStockDto>>(
      path: '/CabinDrawrStock/mobileExcessStock',
      parser: BaseRemoteDataSource.listParser(MobileExcessStockDto.fromJson),
      successLog: 'Mobil kabin fazla stok tutarsızlıkları getirildi',
      emptyLog: 'Mobil kabin fazla stok tutarsızlığı yok',
    );
    return res.when(ok: (data) => Result.ok(data ?? const []), error: Result.error);
  }

  /// Kabinden çıkarılan fazla stok kayıtlarını kapatır; body: inconsistencyId listesi (#470).
  Future<Result<void>> unloadMobileExcessStocks(List<int> inconsistencyIds) {
    return postRequest<void>(
      path: '/CabinDrawrStock/mobileExcessStock/unload',
      idempotent: true,
      body: inconsistencyIds,
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Mobil kabin fazla stok kayıtları kapatıldı',
    );
  }
}
