// [SWREQ-UI-TABLE-002] [SWREQ-UI-TABLE-004]
// Manager rapor şablonu parçaları (#522) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _Row {
  const _Row(this.name, this.qty);
  final String? name;
  final int? qty;
}

final _defs = <TableColumnDef<_Row>>[
  TableColumnDef(title: 'İlaç', displayValue: (r) => r.name),
  TableColumnDef(title: 'Miktar', numeric: true, displayValue: (r) => '${r.qty ?? ''}', sortValue: (r) => r.qty),
];

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: ThemeData(extensions: [MedDensity.compact]),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('hazır tarih aralıkları', () {
    final now = DateTime(2026, 12, 15, 10, 30);
    expect(medPresetRange(MedDateRangePreset.today, now).start, DateTime(2026, 12, 15));
    expect(medPresetRange(MedDateRangePreset.last7Days, now).start, DateTime(2026, 12, 9));
    expect(medPresetRange(MedDateRangePreset.thisMonth, now).start, DateTime(2026, 12, 1));
    final last = medPresetRange(MedDateRangePreset.lastMonth, now);
    expect(last.start, DateTime(2026, 11, 1));
    expect(last.end.day, 30);
    // Ocak → önceki yılın Aralık'ı.
    expect(medPresetRange(MedDateRangePreset.lastMonth, DateTime(2027, 1, 5)).start, DateTime(2026, 12, 1));
  });

  test('TableColumnDef köprüsü: kimlik, hiza, dışa aktarma', () {
    final cols = medColumnsFromDefs(_defs);
    expect(cols.map((c) => c.id), ['c0', 'c1']);
    expect(cols[1].align, MedColumnAlign.end);
    expect(cols[0].exportValue!(const _Row('A', 1)), 'A');
    expect(cols[0].sortable, isTrue);
  });

  test('yüklenmiş satırları sıralama; boşlar sonda', () {
    const rows = [_Row('b', 2), _Row(null, 9), _Row('a', 5), _Row('C', null)];
    expect(medSortRowsByDefs(rows, const [MedSort('c0')], _defs).map((r) => r.name), ['a', 'b', 'C', null]);
    expect(medSortRowsByDefs(rows, const [MedSort('c1', descending: true)], _defs).map((r) => r.qty), [9, 5, 2, null]);
  });

  testWidgets('tekli seçici listeden seçer; tarih alanı hazır aralık uygular', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? station;
    DateTimeRange? range;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MedToolbarSelect<String>(
                title: 'İstasyon',
                options: const ['Acil Servis', 'Yoğun Bakım'],
                labelOf: (s) => s,
                value: station,
                onChanged: (s) => setState(() => station = s),
              ),
              const SizedBox(width: 8),
              MedDateRangeField(
                value: range,
                onChanged: (r) => setState(() => range = r),
                now: () => DateTime(2026, 12, 15),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Seçin'), findsOneWidget);
    await tester.tap(find.text('Seçin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yoğun Bakım'));
    await tester.pumpAndSettle();
    expect(station, 'Yoğun Bakım');

    await tester.tap(find.text('Tüm tarihler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Son 7 gün'));
    await tester.pumpAndSettle();
    expect(range!.start, DateTime(2026, 12, 9));
    expect(find.text('9 – 15 Aralık 2026'), findsOneWidget);
  });

  testWidgets('çoklu seçici: Tümü → seçim → "2 seçili"', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var ids = <Object>{};
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => MedToolbarMultiSelect<int>(
            title: 'İstasyon',
            options: const [1, 2, 3],
            idOf: (i) => i,
            labelOf: (i) => 'İstasyon $i',
            selectedIds: ids,
            onChanged: (v) => setState(() => ids = v),
          ),
        ),
      ),
    );
    expect(find.text('Tümü'), findsOneWidget);
    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İstasyon 1'));
    await tester.tap(find.text('İstasyon 3'));
    await tester.pump();
    await tester.tap(find.text('Uygula'));
    await tester.pumpAndSettle();
    expect(ids, {1, 3});
    expect(find.text('2 seçili'), findsOneWidget);
  });
}
