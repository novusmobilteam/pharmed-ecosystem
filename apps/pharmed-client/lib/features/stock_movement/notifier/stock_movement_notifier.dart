import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show MedSort, MedTone;
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../core/mixins/mixins.dart';
import '../../../core/providers/providers.dart';
import 'stock_movement_summary.dart';

final stockMovementNotifierProvider = ChangeNotifierProvider.autoDispose<StockMovementNotifier>(
  (ref) => StockMovementNotifier(getStationTransactionsUseCase: ref.read(getStationTransactionsUseCaseProvider)),
);

enum StockMovementRangePreset { today, last7Days, last30Days, custom }

/// Ekrandaki işlem grupları (Claude Design "Rapor – Client Stok Hareket"
/// sekmeleri ve özet kartları). Sayım ve boşaltma yalnızca "Tümü"nde görünür.
enum StockMovementGroup {
  all([], MedTone.neutral),
  refill([StationTransactionType.refill], MedTone.info),
  intake([StationTransactionType.materialPurchasing], MedTone.success),
  refund([StationTransactionType.refund, StationTransactionType.refundInward], MedTone.warning),
  waste([StationTransactionType.wastage, StationTransactionType.destruction], MedTone.error);

  const StockMovementGroup(this.types, this.tone);
  final List<StationTransactionType> types;
  final MedTone tone;

  bool contains(StationTransactionType? type) => this == all || types.contains(type);

  /// Bir hareketin rozet grubu (sayım/boşaltma/çıkış → all, gri).
  static StockMovementGroup of(StationTransactionType? type) =>
      values.skip(1).firstWhere((g) => g.types.contains(type), orElse: () => all);
}

/// Bir grubun özet kartı değerleri.
class StockMovementGroupStat {
  const StockMovementGroupStat({required this.count, required this.quantity, required this.patients});
  final int count;
  final double quantity;
  final int patients;
}

/// Stok Hareket ekranı — istasyon hareketlerinin grafiksel sunumu.
///
/// Veri kaynağı manager'daki İstasyon Hareketleri ekranıyla aynı
/// [GetStationTransactionsUseCase]'dir. Tarih aralığı değişince sunucudan
/// yeniden çekilir; hareket tipi / kabin filtreleri istemcide uygulanır
/// (dokunmatik ekranda her dokunuşta istek atılmaz).
///
/// SWREQ-XXX (atanacak)
class StockMovementNotifier extends ChangeNotifier with ApiRequestMixin {
  StockMovementNotifier({
    required GetStationTransactionsUseCase getStationTransactionsUseCase,
    this.aggregator = const StockMovementAggregator(),
  }) : _getStationTransactionsUseCase = getStationTransactionsUseCase {
    _applyPreset(preset);
  }

  final GetStationTransactionsUseCase _getStationTransactionsUseCase;
  final StockMovementAggregator aggregator;

  /// Sayfa başına çekilecek kayıt ve toplam güvenlik sınırı.
  /// Sınır aşılırsa [isTruncated] true olur ve UI kullanıcıyı uyarır.
  static const int _pageSize = 500;
  static const int _maxRows = 10000;

  final OperationKey fetchOp = OperationKey.fetch();

  int? _stationId;

  StockMovementRangePreset _preset = StockMovementRangePreset.last7Days;
  StockMovementRangePreset get preset => _preset;

  late DateTime _rangeStart;
  late DateTime _rangeEnd;
  DateTime get rangeStart => _rangeStart;
  DateTime get rangeEnd => _rangeEnd;

  List<StationTransaction> _items = [];

  StockMovementGroup _group = StockMovementGroup.all;
  StockMovementGroup get group => _group;

  String _search = '';
  String get search => _search;

  /// Tablo sıralaması (istemcide). Varsayılan: en yeni üstte.
  MedSort _sort = const MedSort('date', descending: true);
  MedSort get sort => _sort;

  List<StationTransaction> _cabinFiltered = [];
  List<StationTransaction> _rows = [];

  /// Tabloda gösterilen hareketler: kabin + grup + arama, sıralı.
  List<StationTransaction> get rows => _rows;

  Map<StockMovementGroup, StockMovementGroupStat> _stats = {};

  /// Sekme sayaçları ve özet kartları (grup filtresinden bağımsız).
  StockMovementGroupStat statOf(StockMovementGroup group) =>
      _stats[group] ?? const StockMovementGroupStat(count: 0, quantity: 0, patients: 0);

  Set<int?> _selectedCabinIds = {};
  Set<int?> get selectedCabinIds => Set.unmodifiable(_selectedCabinIds);

  StockMovementSummary _summary = StockMovementSummary.empty;
  StockMovementSummary get summary => _summary;

  List<StockMovementCabinTotal> _availableCabins = [];

  /// Filtre chip'leri için: yüklenen aralıkta hareketi olan tüm kabinler
  /// (tip/kabin filtresinden bağımsız).
  List<StockMovementCabinTotal> get availableCabins => _availableCabins;

  bool _isTruncated = false;
  bool get isTruncated => _isTruncated;

  bool get isFetching => isLoading(fetchOp);
  bool get isFetchFailed => isFailed(fetchOp);
  String? get statusMessage => message(fetchOp);

  /// Gelen yanıtın hâlâ güncel istek için olup olmadığını ayırt eder.
  int _requestSeq = 0;

  Future<void> initialize({required int stationId}) async {
    _stationId = stationId;
    _applyPreset(_preset);
    await fetch();
  }

  Future<void> selectPreset(StockMovementRangePreset preset) async {
    if (preset == StockMovementRangePreset.custom || preset == _preset) return;
    _applyPreset(preset);
    notifyListeners();
    await fetch();
  }

