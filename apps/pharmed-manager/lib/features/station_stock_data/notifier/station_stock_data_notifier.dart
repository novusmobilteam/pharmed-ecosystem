import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

/// İstasyon Stok Veri ekranına özel [MedicineAssignment] okuma yardımcıları.
///
/// ⚠️ VARSAYIM: `stockQuantity` alan adı MedicineAssignment entity'sindeki
/// güncel stok alanına göre güncellenmeli. Entity'ye stok erişimi yalnızca
/// burada yapılır.
extension StationStockAssignmentX on MedicineAssignment {
  num? get currentStock => totalQuantity;

  /// Güncel stokun maksimum miktara oranı (0.5 = %50).
  ///
  /// Stok ve maksimum backend'de aynı birimde tutulduğu için oran
  /// birimden bağımsızdır. 1'in üzerindeki değerler kırpılmaz; maksimumun
  /// aşıldığı görülebilsin. Maksimum tanımsız veya sıfırsa `null` döner.
  double? get fillRatio {
    final stock = currentStock;
    final max = maxQuantity;
    if (stock == null || max <= 0) return null;
    return stock / max;
  }
}

/// Mobil kabin gözünün 1 tabanlı konumu: çekmece · satır · sütun. [#418]
typedef MobileCellLocation = ({int drawer, int row, int column});

/// İstasyon Stok Veri ekranı.
///
/// Seçili kabin tipine göre iki moddan biri çalışır [#418]:
/// - **Master (ve diğer ilaç bazlı kabinler):** `CabinDrawrQuantity/cabinInMaterials/{id}`
///   → [assignments] (ilaç stokları), panel [groups] ile çizilir.
/// - **Mobil kabin:** `CabinMobileDrawrQuantity/cabin/{id}` → [bedAssignments]
///   (göz → hasta + gözdeki ilaçlar), panel [mobileSlots] ile çizilir.
///
/// Panelde bir göz seçilince o göze ait kayıtlar tabloda vurgulanır ve
/// listenin başına alınır.
class StationStockDataNotifier extends ChangeNotifier with ApiRequestMixin {
  StationStockDataNotifier({
    required GetStationsUseCase getStationsUseCase,
    required GetCabinsByStationUseCase getCabinsByStationUseCase,
    required GetCabinAssignmentsWithCabinUseCase getCabinAssignmentsUseCase,
    required GetCabinBedAssignmentsUseCase getCabinBedAssignmentsUseCase,
    required GetCabinVisualizerDataUseCase getCabinVisualizerDataUseCase,
  }) : _getStationsUseCase = getStationsUseCase,
       _getCabinsByStationUseCase = getCabinsByStationUseCase,
       _getCabinAssignmentsUseCase = getCabinAssignmentsUseCase,
       _getCabinBedAssignmentsUseCase = getCabinBedAssignmentsUseCase,
       _getCabinVisualizerDataUseCase = getCabinVisualizerDataUseCase;

  final GetStationsUseCase _getStationsUseCase;
  final GetCabinsByStationUseCase _getCabinsByStationUseCase;
  final GetCabinAssignmentsWithCabinUseCase _getCabinAssignmentsUseCase;
  final GetCabinBedAssignmentsUseCase _getCabinBedAssignmentsUseCase;
  final GetCabinVisualizerDataUseCase _getCabinVisualizerDataUseCase;

  static const _cabinPrefix = 'cabin-';

  final OperationKey _getStationsOp = OperationKey.custom('fetch-stations');
  final OperationKey _getAssignmentsOp = OperationKey.custom('fetch-cabin-stock');
  final OperationKey _getVisualizerOp = OperationKey.custom('fetch-cabin-visualizer');

  List<Station> _stations = [];

  final Map<int, List<Cabin>> _cabinsByStationId = {};
  List<Cabin> cabinsOf(int stationId) => _cabinsByStationId[stationId] ?? const [];

  List<MedicineAssignment> _assignments = [];

  /// Panel için ham liste (sıralama/vurgu yok).
  List<MedicineAssignment> get assignments => _assignments;

  /// Tablo için: seçili göze ait kayıtlar başa alınır.
  List<MedicineAssignment> get tableAssignments => _selectedFirst(_assignments, isAssignmentSelected);

  List<DrawerGroup> _groups = [];
  List<DrawerGroup> get groups => _groups;

  // ── Mobil kabin [#418] ──────────────────────────────────────────────────
  List<BedAssignment> _bedAssignments = [];
  List<BedAssignment> get bedAssignments => _bedAssignments;

  /// Tablo için: göz konumuna göre sıralı, seçili göz başta.
  List<BedAssignment> get tableBedAssignments => _selectedFirst(_bedAssignments, isBedAssignmentSelected);

  List<MobileDrawerSlot> _mobileSlots = [];
  List<MobileDrawerSlot> get mobileSlots => _mobileSlots;

