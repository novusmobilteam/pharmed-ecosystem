import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

abstract interface class IReportRepository {
  /// S.K.T Geçmiş Malzemeler
  Future<Result<ApiResponse<List<CabinStock>>?>> getExpiredStocks({PagedQueryParams? params, required int stationId});

  /// SKT Malzeme Listesi (son kullanma tarihine kalan süre)
  Future<Result<ApiResponse<List<CabinStock>>?>> getExpiryDateStocks({PagedQueryParams? params, required int stationId});

  /// İstasyon Hareketleri
  Future<Result<ApiResponse<List<StationTransaction>>?>> getStationTransactions({PagedQueryParams? params});
  Future<Result<List<StationTransactionStep>>> getTransactionSteps(int transactionId);

  /// Hastane Malzeme Listesi
  Future<Result<ApiResponse<List<HospitalStock>>?>> getHospitalStocks({
    PagedQueryParams? params,
    required int stationId,
  });

  /// Hasta Envanter Listesi
  Future<Result<ApiResponse<List<PrescriptionItem>>?>> getPatientInventory({
    PagedQueryParams? params,
    required int patientId,
  });

  /// Malzeme Kullanım Listesi
  Future<Result<ApiResponse<List<StockTransaction>>?>> getMaterialUsages({
    PagedQueryParams? params,
    required int stationId,
  });

  /// Yetki Listesi
  Future<Result<ApiResponse<List<UserAuthorizationSummary>>?>> getAuthorizationSummary({PagedQueryParams? params});
  Future<Result<UserAuthorizationDetail?>> getUserAuthorizationSummary(int userId);

  /// Kabin Isı Listesi
  Future<Result<ApiResponse<List<CabinTemperatureValue>>?>> getCabinTemperatures({
    PagedQueryParams? params,
    required int stationId,
    bool outOfRange = false,
  });

  /// Order Edilmemiş / Yüklü Malzeme
  Future<Result<ApiResponse<List<UnorderedLoadedMaterial>>?>> getUnorderedLoadedMaterials({PagedQueryParams? params});

  /// Order Edilmiş / Yüklenmemiş Malzeme
  Future<Result<ApiResponse<List<OrderedNotLoadedMaterial>>?>> getOrderedNotLoadedMaterials({PagedQueryParams? params});

  /// Order Edilmiş / Yüklü Malzeme
  Future<Result<ApiResponse<List<OrderedLoadedMaterial>>?>> getOrderedLoadedMaterials({PagedQueryParams? params});

  /// İstasyon Boş Göz Listesi
  Future<Result<ApiResponse<List<StationEmptyCompartment>>?>> getStationEmptyCompartments({PagedQueryParams? params});
  Future<Result<List<StationEmptyCompartmentDetail>>> getStationEmptyCompartmentDetails(int cabinDesignId);

  /// Hareketsiz Malzeme
  Future<Result<ApiResponse<List<InertMaterial>>?>> getInertMaterials({PagedQueryParams? params});

  /// Yetki Kırım
  Future<Result<ApiResponse<List<AuthorizationBreakdown>>?>> getAuthorizationBreakdowns({
    PagedQueryParams? params,
    required int stationId,
  });

  /// İade raporları (hasta iade, iade, eksik iade, eczaneye iade) — #305
  Future<Result<ApiResponse<List<RefundReport>>?>> getRefundReports({
    required RefundReportType type,
    required int stationId,
    PagedQueryParams? params,
  });
}
