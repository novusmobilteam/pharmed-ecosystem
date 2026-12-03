// [SWREQ-MGR-STATIONSTOCK-001] [IEC 62304 §5.5]
// İstasyon stok listesi: seçili istasyonun stokları, tablodan seçilen
// satırlar ve seçilenlerin yazdırılması için kullanılan hesaplanmış değerler.
//
// Kalan (remainingQuantity) ve Dolum (fillingQuantity) servisten gelir,
// istemcide hesaplanmaz.
//
// Servis seçimi istasyonun kabin tipine göre yapılır:
//  - Master kabin → CabinDrawrStock/stock/{stationId}
//  - Mobil kabin  → CabinDrawrStock/mobileStock/{stationId}
// Kabin tipi önce istasyon nesnesindeki `cabins`'ten okunur; liste boş
// gelirse istasyonun kabinleri ayrıca çekilir ve sonuç önbelleğe alınır.
//
// Sınıf: Class B

import 'package:flutter/foundation.dart';

import '../../../core/core.dart';

class StationStockListNotifier extends ChangeNotifier with ApiRequestMixin {
  final GetStationsUseCase _getStationsUseCase;
  final GetStationStocksUseCase _getStationStockUseCase;
  final GetCabinsByStationUseCase _getCabinsByStationUseCase;

  StationStockListNotifier({
    required GetStationsUseCase getStationsUseCase,
    required GetStationStocksUseCase getStationStockUseCase,
    required GetCabinsByStationUseCase getCabinsByStationUseCase,
  }) : _getStationsUseCase = getStationsUseCase,
       _getStationStockUseCase = getStationStockUseCase,
       _getCabinsByStationUseCase = getCabinsByStationUseCase;

  OperationKey fetchOp = OperationKey.custom('fetch-stocks');
  OperationKey fetchStationsOp = OperationKey.custom('fetch-stations');
  OperationKey fetchCabinsOp = OperationKey.custom('fetch-station-cabins');

  /// stationId → istasyonda mobil kabin var mı. Kabin listesi ayrıca
  /// çekilmesi gereken istasyonlar için tekrar istek atılmasını önler.
  final Map<int, bool> _isMobileByStation = {};

  /// Listelenen stoklar mobil kabin servisinden mi geldi. Mobil yanıtta
  /// yalnızca mevcut miktar olduğundan tablo max/rezerve/kalan/dolum
  /// sütunlarını bu durumda gizler.
  bool _isMobileStation = false;
  bool get isMobileStation => _isMobileStation;

  List<Station> _stations = [];
  List<Station> get stations => _stations;

  Station? _selectedStation;
  Station? get selectedStation => _selectedStation;

  List<StationStock> _items = [];
  List<StationStock> get items => _items;

  /// Tablodan seçilen satırlar — yazdırma bunları basar.
  Set<StationStock> _selected = {};

  /// Seçili satırlar, listedeki sırayla. İstasyon değişince/yenilenince
  /// listede olmayanlar düşer (tablo kendi seçimini sessizce budar).
  List<StationStock> get selectedItems => _items.where(_selected.contains).toList();

  bool get canPrint => !isFetching && selectedItems.isNotEmpty;

  bool get isFetching => areLoading([fetchOp, fetchStationsOp, fetchCabinsOp]);

  List<TableSideCategory> get tableCategories => [
    ..._stations.map((s) => TableSideCategory(id: s.id.toString(), label: s.name ?? '-')),
  ];

  String get selectedCategoryId => _selectedStation?.id.toString() ?? '-1';
  int get activeIndex => !stations.contains(_selectedStation) ? 0 : stations.indexOf(_selectedStation!);

  /// Kod: kayıttaki kod, yoksa ilacın kodu.
  static String? codeOf(StationStock s) {
    final own = s.code;
    if (own != null && own.isNotEmpty) return own;
    final medicine = s.medicine;
    return medicine is Drug ? medicine.code : null;
  }

  Future<void> getStations() async {
    await execute(
      fetchStationsOp,
      operation: () => _getStationsUseCase.call(PagedQueryParams()),
      onData: (response) {
        if (response.data != null) {
          _stations = response.data!;
        }
        if (_stations.isNotEmpty) {
          selectStation(_stations.first);
        }
        notifyListeners();
      },
    );
  }

  void selectStation(Station? station) {
    _selectedStation = station;
    _selected = {};
    _fetchStocks();
    notifyListeners();
  }

  void onSelectionChanged(Set<StationStock> selected) {
    _selected = selected;
    notifyListeners();
  }

  Future<void> _fetchStocks() async {
    final station = _selectedStation;
    final stationId = station?.id;
    if (station == null || stationId == null) return;

    final isMobile = await _resolveIsMobile(station);
    if (isMobile == null) return; // Kabin bilgisi alınamadı — hata zaten gösterildi.

    // Kabin bilgisi beklenirken istasyon değiştiyse eski isteği atma.
    if (_selectedStation?.id != stationId) return;

    await execute(
      fetchOp,
      operation: () => _getStationStockUseCase.call(stationId, isMobile: isMobile),
      onData: (stocks) {
        // Yanıt beklenirken istasyon değiştiyse eski listeyi basma.
        if (_selectedStation?.id != stationId) return;
        _isMobileStation = isMobile;
        _items = stocks;
        notifyListeners();
      },
    );
  }

  /// İstasyonun mobil kabinli olup olmadığını belirler.
  ///
  /// `null` → kabin bilgisi alınamadı; stok isteği atılmaz (yanlış servise
  /// gidip eksik/yanlış liste göstermektense hata gösterilir).
  Future<bool?> _resolveIsMobile(Station station) async {
    final stationId = station.id!;

    if (station.cabins.isNotEmpty) {
      return _hasMobileCabin(station.cabins);
    }

    final cached = _isMobileByStation[stationId];
    if (cached != null) return cached;

    bool? isMobile;
    await execute(
      fetchCabinsOp,
      operation: () => _getCabinsByStationUseCase.call(stationId),
      onData: (cabins) {
        isMobile = _hasMobileCabin(cabins);
        _isMobileByStation[stationId] = isMobile!;
      },
    );
    return isMobile;
  }

  static bool _hasMobileCabin(List<Cabin> cabins) => cabins.any((c) => c.type?.isMobile ?? false);
}