  /// Çekmece (slot) bazlı arıza durumu — panelde arızalı çekmece boyanır.
  Map<int, CabinWorkingStatus> _mobileSlotStatus = {};
  Map<int, CabinWorkingStatus> get mobileSlotStatus => _mobileSlotStatus;

  Map<int, MobileCellLocation> _cellLocations = {};
  MobileCellLocation? cellLocationOf(int? cellId) => cellId == null ? null : _cellLocations[cellId];

  // ── Seçim ───────────────────────────────────────────────────────────────
  /// Master: seçili [DrawerUnit.id]; mobil: seçili [MobileDrawerCell.id].
  int? _selectedUnitId;
  int? get selectedUnitId => _isMobile ? null : _selectedUnitId;

  int? _selectedCellId;
  int? get selectedCellId => _isMobile ? _selectedCellId : null;

  int? _selectedCabinId;
  int? get selectedCabinId => _selectedCabinId;

  bool _isMobile = false;

  /// Seçili kabin mobil kabin mi — ekran tablo/panel modunu buna göre seçer.
  bool get isMobileCabin => _isMobile;

  String? get selectedCategoryId => _selectedCabinId != null ? '$_cabinPrefix$_selectedCabinId' : null;

  /// Yalnızca ilk istasyon listesi yüklenirken true; ekran genelindeki
  /// loading için kullanılır. Kabin değişiminde tüm ekran kilitlenmez.
  bool get isInitializing => isLoading(_getStationsOp);

  /// Seçili kabinin stok ve görsel verisi yüklenirken true.
  bool get isFetching => areLoading([_getAssignmentsOp, _getVisualizerOp]);

  List<TableSideCategory> get sideCategories {
    return _stations.map((station) {
      final cabins = cabinsOf(station.id!);
      return TableSideCategory(
        id: 'station-${station.id}',
        label: station.name ?? '',
        count: cabins.length,
        children: cabins
            .map(
              (cabin) => TableSideCategory(
                id: '$_cabinPrefix${cabin.id}',
                label: cabin.name ?? '',
                subtitle: '${cabin.type?.label}',
              ),
            )
            .toList(),
      );
    }).toList();
  }

  Future<void> init() async {
    await _fetchStations();
    await Future.wait(_stations.map(_fetchCabinsForStation));
  }

  Future<void> _fetchStations() async {
    await execute(
      _getStationsOp,
      operation: () => _getStationsUseCase.call(const PagedQueryParams()),
      onData: (response) {
        _stations = response.data ?? [];
        notifyListeners();
      },
    );
  }

  Future<void> _fetchCabinsForStation(Station station) async {
    final stationId = station.id;
    if (stationId == null) return;
    await execute(
      OperationKey.custom('fetch-cabins-$stationId'),
      operation: () => _getCabinsByStationUseCase.call(stationId),
      onData: (data) {
        _cabinsByStationId[stationId] = data;
        // İstasyonlar paralel yüklendiği için ilk yanıt dönen istasyonun
        // ilk kabini seçilir (atama ekranıyla aynı davranış).
        final firstCabinId = data.firstOrNull?.id;
        if (_selectedCabinId == null && firstCabinId != null) {
          _selectedCabinId = firstCabinId;
          unawaited(_fetchCabinData(firstCabinId));
        }
        notifyListeners();
      },
    );
  }

  void selectCategory(String id) {
    // İstasyon satırları yalnızca grup başlığıdır; sadece kabin seçimi veri çeker.
    if (!id.startsWith(_cabinPrefix)) return;
    final cabinId = int.tryParse(id.substring(_cabinPrefix.length));
    if (cabinId == null || cabinId == _selectedCabinId) return;

    _selectedCabinId = cabinId;
    _clearCabinData();
    notifyListeners();
    unawaited(_fetchCabinData(cabinId));
  }

  void _clearCabinData() {
    _assignments = [];
    _groups = [];
    _bedAssignments = [];
    _mobileSlots = [];
    _mobileSlotStatus = {};
    _cellLocations = {};
    _selectedUnitId = null;
    _selectedCellId = null;
    _isMobile = _findCabin(_selectedCabinId ?? -1)?.type == CabinType.mobile;
  }

  // ── Göz seçimi [#418] ───────────────────────────────────────────────────

  /// Master panelde göze tıklandı. Aynı göze tekrar tıklamak ya da boş göze
  /// tıklamak seçimi kaldırır.
  void selectMasterUnit(DrawerUnit unit, {required bool isEmpty}) {
    final id = unit.id;
    _selectedUnitId = (isEmpty || id == null || id == _selectedUnitId) ? null : id;
    notifyListeners();
  }

