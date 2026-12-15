import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/mixins/mixins.dart';
import 'package:pharmed_client/core/providers/providers.dart';
import 'package:pharmed_core/pharmed_core.dart';

final expiringItemsNotifierProvider = ChangeNotifierProvider.autoDispose<ExpiringItemsNotifier>((ref) {
  return ExpiringItemsNotifier(getExpiringStocksUseCase: ref.read(getExpiringStocksUseCaseProvider));
});

/// SKT Yaklaşan — son kullanma tarihi seçili gün penceresinde dolan stoklar.
///
/// Claude Design "Rapor – Client SKT Yaklaşan": 7 / 30 / 90 gün sekmeleri
/// (sayaçlı), dokunmatik tablo, sonsuz kaydırma.
class ExpiringItemsNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<CabinStock> {
  final GetExpiringStocksUseCase _getExpiringStocksUseCase;

  ExpiringItemsNotifier({required GetExpiringStocksUseCase getExpiringStocksUseCase})
    : _getExpiringStocksUseCase = getExpiringStocksUseCase {
    fetch();
    _fetchCounts();
  }

  /// Gün pencereleri (sekmeler).
  static const List<int> windows = [7, 30, 90];

  final OperationKey fetchOp = OperationKey.fetch();

  @override
  bool get accumulatePages => true;

  int _days = 30;
  int get days => _days;

  final Map<int, int> _counts = {};

  /// Sekme sayaçları (henüz gelmediyse null).
  int? countFor(int days) => _counts[days];

  void selectWindow(int days) {
    if (_days == days) return;
    _days = days;
    resetFilters(notify: false);
    notifyListeners();
    fetch();
  }

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      op: fetchOp,
      fetchMethod: (skip, take) => _getExpiringStocksUseCase.call(
        params: PagedQueryParams(skip: skip, take: take),
        days: _days,
      ),
    );
    // Seçili pencerenin sayacı ana listeden güncel kalsın.
    if (!hasLoadError) _counts[_days] = totalCount;
  }

  /// Sekme sayaçları: her pencere için tek kayıtlık istek, yalnızca toplam.
  Future<void> _fetchCounts() async {
    await Future.wait([
      for (final d in windows)
        _getExpiringStocksUseCase.call(params: const PagedQueryParams(skip: 0, take: 1), days: d).then((result) {
          result.when(
            ok: (response) {
              if (response?.isSuccess == true) _counts[d] = response?.totalCount ?? 0;
            },
            error: (_) {},
          );
        }),
    ]);
    if (!_disposed) notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
