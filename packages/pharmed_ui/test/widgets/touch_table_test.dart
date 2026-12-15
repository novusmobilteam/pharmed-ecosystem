// [SWREQ-UI-TABLE-001] [SWREQ-UI-TABLE-002] [SWREQ-UI-TABLE-003]
// Yeni tasarım (Claude Design "Rapor – Client tablo kiti", #507) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _Move {
  const _Move(this.id, this.drug, this.qty);
  final int id;
  final String drug;
  final int qty;
}

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

final _columns = <MedColumn<_Move>>[
  MedColumn(id: 'drug', title: 'İLAÇ', sortable: true, cellBuilder: (_, r) => MedTableCell.text(r.drug)),
  MedColumn(
    id: 'qty',
    title: 'MİKTAR',
    width: 120,
    align: MedColumnAlign.end,
    sortable: true,
    defaultDescending: true,
    cellBuilder: (_, r) => MedTableCell.number('${r.qty}', unit: 'adet'),
  ),
];

List<_Move> _rows(int n) => [for (var i = 0; i < n; i++) _Move(i, 'İlaç $i', i)];

void main() {
  Future<void> sized(WidgetTester tester, {double width = 1200}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('başlığa dokunmak sıralar; aynı sütunda yön değişir', (tester) async {
    await sized(tester);
    final sorts = <MedSort>[];
    Widget build(MedSort? sort) => _host(
      MedTouchTable<_Move>(
        columns: _columns,
        rows: _rows(3),
        rowKey: (r) => r.id,
        sort: sort,
        onSortChanged: sorts.add,
      ),
    );
    await tester.pumpWidget(build(null));
    await tester.tap(find.text('İLAÇ'));
    expect(sorts.last, const MedSort('drug'));

    await tester.pumpWidget(build(const MedSort('drug')));
    await tester.tap(find.text('İLAÇ'));
    expect(sorts.last, const MedSort('drug', descending: true));

    // Tarih/miktar gibi sütunlar azalan başlar.
    await tester.tap(find.text('MİKTAR'));
    expect(sorts.last, const MedSort('qty', descending: true));
  });

  testWidgets('satıra dokunmak detayı açar; alt bilgi kayıt sayısını yazar', (tester) async {
    await sized(tester);
    _Move? tapped;
    await tester.pumpWidget(
      _host(
        MedTouchTable<_Move>(
          columns: _columns,
          rows: _rows(3),
          rowKey: (r) => r.id,
          totalCount: 362,
          onRowTap: (r) => tapped = r,
        ),
      ),
    );
    await tester.tap(find.text('İlaç 1'));
    expect(tapped?.id, 1);
    expect(find.text('362 kayıttan 3 tanesi gösteriliyor'), findsOneWidget);
    expect(find.text('Başa dön'), findsOneWidget);
  });

  testWidgets('işaret kutuları: tümünü seç ve tek satır', (tester) async {
    await sized(tester);
    var selected = <Object>{};
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _host(
          MedTouchTable<_Move>(
            columns: _columns,
            rows: _rows(3),
            rowKey: (r) => r.id,
            selectable: true,
            selectedKeys: selected,
            onSelectionChanged: (s) => setState(() => selected = s),
          ),
        ),
      ),
    );
    final boxes = find.byType(MedTableCheckbox);
    expect(boxes, findsNWidgets(4));
    await tester.tap(boxes.first);
    await tester.pump();
    expect(selected, {0, 1, 2});
    await tester.tap(boxes.at(2));
    await tester.pump();
    expect(selected, {0, 2});
    expect(tester.widget<MedTableCheckbox>(boxes.first).state, MedTableCheckState.partial);
  });

  testWidgets('liste sonuna gelince sıradaki sayfa istenir', (tester) async {
    await sized(tester);
    var loads = 0;
    await tester.pumpWidget(
      _host(
        MedTouchTable<_Move>(
          columns: _columns,
          rows: _rows(40),
          rowKey: (r) => r.id,
          hasMore: true,
          onLoadMore: () => loads++,
        ),
      ),
    );
    expect(loads, 0);
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pump();
    expect(loads, greaterThan(0));
  });

  testWidgets('boş durum filtreleri temizletir, hata yeniden denetir', (tester) async {
    await sized(tester);
    var cleared = 0;
    var retried = 0;
    await tester.pumpWidget(
      _host(
        MedTouchTable<_Move>(
          columns: _columns,
          rows: const [],
          rowKey: (r) => r.id,
          onClearFilters: () => cleared++,
        ),
      ),
    );
    expect(find.text('Sonuç bulunamadı'), findsOneWidget);
    await tester.tap(find.text('Filtreleri temizle'));
    expect(cleared, 1);

    await tester.pumpWidget(
      _host(
        MedTouchTable<_Move>(
          columns: _columns,
          rows: const [],
          rowKey: (r) => r.id,
          hasError: true,
          onRetry: () => retried++,
        ),
      ),
    );
    expect(find.text('Kayıtlar alınamadı'), findsOneWidget);
    await tester.tap(find.text('Tekrar Dene'));
    expect(retried, 1);
  });

  testWidgets('footerLabel alt bilgiyi değiştirir', (tester) async {
    await sized(tester);
    await tester.pumpWidget(
      _host(
        MedTouchTable<_Move>(
          columns: _columns,
          rows: _rows(2),
          rowKey: (r) => r.id,
          footerLabel: '30 gün içinde dolacak 2 kalem',
        ),
      ),
    );
    expect(find.text('30 gün içinde dolacak 2 kalem'), findsOneWidget);
  });

  testWidgets('ilk yüklemede iskelet satırlar', (tester) async {
    await sized(tester);
    await tester.pumpWidget(
      _host(MedTouchTable<_Move>(columns: _columns, rows: const [], rowKey: (r) => r.id, isLoading: true)),
    );
    expect(find.byType(MedSkeleton), findsWidgets);
    expect(find.text('Sonuç bulunamadı'), findsNothing);
  });

  group('araç çubuğu', () {
    testWidgets('sayaçlı sekmeler, filtre sayacı ve seçim çubuğu', (tester) async {
      // Test yazı tipi (Ahem) geniş: araç çubuğu tek satıra sığsın.
      await sized(tester, width: 2000);
      var tab = 0;
      var cleared = 0;
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              MedTableToolbar(
                children: [
                  MedDateRangeButton(label: '1 – 8 Aralık 2026', onPressed: () {}),
                  MedSegmentedButton(
                    labels: const ['Tümü', 'Dolum', 'Alım'],
                    counts: const [362, 80, 150],
                    selectedIndex: 1,
                    onChanged: (i) => tab = i,
                  ),
                  const MedSearchField(),
                ],
                trailing: [MedFilterButton(activeCount: 2, onPressed: () {})],
              ),
              const SizedBox(height: 12),
              MedSelectionBar(selectedCount: 3, onClear: () => cleared++),
            ],
          ),
        ),
      );
      expect(find.text('80'), findsOneWidget);
      await tester.tap(find.text('Alım'));
      expect(tab, 2);
      expect(find.text('Filtreler'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3 kalem seçildi'), findsOneWidget);
      await tester.tap(find.text('Seçimi temizle'));
      expect(cleared, 1);
    });
  });
}