  /// Mobil panelde göze tıklandı. Aynı göze tekrar tıklamak ya da boş göze
  /// tıklamak seçimi kaldırır.
  void selectMobileCell(MobileDrawerCell cell, {required bool isEmpty}) {
    _selectedCellId = (isEmpty || cell.id == _selectedCellId) ? null : cell.id;
    notifyListeners();
  }

  bool isAssignmentSelected(MedicineAssignment a) =>
      selectedUnitId != null && a.cabinDrawerId == selectedUnitId;

  bool isBedAssignmentSelected(BedAssignment a) => selectedCellId != null && a.cellId == selectedCellId;

  /// Seçili kayıtları sırasını koruyarak başa alır; seçim yoksa listeyi
  /// olduğu gibi döner.
  static List<T> _selectedFirst<T>(List<T> items, bool Function(T) isSelected) {
    final selected = items.where(isSelected).toList();
    if (selected.isEmpty) return items;
    return [...selected, ...items.where((e) => !isSelected(e))];
  }

  Future<void> refresh() async {
    final cabinId = _selectedCabinId;
    if (cabinId == null) return;
    await _fetchCabinData(cabinId);
  }

  Cabin? _findCabin(int cabinId) => _cabinsByStationId.values.expand((c) => c).firstWhereOrNull((c) => c.id == cabinId);

  /// Stok ve kabin görselini paralel çeker. Hızlı kabin değişiminde geç
  /// dönen eski yanıtın yeni seçimin verisinin üzerine yazılması,
  /// `cabinId != _selectedCabinId` kontrolüyle engellenir.
  Future<void> _fetchCabinData(int cabinId) async {
    final cabin = _findCabin(cabinId);
    if (cabin == null) return;

    _isMobile = cabin.type == CabinType.mobile;
    if (_isMobile) return _fetchMobileCabinData(cabin, cabinId);

    await Future.wait([
      execute(
        _getAssignmentsOp,
        operation: () => _getCabinAssignmentsUseCase.call(cabinId),
        onData: (data) {
          if (cabinId != _selectedCabinId) return;
          _assignments = data;
          notifyListeners();
        },
      ),
      execute(
        _getVisualizerOp,
        operation: () =>
            _getCabinVisualizerDataUseCase.call(cabin: cabin, deviceMode: CabinType.master, forceRefresh: true),
        onData: (data) {
          if (cabinId != _selectedCabinId) return;
          _groups = data.groups;
          notifyListeners();
        },
      ),
    ]);
  }

  /// [#418] Mobil kabin: göz → hasta atamaları ve kabinin satır/göz yapısı.
  /// Master kabin görseli (`/CabinDesign/cabinDrawr`) mobil kabinde her satırı
  /// tek göz gibi gösterdiği için mobil görsel (`drawCabinMobile`) kullanılır.
  Future<void> _fetchMobileCabinData(Cabin cabin, int cabinId) async {
    await Future.wait([
      execute(
        _getAssignmentsOp,
        operation: () => _getCabinBedAssignmentsUseCase.call(cabinId),
        onData: (data) {
          if (cabinId != _selectedCabinId) return;
          _bedAssignments = data;
          _sortBedAssignments();
          notifyListeners();
        },
      ),
      execute(
        _getVisualizerOp,
        operation: () =>
            _getCabinVisualizerDataUseCase.call(cabin: cabin, deviceMode: CabinType.mobile, forceRefresh: true),
        onData: (data) {
          if (cabinId != _selectedCabinId) return;
          _mobileSlots = data.mobileSlots;
          _mobileSlotStatus = {
            for (final v in data.slots.whereType<MobileSlotVisual>())
              if (v.workingStatus != null) v.slotId: v.workingStatus!,
          };
          _cellLocations = _buildCellLocations(_mobileSlots);
          _sortBedAssignments();
          notifyListeners();
        },
      ),
    ]);
  }

  /// Göz id → (çekmece, satır, sütun). Mapper slotları `orderNumber`, satırları
  /// `orderNo`, gözleri `stepNo` ile sıralı verir — panelde çizilen sırayla aynı.
  static Map<int, MobileCellLocation> _buildCellLocations(List<MobileDrawerSlot> slots) {
    final map = <int, MobileCellLocation>{};
    for (final (si, slot) in slots.indexed) {
      for (final (ri, unit) in slot.units.indexed) {
        for (final (ci, cell) in unit.cells.indexed) {
          map[cell.id] = (drawer: si + 1, row: ri + 1, column: ci + 1);
        }
      }
    }
    return map;
  }

  /// Tabloyu göz konumuna göre sıralar; konumu bilinmeyenler sona.
  void _sortBedAssignments() {
    int key(BedAssignment a) {
      final loc = cellLocationOf(a.cellId);
      if (loc == null) return 1 << 30;
      return loc.drawer * 10000 + loc.row * 100 + loc.column;
    }

    _bedAssignments = [..._bedAssignments]..sort((a, b) => key(a).compareTo(key(b)));
  }
}

