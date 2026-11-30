import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class ReportRepositoryImpl implements IReportRepository {
  final ReportRemoteDataSource _dataSource;
  final CabinStockMapper _cabinStockMapper;
  final StockTransactionMapper _stockTransactionMapper;
  final HospitalStockMapper _hospitalStockMapper;
  final PrescriptionItemMapper _prescriptionItemMapper;
  final UserAuthorizationSummaryMapper _summaryMapper;
  final UserAuthorizationDetailMapper _authorizationDetailMapper;
  final CabinTemperatureValueMapper _cabinTemperatureValueMapper;
  final StationTransactionMapper _stationTransactionMapper;
  final StationTransactionStepMapper _stepMapper;
  final UnorderedLoadedMaterialMapper _unorderedLoadedMaterialMapper;
  final OrderedNotLoadedMaterialMapper _orderedNotLoadedMaterialMapper;
  final OrderedLoadedMaterialMapper _orderedLoadedMaterialMapper;
  final StationEmptyCompartmentMapper _stationEmptyCompartmentMapper;
  final InertMaterialMapper _inertMaterialMapper;
  final AuthorizationBreakdownMapper _authorizationBreakdownMapper;

  ReportRepositoryImpl({
    required ReportRemoteDataSource dataSource,
    required CabinStockMapper cabinStockMapper,
    required StockTransactionMapper stockTransactionMapper,
    required HospitalStockMapper hospitalStockMapper,
    required PrescriptionItemMapper prescriptionItemMapper,
    required UserAuthorizationSummaryMapper summaryMapper,
    required UserAuthorizationDetailMapper authorizationDetailMapper,
    required CabinTemperatureValueMapper cabinTemperatureValueMapper,
    required StationTransactionMapper stationTransactionMapper,
    required StationTransactionStepMapper stepMapper,
    required UnorderedLoadedMaterialMapper unorderedLoadedMaterialMapper,
    required OrderedNotLoadedMaterialMapper orderedNotLoadedMaterialMapper,
    required OrderedLoadedMaterialMapper orderedLoadedMaterialMapper,
    required StationEmptyCompartmentMapper stationEmptyCompartmentMapper,
    required InertMaterialMapper inertMaterialMapper,
    AuthorizationBreakdownMapper authorizationBreakdownMapper = const AuthorizationBreakdownMapper(),
  }) : _dataSource = dataSource,
       _cabinStockMapper = cabinStockMapper,
       _stockTransactionMapper = stockTransactionMapper,
       _hospitalStockMapper = hospitalStockMapper,
       _prescriptionItemMapper = prescriptionItemMapper,
       _summaryMapper = summaryMapper,
       _authorizationDetailMapper = authorizationDetailMapper,
       _cabinTemperatureValueMapper = cabinTemperatureValueMapper,
       _stationTransactionMapper = stationTransactionMapper,
       _stepMapper = stepMapper,
       _unorderedLoadedMaterialMapper = unorderedLoadedMaterialMapper,
       _orderedNotLoadedMaterialMapper = orderedNotLoadedMaterialMapper,
       _orderedLoadedMaterialMapper = orderedLoadedMaterialMapper,
       _stationEmptyCompartmentMapper = stationEmptyCompartmentMapper,
       _inertMaterialMapper = inertMaterialMapper,
       _authorizationBreakdownMapper = authorizationBreakdownMapper;

  @override
  Future<Result<ApiResponse<List<CabinStock>>?>> getExpiredStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    final result = await _dataSource.getExpiredStocks(params: params, stationId: stationId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<CabinStock>>(
          data: apiResponse?.data != null ? _cabinStockMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<CabinStock>>?>> getExpiryDateStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    final result = await _dataSource.getExpiryDateStocks(params: params, stationId: stationId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<CabinStock>>(
          data: apiResponse?.data != null ? _cabinStockMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<StationTransaction>>?>> getStationTransactions({PagedQueryParams? params}) async {
    final result = await _dataSource.getStationTransactions(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<StationTransaction>>(
          data: apiResponse?.data != null ? _stationTransactionMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<HospitalStock>>?>> getHospitalStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    final result = await _dataSource.getHospitalStocks(params: params, stationId: stationId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<HospitalStock>>(
          data: apiResponse?.data != null ? _hospitalStockMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<PrescriptionItem>>?>> getPatientInventory({
    PagedQueryParams? params,
    required int patientId,
  }) async {
    final result = await _dataSource.getPatientInventory(params: params, patientId: patientId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<PrescriptionItem>>(
          data: apiResponse?.data != null ? _prescriptionItemMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<StockTransaction>>?>> getMaterialUsages({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    final result = await _dataSource.getMaterialUsages(params: params, stationId: stationId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<StockTransaction>>(
          data: apiResponse?.data != null ? _stockTransactionMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<UserAuthorizationSummary>>?>> getAuthorizationSummary({
    PagedQueryParams? params,
  }) async {
    final result = await _dataSource.getAuthorizationSummary(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<UserAuthorizationSummary>>(
          data: apiResponse?.data != null ? _summaryMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<UserAuthorizationDetail?>> getUserAuthorizationSummary(int userId) async {
    final result = await _dataSource.getUserAuthorizationSummary(userId);
    return result.when(
      ok: (dto) => Result.ok(_authorizationDetailMapper.toEntityOrNull(dto)),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<CabinTemperatureValue>>?>> getCabinTemperatures({
    PagedQueryParams? params,
    required int stationId,
    bool outOfRange = false,
  }) async {
    final result = await _dataSource.getCabinTemperatures(params: params, stationId: stationId, outOfRange: outOfRange);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<CabinTemperatureValue>>(
          data: apiResponse?.data != null ? _cabinTemperatureValueMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<StationTransactionStep>>> getTransactionSteps(int transactionId) async {
    final result = await _dataSource.getTransactionSteps(transactionId);
    return result.when(ok: (dtos) => Result.ok(_stepMapper.toEntityList(dtos ?? [])), error: (e) => Result.error(e));
  }

  @override
  Future<Result<ApiResponse<List<UnorderedLoadedMaterial>>?>> getUnorderedLoadedMaterials({
    PagedQueryParams? params,
  }) async {
    final result = await _dataSource.getUnorderedLoadedMaterials(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<UnorderedLoadedMaterial>>(
          data: apiResponse?.data != null ? _unorderedLoadedMaterialMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<OrderedNotLoadedMaterial>>?>> getOrderedNotLoadedMaterials({
    PagedQueryParams? params,
  }) async {
    final result = await _dataSource.getOrderedNotLoadedMaterials(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<OrderedNotLoadedMaterial>>(
          data: apiResponse?.data != null ? _orderedNotLoadedMaterialMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<OrderedLoadedMaterial>>?>> getOrderedLoadedMaterials({PagedQueryParams? params}) async {
    final result = await _dataSource.getOrderedLoadedMaterials(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<OrderedLoadedMaterial>>(
          data: apiResponse?.data != null ? _orderedLoadedMaterialMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<StationEmptyCompartment>>?>> getStationEmptyCompartments({
    PagedQueryParams? params,
  }) async {
    final result = await _dataSource.getStationEmptyCompartments(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<StationEmptyCompartment>>(
          data: apiResponse?.data != null ? _stationEmptyCompartmentMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<List<StationEmptyCompartmentDetail>>> getStationEmptyCompartmentDetails(int cabinDesignId) async {
    final result = await _dataSource.getStationEmptyCompartmentDetails(cabinDesignId);
    return result.when(
      ok: (apiResponse) => Result.ok(_stationEmptyCompartmentMapper.toDetailEntityList(apiResponse?.data ?? [])),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<InertMaterial>>?>> getInertMaterials({PagedQueryParams? params}) async {
    final result = await _dataSource.getInertMaterials(params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<InertMaterial>>(
          data: apiResponse?.data != null ? _inertMaterialMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<AuthorizationBreakdown>>?>> getAuthorizationBreakdowns({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    final result = await _dataSource.getAuthorizationBreakdowns(params: params, stationId: stationId);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<AuthorizationBreakdown>>(
          data: apiResponse?.data != null ? _authorizationBreakdownMapper.toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }

  @override
  Future<Result<ApiResponse<List<RefundReport>>?>> getRefundReports({
    required RefundReportType type,
    required int stationId,
    PagedQueryParams? params,
  }) async {
    final result = await _dataSource.getRefundReports(endpoint: type.endpoint, stationId: stationId, params: params);
    return result.when(
      ok: (apiResponse) => Result.ok(
        ApiResponse<List<RefundReport>>(
          data: apiResponse?.data != null ? const RefundReportMapper().toEntityList(apiResponse!.data!) : null,
          isSuccess: apiResponse?.isSuccess,
          totalCount: apiResponse?.totalCount,
        ),
      ),
      error: (e) => Result.error(e),
    );
  }
}
