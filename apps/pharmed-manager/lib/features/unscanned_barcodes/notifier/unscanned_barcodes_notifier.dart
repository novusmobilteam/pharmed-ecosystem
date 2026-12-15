import 'package:flutter/widgets.dart';
import 'package:pharmed_manager/core/core.dart';

enum BarcodeListMode { unscanned, scanned, deleted }

class UnscannedBarcodesNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<PrescriptionItem> {
  /// Yeni tablo kaydırdıkça sonraki sayfayı ekler.
  @override
  bool get accumulatePages => true;

  final GetUnscannedBarcodesWithStationIdUseCase _getUnscannedBarcodesUseCase;
  final GetStationsUseCase _getStationsUseCase;
  final GetScannedBarcodesUseCase _getScannedBarcodesUseCase;
  final GetDeletedBarcodesUseCase _getDeletedBarcodesUseCase;
  final DeleteUnscannedBarcodeUseCase _deleteUnscannedBarcodeUseCase;
  final ScanQrCodeUseCase _scanQrCodeUseCase;
  final ToggleBarcodeWarningUseCase _toggleBarcodeWarningUseCase;

  UnscannedBarcodesNotifier({
    required GetUnscannedBarcodesWithStationIdUseCase getUnscannedBarcodesUseCase,
    required GetStationsUseCase getStationsUseCase,
    required GetScannedBarcodesUseCase getScannedBarcodesUseCase,
    required GetDeletedBarcodesUseCase getDeletedBarcodesUseCase,
    required DeleteUnscannedBarcodeUseCase deleteUnscannedBarcodeUseCase,

    required ScanQrCodeUseCase scanQrCodeUseCase,
    required ToggleBarcodeWarningUseCase toggleBarcodeWarningUseCase,
  }) : _deleteUnscannedBarcodeUseCase = deleteUnscannedBarcodeUseCase,
       _getStationsUseCase = getStationsUseCase,
       _getUnscannedBarcodesUseCase = getUnscannedBarcodesUseCase,
       _getScannedBarcodesUseCase = getScannedBarcodesUseCase,
       _getDeletedBarcodesUseCase = getDeletedBarcodesUseCase,
       _scanQrCodeUseCase = scanQrCodeUseCase,
       _toggleBarcodeWarningUseCase = toggleBarcodeWarningUseCase;

  BarcodeListMode _mode = BarcodeListMode.unscanned;
  BarcodeListMode get mode => _mode;

  // Operation Keys
  final OperationKey fetchOp = OperationKey.custom('fetch-unscanned');
  final OperationKey fetchStationsOp = OperationKey.custom('fetch-stations');
  final OperationKey scanOp = OperationKey.custom('scan-barcode');
  final OperationKey deleteOp = OperationKey.delete();
  final OperationKey toggleOp = OperationKey.custom('toggle-warning');

  // Operation status getter'ları
  bool get isFetching => isLoading(fetchOp);
  bool get isScaning => isLoading(scanOp);
  bool get isDeleting => isLoading(deleteOp);

  bool get canOpenWarning => _selectedItem != null;
  bool get canSelectItem => mode == BarcodeListMode.unscanned;

  PrescriptionItem? _selectedItem;
  PrescriptionItem? get selectedItem => _selectedItem;

  List<PrescriptionItem> _scannedBarcodes = [];
  List<PrescriptionItem> get scannedBarcodes => _scannedBarcodes;

  List<Station> _stations = [];
  List<Station> get stations => _stations;

  Station? _selectedStation;
  Station? get selectedStation => _selectedStation;

  List<PrescriptionItem> _deletedBarcodes = [];
  List<PrescriptionItem> get deletedBarcodes => _deletedBarcodes;

  List<TableSideCategory> get tableCategories => [
    ..._stations.map((s) => TableSideCategory(id: s.id.toString(), label: s.name ?? '-')),
  ];

  String get selectedCategoryId => _selectedStation?.id.toString() ?? '-1';
  int get activeIndex => !stations.contains(_selectedStation) ? 0 : stations.indexOf(_selectedStation!);

  /// Kalemin okutulması gereken kutu adedi — dialog'daki okutma alanı sayısı.
  int requiredQrCountOf(PrescriptionItem item) => item.requiredQrCount;

