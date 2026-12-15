import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import 'dart:async';

import 'api_request_mixin.dart';

mixin PaginationMixin<T> on ApiRequestMixin {
  /// MedTable kaydırdıkça yüklediği için sayfa büyük tutulur — ilk açılışta
  /// ekran dolsun, sonraki sayfa liste bitmeden gelsin.
  int _pageSize = 50;
  int _currentPage = 1;

  List<T> _items = [];
  int _totalCount = 0;

  String _searchQuery = '';
  Timer? _searchDebounce;

  List<T> get items => _items;
  int get totalCount => _totalCount;
  int get currentPage => _currentPage;
  int get pageSize => _pageSize;
  String get searchQuery => _searchQuery;
  bool get hasSearch => _searchQuery.isNotEmpty;
  bool get isEmpty => _totalCount <= 0;
  bool get isTableLoading => isLoading(const OperationKey.fetch());

  int get totalPages => (_totalCount / _pageSize).ceil();
  bool get canGoNext => _currentPage < totalPages;
  bool get canGoPrev => _currentPage > 1;

  bool get hasDateFilter => _dateRange?.start != null || _dateRange?.end != null;

  DateTimeRange? _dateRange;
  DateTimeRange? get dateRange =>
      _dateRange ??
      DateTimeRange(
        start: _dateRange?.start ?? ServerClock.now().subtract(Duration(days: 1)),
        end: _dateRange?.end ?? ServerClock.now(),
      );

  /// Gerçekten uygulanan aralık (filtre yoksa null) — tarih seçici değeri.
  DateTimeRange? get activeDateRange => _dateRange;

  DateTime? get startDate => _dateRange?.start;
  DateTime? get endDate => _dateRange?.end;

  // ── Sonsuz kaydırma (MedTouchTable / MedDataGrid) ───────────────────────────────────────
  //
  // Yeni tablolar sayfa sayfa değil, kaydırdıkça ekleyerek yükler. Bunu
  // kullanan notifier [accumulatePages]'i true yapar; tablo `rows: items`,
  // `hasMore`, `isLoadingMore`, `onLoadMore: loadMore` ile bağlanır.
  // Filtre/tarih/arama değişince sayfa 1'e döner ve liste baştan kurulur.

  /// true → sonraki sayfalar mevcut listeye eklenir (eski MedTable için false).
  bool get accumulatePages => false;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _loadFailed = false;

  /// Son ilk-sayfa isteği başarısız oldu (tablo hata durumu için).
  bool get hasLoadError => _loadFailed;

  /// Sunucuda yüklenmemiş kayıt kaldı mı.
  bool get hasMore => _items.length < _totalCount;

  /// Sıradaki sayfayı yükleyip listeye ekler. Yükleme sürerken tekrar
  /// çağrılması yok sayılır.
  Future<void> loadMore() async {
    if (!accumulatePages || _isLoadingMore || !hasMore) return;
    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();
    try {
      await fetch();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }
  bool get canGoNext => _currentPage < totalPages;
  bool get canGoPrev => _currentPage > 1;

  bool get hasDateFilter => _dateRange?.start != null || _dateRange?.end != null;

  DateTimeRange? _dateRange;
  DateTimeRange? get dateRange =>
      _dateRange ??
      DateTimeRange(
        start: _dateRange?.start ?? ServerClock.now().subtract(Duration(days: 1)),
        end: _dateRange?.end ?? ServerClock.now(),
      );

  DateTime? get startDate => _dateRange?.start;
  DateTime? get endDate => _dateRange?.end;

  // ── Alt sınıf sözleşmesi ──────────────────────────────────────────────────
  //
  // Notifier bunu implement eder. Mevcut filtre state'ini (searchQuery + kendi
  // filtreleri: kategori, tip, tarih vs.) kullanarak fetchPagedData'yı çağırır.
  //
  //   @override
  //   Future<void> reload() => fetchPagedData(
  //     fetchMethod: (skip, take) => useCase.call(Params(
  //       skip: skip,
  //       take: take,
  //       search: searchQuery,
  //       type: _selectedCategory,
  //     )),
  //   );
  //
  Future<void> fetch();

  // ── Sayfa yönetimi (her biri otomatik reload tetikler) ────────────────────

  void setPage(int page) {
    if (page < 1 || (totalPages > 0 && page > totalPages)) return;
    if (_currentPage == page) return;
    _currentPage = page;
    notifyListeners();
    fetch();
  }

  void setPageSize(int newSize) {
    if (_pageSize == newSize) return;
    _pageSize = newSize;
    _currentPage = 1;
    notifyListeners();
    fetch();
  }

  void nextPage() {
    if (canGoNext) setPage(_currentPage + 1);
  }

  void previousPage() {
    if (canGoPrev) setPage(_currentPage - 1);
  }

  void setDateRange(DateTimeRange<DateTime>? value) {
    if (_dateRange?.start == value?.start && _dateRange?.end == value?.end) return;
    _dateRange = value;
    _currentPage = 1;
    notifyListeners();
    fetch();
  }

  void clearDateRange() => setDateRange(null);

  void search(String query, {Duration delay = const Duration(milliseconds: 400)}) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(delay, () {
      final trimmed = query.trim();
      if (_searchQuery == trimmed) {
        return;
      }
      _searchQuery = trimmed;
      _currentPage = 1;
      notifyListeners();
      fetch();
    });
  }

  void cancelSearchDebounce() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
  }

  Future<void> fetchPagedData({
    OperationKey? op,
    required Future<Result<ApiResponse<List<T>>?>> Function(int skip, int take) fetchMethod,
  }) async {
    final skip = (_currentPage - 1) * _pageSize;

    await execute(
      op ?? const OperationKey.fetch(),
      operation: () => fetchMethod(skip, _pageSize),
      onData: (apiResponse) {
        final appending = accumulatePages && _currentPage > 1;
        if (apiResponse?.isSuccess == true) {
          final page = apiResponse?.data ?? <T>[];
          _items = appending ? [..._items, ...page] : page;
          _totalCount = apiResponse?.totalCount ?? 0;
          _loadFailed = false;
        } else if (appending) {
          // Ek sayfa gelmedi: eldeki liste korunur, aynı sayfa tekrar istenebilir.
          _currentPage--;
        } else {
          _items = [];
          _totalCount = 0;
          _loadFailed = true;
        }
        notifyListeners();
      },
      onFailed: (_) async {
        if (accumulatePages && _currentPage > 1) {
          _currentPage--;
        } else {
          _items = [];
          _totalCount = 0;
          _loadFailed = true;
        }
        notifyListeners();
      },
    );
  }

  /// Kategori/tab değişiminde her şeyi sıfırlayan tek nokta.
  /// Notifier kendi filtre state'ini de sıfırladıktan sonra reload çağırır.
  void resetFilters({bool notify = true, bool resetDate = true}) {
    _searchDebounce?.cancel();
    final changed =
        _searchQuery.isNotEmpty || _currentPage != 1 || _dateRange?.start != null || _dateRange?.end != null;
    _searchQuery = '';
    if (resetDate) _dateRange = null;
    _currentPage = 1;
    if (notify && changed) notifyListeners();
  }

  @protected
  void resetPage() => _currentPage = 1;

  /// Filtre (istasyon, tür) değişince listeyi baştan kurar.
  Future<void> reloadFromStart() {
    _currentPage = 1;
    return fetch();
  }
}
