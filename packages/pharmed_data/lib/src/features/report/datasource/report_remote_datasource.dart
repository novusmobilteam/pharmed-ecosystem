import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class ReportRemoteDataSource extends BaseRemoteDataSource {
  ReportRemoteDataSource({required super.apiManager});

  static const String _basePath = '/Report';

  @override
  String get logSwreq => 'SWREQ-DATA-REPORT-001';

  @override
  String get logUnit => 'SW-UNIT-REPORT';

  Future<Result<ApiResponse<List<CabinStockDTO>>?>> getExpiredStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/expiredMiadDate/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'miadDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(CabinStockDTO.fromJson),
    );
  }

  /// SKT Malzeme Listesi — tarih aralığı `miadDate` alanına DevExtreme filtresiyle.
  Future<Result<ApiResponse<List<CabinStockDTO>>?>> getExpiryDateStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/remainingMiadDate/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'miadDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(CabinStockDTO.fromJson),
    );
  }

  Future<Result<ApiResponse<List<StationTransactionDto>>?>> getStationTransactions({PagedQueryParams? params}) async {
    return await fetchRequest(
      path: '$_basePath/cabinStockTransaction',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      filters: params?.filters,
      dateField: 'transactionDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(StationTransactionDto.fromJson),
    );
  }

  Future<Result<List<StationTransactionStepDto>?>> getTransactionSteps(int transactionId) async {
    return await fetchRequest(
      path: '$_basePath/cabinStockTransaction/$transactionId/steps',
      parser: BaseRemoteDataSource.listParser(StationTransactionStepDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<HospitalStockDto>>?>> getHospitalStocks({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/hospitalMaterialList/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(HospitalStockDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getPatientInventory({
    PagedQueryParams? params,
    required int patientId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/patientInventory/$patientId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'prescription.prescriptionDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<StockTransactionDTO>>?>> getMaterialUsages({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/cabinStockMaterialCollect/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'transactionStartDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(StockTransactionDTO.fromJson),
    );
  }

  Future<Result<ApiResponse<List<UserAuthorizationSummaryDto>>?>> getAuthorizationSummary({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/authorizationList',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(UserAuthorizationSummaryDto.fromJson),
    );
  }

  Future<Result<UserAuthorizationDetailDto?>> getUserAuthorizationSummary(int userId) async {
    return await fetchRequest(
      path: '$_basePath/authorizationList/$userId',
      parser: BaseRemoteDataSource.singleParser(UserAuthorizationDetailDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<CabinTemperatureValueDto>>?>> getCabinTemperatures({
    PagedQueryParams? params,
    required int stationId,
    bool outOfRange = false,
  }) async {
    return await fetchRequest(
      path: '$_basePath/stationTemperatureList',
      query: {'stationId': stationId, 'onlyOutOfRange': outOfRange},
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'dateTime',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(CabinTemperatureValueDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<UnorderedLoadedMaterialDto>>?>> getUnorderedLoadedMaterials({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/unorderedLoadedMaterials',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(UnorderedLoadedMaterialDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<OrderedNotLoadedMaterialDto>>?>> getOrderedNotLoadedMaterials({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/orderedUnloadedMaterials',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      filters: params?.filters,
      dateField: 'orderDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(OrderedNotLoadedMaterialDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<OrderedLoadedMaterialDto>>?>> getOrderedLoadedMaterials({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/orderedLoadedMaterials',
      // Bu endpoint tarih aralığını DevExtreme filtresiyle değil query parametresiyle alır.
      query: {
        if (params?.startDate != null) 'startDate': params!.startDate!.toIso8601String(),
        if (params?.endDate != null) 'endDate': params!.endDate!.toIso8601String(),
      },
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(OrderedLoadedMaterialDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<StationEmptyCompartmentDto>>?>> getStationEmptyCompartments({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/stationEmptyCompartments',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(StationEmptyCompartmentDto.fromJson),
    );
  }

  /// Seçilen çekmecenin (cabinDesignId) tüm boş gözleri — sayfalama yok.
  Future<Result<ApiResponse<List<StationEmptyCompartmentDetailDto>>?>> getStationEmptyCompartmentDetails(
    int cabinDesignId,
  ) async {
    return await fetchRequest(
      path: '$_basePath/stationEmptyCompartments/details',
      query: {'cabinDesignId': cabinDesignId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(StationEmptyCompartmentDetailDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<InertMaterialDto>>?>> getInertMaterials({PagedQueryParams? params}) async {
    return await fetchRequest(
      path: '$_basePath/inertMaterial',
      // Bu endpoint tarih aralığını DevExtreme filtresiyle değil query parametresiyle alır.
      query: {
        if (params?.startDate != null) 'startDate': params!.startDate!.toIso8601String(),
        if (params?.endDate != null) 'endDate': params!.endDate!.toIso8601String(),
      },
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(InertMaterialDto.fromJson),
    );
  }

  /// Yetki Kırım raporu — istasyon ve tarih aralığı query parametresiyle gider:
  /// `/Report/authorizationBreakdownList?stationId=1&startDate=2026-11-01&endDate=2026-11-04`
  Future<Result<ApiResponse<List<AuthorizationBreakdownDto>>?>> getAuthorizationBreakdowns({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '$_basePath/authorizationBreakdownList',
      query: {
        'stationId': stationId,
        if (params?.startDate != null) 'startDate': _dateOnly(params!.startDate!),
        if (params?.endDate != null) 'endDate': _dateOnly(params!.endDate!),
      },
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(AuthorizationBreakdownDto.fromJson),
    );
  }

  /// İade raporları (#305) — dört servis aynı şemayı döner:
  /// `/Report/{patientRefundList|refundList|missingRefundList|pharmacyRefundList}?stationId=1&startDate=…&endDate=…`
  Future<Result<ApiResponse<List<RefundReportDto>>?>> getRefundReports({
    required String endpoint,
    required int stationId,
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_basePath/$endpoint',
      query: {
        'stationId': stationId,
        if (params?.startDate != null) 'startDate': _dateOnly(params!.startDate!),
        if (params?.endDate != null) 'endDate': _dateOnly(params!.endDate!),
      },
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(RefundReportDto.fromJson),
    );
  }

  /// `yyyy-MM-dd` — servis tarih aralığını gün bazında alır.
  static String _dateOnly(DateTime d) => d.toIso8601String().split('T').first;
}