  /// İlacın barkodu — farklı ilacın karekodunu reddetmek için. İlaç değilse
  /// (sarf malzeme vb.) GTIN kontrolü yapılmaz.
  String? expectedGtinOf(PrescriptionItem item) => switch (item.medicine) {
    Drug(:final barcode) => barcode,
    _ => null,
  };

  set selectedItem(PrescriptionItem? value) {
    _selectedItem = value;
    notifyListeners();
  }

  String _deleteDescription = '';
  String get deleteDescription => _deleteDescription;

  set deleteDescription(String value) {
    _deleteDescription = value;
    notifyListeners();
  }

  String? _barcode;
  String? get barcode => _barcode;

  set barcode(String? value) {
    _barcode = value;
    notifyListeners();
  }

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
    fetch();
    notifyListeners();
  }

  /// Görünüm sekmesi (Okutulmayan / Okutulan / Silinen).
  void setMode(BarcodeListMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _selectedItem = null;
    notifyListeners();
    fetch();
  }

  Future<void> cycleBarcodeListMode() async {
    _mode = switch (_mode) {
      BarcodeListMode.unscanned => BarcodeListMode.scanned,
      BarcodeListMode.scanned => BarcodeListMode.deleted,
      BarcodeListMode.deleted => BarcodeListMode.unscanned,
    };
    notifyListeners();
    fetch();
  }

  @override
  Future<void> fetch() async {
    final stationId = _selectedStation?.id;
    if (stationId == null) return;

    switch (_mode) {
      case BarcodeListMode.unscanned:
        await fetchPagedData(
          op: fetchOp,
          fetchMethod: (skip, take) => _getUnscannedBarcodesUseCase.call(
            stationId: stationId,
            params: PagedQueryParams(
              skip: skip,
              take: take,
              searchQuery: searchQuery,
              startDate: startDate,
              endDate: endDate,
            ),
          ),
        );
      case BarcodeListMode.scanned:
        await fetchPagedData(
          op: fetchOp,
          fetchMethod: (skip, take) => _getScannedBarcodesUseCase.call(
            stationId: stationId,
            params: PagedQueryParams(
              skip: skip,
              take: take,
              searchQuery: searchQuery,
              startDate: startDate,
              endDate: endDate,
            ),
          ),
        );
        break;
      case BarcodeListMode.deleted:
        await fetchPagedData(
          op: fetchOp,
          fetchMethod: (skip, take) => _getDeletedBarcodesUseCase.call(
            stationId: stationId,
            params: PagedQueryParams(
              skip: skip,
              take: take,
              searchQuery: searchQuery,
              startDate: startDate,
              endDate: endDate,
            ),
          ),
        );
    }
  }

  /// QrScanDialog'un onSubmit'i. Hata dönerse dialog açık kalır; kullanıcı
  /// tekrar gönderebilir ya da iptal edebilir.
  Future<Result<void>> scanQrCode(PrescriptionItem item, List<Gs1Code> codes) async {
    if (codes.isEmpty) return const Result.ok(null);

    final result = await _scanQrCodeUseCase.call(
      ScanQrCodeParams(
        details: [
          QrCodeDetail(prescriptionDetailId: item.id ?? 0, qrCode: [for (final c in codes) c.raw]),
        ],
      ),
    );
    return result.when(ok: (_) => const Result.ok(null), error: (e) => Result.error(e));
  }

  Future<void> deleteQrCode(PrescriptionItem item, {Function(String? msg)? onFailed, VoidCallback? onSuccess}) async {
    final id = item.id ?? 0;
    await executeVoid(
      deleteOp,
      operation: () => _deleteUnscannedBarcodeUseCase.call(id, _deleteDescription),
      onFailed: (error) => onFailed?.call(error.message),
      onSuccess: () {
        _mode = BarcodeListMode.unscanned;
        fetch();
        onSuccess?.call();
      },
    );
  }

  Future<void> toggleWarning({Function(String? msg)? onFailed, Function(String? msg)? onSuccess}) async {
    final id = _selectedItem?.id ?? 0;
    await executeVoid(
      toggleOp,
      operation: () => _toggleBarcodeWarningUseCase.call(id),
      onFailed: (error) => onFailed?.call(error.message),
      onSuccess: () {
        fetch();
        onSuccess?.call('İşleminiz başarıyla tamamlandı..');
        _selectedItem = null;
      },
    );
  }
}