  /// Hazır aralıklarda bitişi "şimdi"ye çekerek yeniden sorgular.
  Future<void> refresh() async {
    if (_preset != StockMovementRangePreset.custom) _applyPreset(_preset);
    await fetch();
  }

  Future<void> setCustomRange(DateTime start, DateTime end) async {
    _preset = StockMovementRangePreset.custom;
    _rangeStart = DateTime(start.year, start.month, start.day);
    _rangeEnd = DateTime(end.year, end.month, end.day, 23, 59, 59);
    notifyListeners();
    await fetch();
  }

  void selectGroup(StockMovementGroup group) {
    if (_group == group) return;
    _group = group;
    _recompute();
  }

  void setSearch(String value) {
    final v = value.trim();
    if (v == _search) return;
    _search = v;
    _recompute();
  }

  void setSort(MedSort sort) {
    _sort = sort;
    _recompute();
  }

  void toggleCabin(int? cabinId) {
    _selectedCabinIds = _toggled(_selectedCabinIds, cabinId);
    _recompute();
  }

  void clearFilters() {
    _group = StockMovementGroup.all;
    _selectedCabinIds = {};
    _search = '';
    _recompute();
  }

  bool get hasFilter => _group != StockMovementGroup.all || _selectedCabinIds.isNotEmpty || _search.isNotEmpty;

  Future<void> fetch() async {
    final stationId = _stationId;
    if (stationId == null) return;
    final seq = ++_requestSeq;

    await execute(
      fetchOp,
      operation: () => _fetchAll(stationId),
      onData: (items) {
        if (seq != _requestSeq) return; // eski aralığın geç gelen yanıtı
        _items = items;
        _availableCabins = aggregator.aggregate(items, rangeStart: _rangeStart, rangeEnd: _rangeEnd).byCabin;
        _isTruncated = items.length >= _maxRows;
        _recompute();
      },
    );
  }

  Future<Result<List<StationTransaction>>> _fetchAll(int stationId) async {
    final collected = <StationTransaction>[];
    var skip = 0;

    while (true) {
      final result = await _getStationTransactionsUseCase.call(
        PagedQueryParams(
          skip: skip,
          take: _pageSize,
          startDate: _rangeStart,
          endDate: _rangeEnd,
          filters: [
            Filter.inList('stationId', [stationId]),
          ],
        ),
      );

      Result<List<StationTransaction>>? failure;
      var pageLength = 0;
      var total = 0;
      result.when(
        ok: (response) {
          final data = response?.data ?? const <StationTransaction>[];
          collected.addAll(data);
          pageLength = data.length;
          total = response?.totalCount ?? 0;
        },
        error: (e) => failure = Result.error(e),
      );
      if (failure != null) return failure!;

      skip += pageLength;
      final done = pageLength < _pageSize || (total > 0 && skip >= total) || collected.length >= _maxRows;
      if (done) break;
    }

    return Result.ok(collected);
  }

  void _recompute() {
    _cabinFiltered = _items
        .where((t) => _selectedCabinIds.isEmpty || _selectedCabinIds.contains(t.cabinId))
        .toList();

    _stats = {
      for (final g in StockMovementGroup.values) g: _statFor(_cabinFiltered.where((t) => g.contains(t.transactionType))),
    };

    final grouped = _cabinFiltered.where((t) => _group.contains(t.transactionType)).toList();
    _summary = aggregator.aggregate(grouped, rangeStart: _rangeStart, rangeEnd: _rangeEnd);

    final q = _search.toLowerCase();
    _rows = q.isEmpty
        ? grouped
        : grouped.where((t) {
            bool has(String? v) => v != null && v.toLowerCase().contains(q);
            return has(t.material) || has(t.patient) || has(t.barcode) || has(t.protocolCode) || has(t.performedBy);
          }).toList();
    _rows.sort(_compare);
    notifyListeners();
  }

  int _compare(StationTransaction a, StationTransaction b) {
    final r = switch (_sort.columnId) {
      'type' => (a.transactionType?.index ?? -1).compareTo(b.transactionType?.index ?? -1),
      'material' => (a.material ?? '').toLowerCase().compareTo((b.material ?? '').toLowerCase()),
      'quantity' => (a.quantity ?? 0).compareTo(b.quantity ?? 0),
      _ => (a.transactionDate ?? DateTime(0)).compareTo(b.transactionDate ?? DateTime(0)),
    };
    return _sort.descending ? -r : r;
  }

  static StockMovementGroupStat _statFor(Iterable<StationTransaction> items) {
    var count = 0;
    var quantity = 0.0;
    final patients = <String>{};
    for (final t in items) {
      count++;
      quantity += t.quantity ?? 0;
      final p = t.protocolCode ?? t.patient;
      if (p != null && p.isNotEmpty) patients.add(p);
    }
    return StockMovementGroupStat(count: count, quantity: quantity, patients: patients.length);
  }

  void _applyPreset(StockMovementRangePreset preset) {
    _preset = preset;
    // [SWREQ-CORE-007] Sunucu/hastane saati.
    final now = ServerClock.now();
    _rangeEnd = now;
    _rangeStart = switch (preset) {
      StockMovementRangePreset.today => DateTime(now.year, now.month, now.day),
      StockMovementRangePreset.last7Days => DateTime(now.year, now.month, now.day - 6),
      StockMovementRangePreset.last30Days => DateTime(now.year, now.month, now.day - 29),
      StockMovementRangePreset.custom => _rangeStart,
    };
  }

  static Set<T> _toggled<T>(Set<T> source, T value) {
    final next = {...source};
    if (!next.remove(value)) next.add(value);
    return next;
  }
}
