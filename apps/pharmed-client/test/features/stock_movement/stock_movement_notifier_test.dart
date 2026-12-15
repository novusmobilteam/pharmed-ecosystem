// Stok Hareket — sekme, kabin, arama ve sıralama istemcide (#520).
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/features/stock_movement/notifier/stock_movement_notifier.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show MedSort;

class _FakeUseCase implements GetStationTransactionsUseCase {
  _FakeUseCase(this.items);
  final List<StationTransaction> items;

  @override
  Future<Result<ApiResponse<List<StationTransaction>>?>> call(PagedQueryParams params) async =>
      Result.ok(ApiResponse(data: items, totalCount: items.length, isSuccess: true));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

StationTransaction _t(int id, StationTransactionType type, {String? material, String? patient, double q = 1, int cabin = 1, DateTime? at}) =>
    StationTransaction(
      id: id,
      transactionType: type,
      material: material ?? 'İlaç $id',
      patient: patient,
      protocolCode: patient == null ? null : 'P-$id',
      quantity: q,
      cabinId: cabin,
      cabinName: 'Kabin $cabin',
      transactionDate: at ?? DateTime.now().subtract(Duration(minutes: id)),
    );

Future<StockMovementNotifier> _notifier(List<StationTransaction> items) async {
  final n = StockMovementNotifier(getStationTransactionsUseCase: _FakeUseCase(items));
  await n.initialize(stationId: 1);
  return n;
}

void main() {
  final items = [
    _t(1, StationTransactionType.refill, q: 20),
    _t(2, StationTransactionType.materialPurchasing, patient: 'Mehmet Aksoy', material: 'Parasetamol'),
    _t(3, StationTransactionType.materialPurchasing, patient: 'Fatma Yılmaz', cabin: 2),
    _t(4, StationTransactionType.refundInward, patient: 'Fatma Yılmaz'),
    _t(5, StationTransactionType.wastage),
    _t(6, StationTransactionType.countConsistent),
  ];

  test('grup sayaçları ve özet kartları', () async {
    final n = await _notifier(items);
    expect(n.statOf(StockMovementGroup.all).count, 6);
    expect(n.statOf(StockMovementGroup.refill).quantity, 20);
    expect(n.statOf(StockMovementGroup.intake).patients, 2);
    expect(n.statOf(StockMovementGroup.refund).count, 1);
    expect(n.statOf(StockMovementGroup.waste).count, 1);
  });

  test('sekme tabloyu süzer, sayım yalnızca Tümü\'nde', () async {
    final n = await _notifier(items);
    n.selectGroup(StockMovementGroup.intake);
    expect(n.rows.map((t) => t.id), unorderedEquals([2, 3]));
    n.selectGroup(StockMovementGroup.all);
    expect(n.rows.length, 6);
  });

  test('kabin filtresi sayaçları da etkiler; arama Türkçe küçük harfle eşleşir', () async {
    final n = await _notifier(items);
    n.toggleCabin(2);
    expect(n.statOf(StockMovementGroup.all).count, 1);
    n.toggleCabin(2);
    n.setSearch('parasetamol');
    expect(n.rows.single.id, 2);
    expect(n.hasFilter, isTrue);
    n.clearFilters();
    expect(n.rows.length, 6);
  });

  test('varsayılan en yeni üstte; miktara göre sıralanabilir', () async {
    final n = await _notifier(items);
    expect(n.rows.first.id, 1);
    n.setSort(const MedSort('quantity', descending: true));
    expect(n.rows.first.id, 1);
    n.setSort(const MedSort('quantity'));
    expect(n.rows.last.id, 1);
  });
}
