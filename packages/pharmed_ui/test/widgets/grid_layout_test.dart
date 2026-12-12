// [SWREQ-UI-TABLE-005]
// MedDataGrid sütun ayarları (Claude Design "Rapor – Manager tablo kiti" madde 4–5, #511) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _Row {
  const _Row(this.id);
  final int id;
}

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData(extensions: [MedDensity.compact]),
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

final _columns = <MedColumn<_Row>>[
  MedColumn(id: 'date', title: 'Tarih', width: 150, pinned: true, hideable: false, cellBuilder: (_, r) => MedTableCell.mono('0${r.id}.12.2026')),
  MedColumn(id: 'drug', title: 'İlaç', minWidth: 200, cellBuilder: (_, r) => MedTableCell.text('İlaç ${r.id}')),
  MedColumn(id: 'qty', title: 'Miktar', width: 100, align: MedColumnAlign.end, cellBuilder: (_, r) => MedTableCell.number('${r.id}')),
  MedColumn(id: 'user', title: 'Kullanıcı', width: 140, cellBuilder: (_, r) => MedTableCell.text('K ${r.id}', emphasized: false)),
];

final _rows = [for (var i = 0; i < 4; i++) _Row(i)];

void _size(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('MedGridLayout', () {
    test('sabitler önce; sıra ve gizleme uygulanır; gizlenemez sütun kalır', () {
      const layout = MedGridLayout(order: ['user', 'drug'], hidden: {'qty', 'date'});
      expect(layout.orderedColumns(_columns).map((c) => c.id), ['date', 'user', 'drug', 'qty']);
      expect(layout.visibleColumns(_columns).map((c) => c.id), ['date', 'user', 'drug']);
    });

    test('kayıt ve okuma; bozuk kayıtta varsayılan', () {
      const layout = MedGridLayout(order: ['user'], hidden: {'qty'}, widths: {'drug': 240});
      expect(MedGridLayout.decode(layout.encode()), layout);
      expect(MedGridLayout.decode('{bozuk'), MedGridLayout.initial);
      expect(MedGridLayout.decode(null).isDefault, isTrue);
    });
  });

  testWidgets('başlık ayracı sürüklenince genişlik değişir ve bildirilir', (tester) async {
    _size(tester, 1200);
    MedGridLayout? saved;
    await tester.pumpWidget(
      _host(MedDataGrid<_Row>(columns: _columns, rows: _rows, rowKey: (r) => r.id, onLayoutChanged: (l) => saved = l)),
    );
    await tester.drag(find.byKey(const ValueKey('resize-user')), const Offset(60, 0));
    await tester.pump();
    expect(saved?.widths['user'], 200);
  });

  testWidgets('gizli sütun çizilmez; Sütunlar menüsü gizler ve varsayılana döner', (tester) async {
    _size(tester, 1200);
    var layout = const MedGridLayout(hidden: {'user'});
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _host(
          Column(
            children: [
              MedGridColumnsButton<_Row>(columns: _columns, layout: layout, onChanged: (l) => setState(() => layout = l)),
              Expanded(child: MedDataGrid<_Row>(columns: _columns, rows: _rows, rowKey: (r) => r.id, layout: layout)),
            ],
          ),
        ),
      ),
    );
    expect(find.text('K 1'), findsNothing);

    await tester.tap(find.text('Sütunlar'));
    await tester.pumpAndSettle();
    // Menüde Miktar'ın işaret kutusuna dokun → gizlenir.
    final qtyTile = find.ancestor(of: find.text('Miktar').last, matching: find.byType(Row)).first;
    await tester.tap(find.descendant(of: qtyTile, matching: find.byType(MedGridCheckbox)));
    await tester.pumpAndSettle();
    expect(layout.hidden, {'user', 'qty'});

    await tester.tap(find.text('Varsayılana dön'));
    await tester.pumpAndSettle();
    expect(layout.isDefault, isTrue);
    await tester.tapAt(const Offset(5, 690));
    await tester.pumpAndSettle();
    expect(find.text('K 1'), findsOneWidget);
  });

  testWidgets('yatay kaydırmada sabit sütun yerinde kalır', (tester) async {
    _size(tester, 520);
    await tester.pumpWidget(_host(MedDataGrid<_Row>(columns: _columns, rows: _rows, rowKey: (r) => r.id)));
    expect(tester.takeException(), isNull);
    final pinnedX = tester.getTopLeft(find.text('Tarih')).dx;
    final userX = tester.getTopLeft(find.text('Kullanıcı')).dx;

    await tester.drag(
      find.byWidgetPredicate((w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal),
      const Offset(-120, 0),
    );
    await tester.pump();

    expect(tester.getTopLeft(find.text('Tarih')).dx, pinnedX);
    expect(tester.getTopLeft(find.text('Kullanıcı')).dx, lessThan(userX));
  });
}
