// [SWREQ-UI-TABLE-004] [SWREQ-UI-TABLE-003]
// Yeni tasarım (Claude Design "Rapor – Manager tablo kiti", #509) testleri.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _Move {
  const _Move(this.id, this.type, this.drug, this.user);
  final int id;
  final String type;
  final String drug;
  final String user;
}

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData(extensions: [MedDensity.compact]),
  home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
);

final _columns = <MedColumn<_Move>>[
  MedColumn(
    id: 'type',
    title: 'İşlem türü',
    width: 150,
    sortable: true,
    filter: const MedColumnFilter(
      options: [
        MedColumnFilterOption(value: 1, label: 'Dolum', count: 118),
        MedColumnFilterOption(value: 2, label: 'Alım', count: 642),
      ],
    ),
    cellBuilder: (_, r) => MedTableCell.badge(r.type, tone: MedTone.success),
  ),
  MedColumn(id: 'drug', title: 'İlaç', sortable: true, cellBuilder: (_, r) => MedTableCell.text(r.drug)),
  MedColumn(
    id: 'user',
    title: 'Kullanıcı',
    width: 140,
    cellBuilder: (_, r) => MedTableCell.text(r.user, emphasized: false),
  ),
];

final _rows = [
  for (var i = 0; i < 5; i++) _Move(i, 'Alım', 'İlaç $i', 'Kullanıcı $i'),
];

Future<void> _size(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('başlık sıralar; Shift+tık çoklu sıralama ekler', (tester) async {
    await _size(tester);
    var sorts = <MedSort>[];
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _host(
          MedDataGrid<_Move>(
            columns: _columns,
            rows: _rows,
            rowKey: (r) => r.id,
            sorts: sorts,
            onSortChanged: (s) => setState(() => sorts = s),
          ),
        ),
      ),
    );
    await tester.tap(find.text('İlaç'));
    await tester.pump();
    expect(sorts, [const MedSort('drug')]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('İşlem türü'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(sorts, [const MedSort('drug'), const MedSort('type')]);

    // Düz tık tek sütuna döner.
    await tester.tap(find.text('İşlem türü'));
    await tester.pump();
    expect(sorts, [const MedSort('type')]);
  });

  testWidgets('huni sunucu filtresini açar; Uygula seçimi bildirir', (tester) async {
    await _size(tester);
    Map<String, Set<Object>>? filters;
    await tester.pumpWidget(
      _host(
        MedDataGrid<_Move>(
          columns: _columns,
          rows: _rows,
          rowKey: (r) => r.id,
          onFiltersChanged: (f) => filters = f,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Filtreler'));
    await tester.pumpAndSettle();
    expect(find.text('642'), findsOneWidget);
    await tester.tap(find.text('Dolum'));
    await tester.pump();
    await tester.tap(find.text('Uygula'));
    await tester.pumpAndSettle();
    expect(filters, {
      'type': {1},
    });
  });

  testWidgets('tek tık satırı, çift tık detayı açar; sağ tık menüsü çalışır', (tester) async {
    await _size(tester);
    final tapped = <int>[];
    final opened = <int>[];
    final printed = <int>[];
    await tester.pumpWidget(
      _host(
        MedDataGrid<_Move>(
          columns: _columns,
          rows: _rows,
          rowKey: (r) => r.id,
          onRowTap: (r) => tapped.add(r.id),
          onOpenDetail: (r) => opened.add(r.id),
          menuBuilder: (r) => [
            MedGridMenuItem(label: 'Satırı yazdır', shortcutLabel: 'Ctrl+P', onSelected: () => printed.add(r.id)),
          ],
        ),
      ),
    );
    await tester.tap(find.text('İlaç 1'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tapped, [1]);
    await tester.tap(find.text('İlaç 1'));
    await tester.pump();
    expect(opened, [1]);

    await tester.tap(find.text('İlaç 3'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.text('Ctrl+P'), findsOneWidget);
    await tester.tap(find.text('Satırı yazdır'));
    await tester.pumpAndSettle();
    expect(printed, [3]);
  });

  testWidgets('Ctrl ile tek tek, Shift ile aralık seçilir', (tester) async {
    await _size(tester);
    var selected = <Object>{};
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _host(
          MedDataGrid<_Move>(
            columns: _columns,
            rows: _rows,
            rowKey: (r) => r.id,
            selectable: true,
            selectedKeys: selected,
            onSelectionChanged: (s) => setState(() => selected = s),
          ),
        ),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.text('İlaç 0'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump(const Duration(milliseconds: 400));
    expect(selected, {0});

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tap(find.text('İlaç 3'));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(selected, {0, 1, 2, 3});
  });

  testWidgets('ok tuşları satır değiştirir, Enter detayı açar', (tester) async {
    await _size(tester);
    final opened = <int>[];
    await tester.pumpWidget(
      _host(
        MedDataGrid<_Move>(
          columns: _columns,
          rows: _rows,
          rowKey: (r) => r.id,
          onOpenDetail: (r) => opened.add(r.id),
        ),
      ),
    );
    await tester.tap(find.text('İlaç 0'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, [2]);
  });

  testWidgets('alt bilgi toplamı ve yüklenen sayıyı yazar', (tester) async {
    await _size(tester);
    await tester.pumpWidget(
      _host(MedDataGrid<_Move>(columns: _columns, rows: _rows, rowKey: (r) => r.id, totalCount: 1248)),
    );
    expect(find.text('1.248 kayıt · 5 yüklendi'), findsOneWidget);
    expect(find.text('Yukarı'), findsOneWidget);
  });

  testWidgets('dar alanda yatay kayar, taşma olmaz', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(MedDataGrid<_Move>(columns: _columns, rows: _rows, rowKey: (r) => r.id)));
    expect(tester.takeException(), isNull);
    expect(
      find.byWidgetPredicate((w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal),
      findsOneWidget,
    );
  });
}
