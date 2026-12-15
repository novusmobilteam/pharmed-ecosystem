import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

/// [SWREQ-MGR-REPORT-REFUND-001] İade raporları — hasta iade, iade, eksik iade
/// ve eczaneye iade listeleri tek ekranda (#305).
///
/// Dört rapor aynı alanları döner; toolbar'daki ikon butonlarıyla tür
/// değiştirilir. İstasyon (tekli seçim) ve tarih aralığı tüm türlerde ortaktır
/// ve servise query parametresi olarak gider.
class RefundReportNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<RefundReport> {
  final GetStationsUseCase _getStationsUseCase;
  final GetRefundReportsUseCase _getRefundReportsUseCase;

  RefundReportNotifier({
    required GetStationsUseCase getStationsUseCase,
    required GetRefundReportsUseCase getRefundReportsUseCase,
  }) : _getStationsUseCase = getStationsUseCase,
       _getRefundReportsUseCase = getRefundReportsUseCase;

  OperationKey fetchStationsOp = OperationKey.fetch();
  OperationKey fetchReportOp = OperationKey.custom('fetch-refund-reports');

  List<Station> _stations = [];
  List<Station> get stations => _stations;

  Station? _selectedStation;
  Station? get selectedStation => _selectedStation;

  RefundReportType _type = RefundReportType.patient;
  RefundReportType get type => _type;

  List<TableSideCategory> get tableCategories => [
    ..._stations.map((s) => TableSideCategory(id: s.id.toString(), label: s.name ?? '-')),
  ];

  String get selectedCategoryId => _selectedStation?.id.toString() ?? '-1';

  bool get isFetching => isLoading(fetchReportOp);

  /// Kaydırdıkça sonraki sayfa listeye eklenir (yeni rapor şablonu).
  @override
  bool get accumulatePages => true;

  /// Tür sekmelerindeki sayılar — seçili istasyon + tarih aralığında her türün
  /// toplam kaydı (take=1 sorgularıyla). Bilinmiyorsa null.
  Map<RefundReportType, int?> _typeCounts = {};
  int? countOf(RefundReportType type) => _typeCounts[type];

  /// Sayım isteklerini nesillere ayırır: eski filtreyle gelen yanıt yok sayılır.
  int _countGeneration = 0;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> getStations() async {
    await execute(
      fetchStationsOp,
      operation: () => _getStationsUseCase.call(PagedQueryParams()),
      onData: (response) {
        _stations = response.data ?? [];
        notifyListeners();
        if (_stations.isNotEmpty) selectStation(_stations.first);
      },
    );
  }

  void selectStation(Station station) {
    if (_selectedStation?.id == station.id && items.isNotEmpty) return;
    _selectedStation = station;
    notifyListeners();
    // Tablo varsayılan aralığı (dateRange) gösterir; ilk sorgu da aynı
    // aralıkla gitsin diye aralık açıkça set edilir (setDateRange fetch tetikler).
    if (startDate == null && endDate == null) {
      setDateRange(dateRange);
    } else {
      reloadFromStart();
    }
  }

  /// Rapor türünü değiştirir; istasyon ve tarih aralığı korunur.
  void selectType(RefundReportType type) {
    if (_type == type) return;
    _type = type;
    notifyListeners();
    reloadFromStart();
  }

  @override
  Future<void> fetch() async {
    final stationId = _selectedStation?.id;
    if (stationId == null) return;
    // İlk sayfa = filtre değişti → sekme sayıları da tazelenir (tür değişimi hariç
    // sayılar değişmez ama ucuz; ayrı takip yerine burada tutulur).
    if (currentPage == 1) _refreshCounts(stationId);
    await fetchPagedData(
      op: fetchReportOp,
      fetchMethod: (skip, take) => _getRefundReportsUseCase.call(
        type: _type,
        stationId: stationId,
        PagedQueryParams(skip: skip, take: take, searchQuery: searchQuery, startDate: startDate, endDate: endDate),
      ),
    );
  }

  Future<void> _refreshCounts(int stationId) async {
    final generation = ++_countGeneration;
    final params = PagedQueryParams(skip: 0, take: 1, startDate: startDate, endDate: endDate);
    final results = await Future.wait([
      for (final t in RefundReportType.values)
        _getRefundReportsUseCase.call(type: t, stationId: stationId, params),
    ]);
    if (_disposed || generation != _countGeneration) return;
    _typeCounts = {
      for (var i = 0; i < RefundReportType.values.length; i++)
        RefundReportType.values[i]: switch (results[i]) {
          Ok(value: final r?) when r.isSuccess == true => r.totalCount,
          _ => null,
        },
    };
    notifyListeners();
  }
}
