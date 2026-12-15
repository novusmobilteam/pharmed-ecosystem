import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

class MaterialUsageReportNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<StockTransaction> {
  final GetStationsUseCase _getStationsUseCase;
  final GetMaterialUsagesUseCase _getMaterialUsagesUseCase;

  MaterialUsageReportNotifier({
    required GetStationsUseCase getStationsUseCase,
    required GetMaterialUsagesUseCase getMaterialUsagesUseCase,
  }) : _getStationsUseCase = getStationsUseCase,
       _getMaterialUsagesUseCase = getMaterialUsagesUseCase;

  /// Yeni rapor şablonu (MedDataGrid) sonsuz kaydırmayla yükler.
  @override
  bool get accumulatePages => true;

  OperationKey fetchStationsOp = OperationKey.fetch();
  OperationKey fetchReportsOp = OperationKey.fetch();

  List<Station> _stations = [];
  List<Station> get stations => _stations;

  Station? _selectedStation;
  Station? get selectedStation => _selectedStation;

  List<TableSideCategory> get tableCategories => [
    ..._stations.map((s) => TableSideCategory(id: s.id.toString(), label: s.name ?? '-')),
  ];

  String get selectedCategoryId => _selectedStation?.id.toString() ?? '-1';
  int get activeIndex => !stations.contains(_selectedStation) ? 0 : stations.indexOf(_selectedStation!);

  bool get isFetching => isLoading(fetchReportsOp);
  String? get statusMessage => message(fetchReportsOp);

  Future<void> getStations() async {
    await execute(
      fetchStationsOp,
      operation: () => _getStationsUseCase.call(PagedQueryParams()),
      onData: (response) {
        final data = response.data ?? [];
        _stations = data;
        if (data.isNotEmpty) {
          selectStation(data.first);
        }
      },
    );
  }

  void selectStation(Station station) {
    _selectedStation = station;
    reloadFromStart();
    notifyListeners();
  }

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      op: fetchReportsOp,
      fetchMethod: (skip, take) => _getMaterialUsagesUseCase.call(
        stationId: _selectedStation?.id ?? 0,
        PagedQueryParams(skip: skip, take: take, searchQuery: searchQuery, startDate: startDate, endDate: endDate),
      ),
    );
  }
}
