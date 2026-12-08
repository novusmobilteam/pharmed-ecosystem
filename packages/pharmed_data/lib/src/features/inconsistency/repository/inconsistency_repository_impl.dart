import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class InconsistencyRepositoryImpl implements IInconsistencyRepository {
  final InconsistencyRemoteDataSource _dataSource;
  final InconsistencyMapper _mapper;

  InconsistencyRepositoryImpl({required InconsistencyRemoteDataSource dataSource, required InconsistencyMapper mapper})
    : _dataSource = dataSource,
      _mapper = mapper;

  @override
  Future<Result<ApiResponse<List<Inconsistency>>>> getInconsistencies(int stationId, {PagedQueryParams? params}) async {
    final res = await _dataSource.getInconsistencies(stationId, params: params);
    return res.when(
      ok: (response) {
        List<Inconsistency> entities = [];
        if (response.data != null) {
          entities = response.data!.map((d) => _mapper.toEntity(d)).toList();
        }
        return Result.ok(
          ApiResponse<List<Inconsistency>>(
            data: entities,
            statusCode: response.statusCode,
            isSuccess: response.isSuccess,
            totalCount: response.totalCount,
            groupCount: response.groupCount,
          ),
        );
      },
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<void>> solveInconsistency(int inconsistencyId, {required String description}) async {
    return await _dataSource.solveInconsistency(inconsistencyId, description: description);
  }

  @override
  Future<Result<List<MobileExcessStock>>> getMobileExcessStocks() async {
    final res = await _dataSource.getMobileExcessStocks();
    return res.when(
      ok: (dtos) => Result.ok([
        for (final d in dtos)
          if (d.inconsistencyId != null)
            MobileExcessStock(
              inconsistencyId: d.inconsistencyId!,
              cabinId: d.cabinId,
              cabinName: d.cabinName,
              cabinDrawerDetailId: d.cabinDrawerDetailId,
              drawerOrderNo: d.drawerOrderNo,
              stepNo: d.stepNo,
              materialId: d.materialId,
              materialName: d.materialName,
              barcode: d.barcode,
              rfidTag: d.rfidTag,
              quantity: d.quantity,
              reportedAt: d.reportedAt,
            ),
      ]),
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> unloadMobileExcessStocks(List<int> inconsistencyIds) =>
      _dataSource.unloadMobileExcessStocks(inconsistencyIds);
}
