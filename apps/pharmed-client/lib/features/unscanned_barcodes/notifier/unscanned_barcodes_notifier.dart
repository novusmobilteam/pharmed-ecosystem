import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/mixins/mixins.dart';
import 'package:pharmed_client/core/providers/providers.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../service_selection/notifier/active_service_notifier.dart';

final unscannedBarcodesNotifierProvider = ChangeNotifierProvider.autoDispose<UnscannedBarcodesNotifier>((ref) {
  return UnscannedBarcodesNotifier(
    getUnscannedBarcodesUseCase: ref.read(getUnscannedBarcodesUseCaseProvider),
    getStationUnscannedBarcodesUseCase: ref.read(getUnscannedBarcodesWithStationIdUseCaseProvider),
    scanQrCodeUseCase: ref.read(scanQrCodeUseCaseProvider),
    stationId: ref.read(activeServiceNotifierProvider).station?.id,
  );
});

/// Okutulmayan karekodlar (Claude Design C08): "Benim alımlarım" (oturumdaki
/// kullanıcının alımları) / "Tüm istasyon" sekmeleri, sunucu araması,
/// sonsuz kaydırma, tekli ve toplu okutma.
class UnscannedBarcodesNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<PrescriptionItem> {
  final GetUnscannedBarcodesUseCase _getUnscannedBarcodesUseCase;
  final GetUnscannedBarcodesWithStationIdUseCase _getStationUnscannedBarcodesUseCase;
  final ScanQrCodeUseCase _scanQrCodeUseCase;
  final int? _stationId;

  UnscannedBarcodesNotifier({
    required GetUnscannedBarcodesUseCase getUnscannedBarcodesUseCase,
    required GetUnscannedBarcodesWithStationIdUseCase getStationUnscannedBarcodesUseCase,
    required ScanQrCodeUseCase scanQrCodeUseCase,
    required int? stationId,
  }) : _getUnscannedBarcodesUseCase = getUnscannedBarcodesUseCase,
       _getStationUnscannedBarcodesUseCase = getStationUnscannedBarcodesUseCase,
       _scanQrCodeUseCase = scanQrCodeUseCase,
       _stationId = stationId {
    fetch();
    _fetchCounts();
  }

  final OperationKey fetchOp = OperationKey.fetch();
  final OperationKey scanOp = OperationKey.custom('scan-qr');

  @override
  bool get accumulatePages => true;

  /// İstasyon kimliği yoksa "Tüm istasyon" sekmesi gösterilmez.
  bool get canShowStationScope => _stationId != null;

  bool _stationScope = false;
  bool get stationScope => _stationScope;

  int? _mineCount;
  int? _stationCount;
  int? get mineCount => _mineCount;
  int? get stationCount => _stationCount;

  void setStationScope(bool value) {
    if (_stationScope == value || (value && _stationId == null)) return;
    _stationScope = value;
    notifyListeners();
    _restart();
  }

  /// Arama korunarak ilk sayfadan yeniden yükler.
  Future<void> _restart() async {
    if (currentPage != 1) {
      setPage(1);
    } else {
      await fetch();
    }
  }

  /// Kalemin okutulması gereken kutu adedi — dialog'daki okutma alanı sayısı.
  int requiredQrCountOf(PrescriptionItem item) => item.requiredQrCount;

  /// Kalemde toplam okutulması gereken karekod (okunmuş + eksik).
  int totalQrCountOf(PrescriptionItem item) => (item.qrCodeCount ?? 0) + item.requiredQrCount;

  /// İlacın barkodu — farklı ilacın karekodunu reddetmek için. İlaç değilse
  /// (sarf malzeme vb.) GTIN kontrolü yapılmaz.
  String? expectedGtinOf(PrescriptionItem item) => switch (item.medicine) {
    Drug(:final barcode) => barcode,
    _ => null,
  };

  Future<Result<ApiResponse<List<PrescriptionItem>>?>> _query(PagedQueryParams params) => _stationScope
      ? _getStationUnscannedBarcodesUseCase.call(params: params, stationId: _stationId!)
      : _getUnscannedBarcodesUseCase.call(params: params);

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      op: fetchOp,
      fetchMethod: (skip, take) => _query(PagedQueryParams(searchQuery: searchQuery, skip: skip, take: take)),
    );
    if (hasLoadError || hasSearch) return;
    if (_stationScope) {
      _stationCount = totalCount;
    } else {
      _mineCount = totalCount;
    }
    notifyListeners();
  }

  /// Sekme sayaçları: her kapsam için tek kayıtlık istek, yalnızca toplam.
  Future<void> _fetchCounts() async {
    if (_stationId == null) return;
    final result = await _getStationUnscannedBarcodesUseCase.call(
      params: const PagedQueryParams(skip: 0, take: 1),
      stationId: _stationId,
    );
    result.when(
      ok: (response) {
        if (response?.isSuccess == true) _stationCount = response?.totalCount ?? 0;
      },
      error: (_) {},
    );
    if (!_disposed) notifyListeners();
  }

  /// QrScanDialog'un onSubmit'i. Hata dönerse dialog açık kalır; kullanıcı
  /// tekrar gönderebilir ya da iptal edebilir.
  Future<Result<void>> submit(PrescriptionItem item, List<Gs1Code> codes) async {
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

  /// Okutma sonrası liste ve sayaçlar baştan.
  Future<void> reload() async {
    await _restart();
    await _fetchCounts();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
