// [SWREQ-UI-TABLE-001] Sonsuz kaydırmalı tablolar için sayfa ekleme (#516).
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/mixins/api_request_mixin.dart';
import 'package:pharmed_client/core/mixins/pagination_mixin.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class _Host extends ChangeNotifier with ApiRequestMixin, PaginationMixin<int> {
  _Host({required this.accumulate, this.total = 120});

  final bool accumulate;
  final int total;
  bool failNext = false;
  final calls = <(int, int)>[];

  @override
  bool get accumulatePages => accumulate;

  @override
  Future<void> fetch() => fetchPagedData(
    fetchMethod: (skip, take) async {
      calls.add((skip, take));
      if (failNext) {
        failNext = false;
        return Result.error(CustomException(message: 'test'));
      }
      final page = [for (var i = skip; i < skip + take && i < total; i++) i];
      return Result.ok(ApiResponse(data: page, totalCount: total, isSuccess: true));
    },
  );
}

void main() {
  test('accumulatePages: sonraki sayfa listeye eklenir, hasMore biter', () async {
    final host = _Host(accumulate: true);
    await host.fetch();
    expect(host.items.length, 50);
    expect(host.hasMore, isTrue);

    await host.loadMore();
    expect(host.items.length, 100);
    expect(host.items[50], 50);

    await host.loadMore();
    expect(host.items.length, 120);
    expect(host.hasMore, isFalse);

    // Daha fazla kayıt yok: istek atılmaz.
    final before = host.calls.length;
    await host.loadMore();
    expect(host.calls.length, before);
  });

  test('ek sayfa hatasında eldeki liste korunur, aynı sayfa yeniden istenir', () async {
    final host = _Host(accumulate: true);
    await host.fetch();
    host.failNext = true;
    await host.loadMore();
    expect(host.items.length, 50);
    expect(host.hasLoadError, isFalse);

    await host.loadMore();
    expect(host.calls.last, (50, 50));
    expect(host.items.length, 100);
  });

  test('ilk sayfa hatası tablo hata durumunu açar', () async {
    final host = _Host(accumulate: true)..failNext = true;
    await host.fetch();
    expect(host.items, isEmpty);
    expect(host.hasLoadError, isTrue);
  });

  test('eski MedTable düzeni (accumulatePages false) sayfayı değiştirir', () async {
    final host = _Host(accumulate: false);
    await host.fetch();
    host.setPage(2);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(host.items.first, 50);
    expect(host.items.length, 50);
    await host.loadMore();
    expect(host.currentPage, 2);
  });
}
