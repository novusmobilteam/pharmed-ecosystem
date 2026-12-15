// [SWREQ-UI-LAYOUT-001] [SWREQ-UI-TABLE-006] [SWREQ-UI-TABLE-002]
// Rapor ekranı parçaları (#516, #528) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('MedPageHeader: başlık, açıklama, geri ve eylemler', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var back = 0;
    await tester.pumpWidget(
      _host(
        MedPageHeader(
          title: 'İlaç Aktivite',
          subtitle: 'Hasta bazlı ilaç hareketleri',
          onBack: () => back++,
          actions: [MedButton(label: 'Yazdır', variant: MedButtonVariant.ghost, onPressed: () {})],
        ),
      ),
    );
    expect(find.text('Hasta bazlı ilaç hareketleri'), findsOneWidget);
    expect(find.text('Yazdır'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Geri'));
    expect(back, 1);
  });

  testWidgets('MedDetailPanel: satırlar, boş değer çizgi, kapat', (tester) async {
    tester.view.physicalSize = const Size(460, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var closed = 0;
    await tester.pumpWidget(
      _host(
        MedDetailPanel(
          badge: MedTableCell.badge('Alındı', tone: MedTone.info),
          title: 'Seftriakson 1 g flakon',
          subtitle: 'Mehmet Aksoy · P-0042',
          onClose: () => closed++,
          children: const [
            MedDetailRow(label: 'Doz', value: '1 flakon'),
            MedDetailRow(label: 'SKT', value: null),
            MedDetailSection(
              title: 'HAREKET GEÇMİŞİ',
              child: MedTimeline(
                items: [
                  MedTimelineItem(title: 'Kabinden alındı', subtitle: 'Ayşe Kara', time: '14:05', tone: MedTone.info),
                  MedTimelineItem(title: 'Order oluşturuldu', time: '13:20'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    expect(find.text('1 flakon'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Kabinden alındı'), findsOneWidget);
    await tester.tap(find.byType(MedIconButton));
    expect(closed, 1);
  });

  testWidgets('medFormatDateRange', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(_host(Builder(builder: (c) => (ctx = c, const SizedBox()).$2)));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    expect(medFormatDateRange(ctx, DateTimeRange(start: today, end: today), todayLabel: 'Bugün'), startsWith('Bugün · '));
    expect(
      medFormatDateRange(ctx, DateTimeRange(start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 8))),
      '1 – 8 Aralık 2026',
    );
    expect(
      medFormatDateRange(ctx, DateTimeRange(start: DateTime(2026, 11, 28), end: DateTime(2026, 12, 8))),
      '28 Kasım – 8 Aralık 2026',
    );
  });

  testWidgets('manager başlığı taşmaz; başlıkla aynı açıklama yazılmaz', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [MedDensity.compact]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('tr'),
        home: const Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [MedPageHeader(title: 'Order Edilmiş Yüklenmemiş', subtitle: 'Order Edilmiş Yüklenmemiş')],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Order Edilmiş Yüklenmemiş'), findsOneWidget);
  });

  testWidgets('arama alanında tema kenarı yok', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          inputDecorationTheme: const InputDecorationTheme(enabledBorder: OutlineInputBorder()),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('tr'),
        home: const Scaffold(body: Center(child: MedSearchField())),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration!.enabledBorder, InputBorder.none);
    expect(field.decoration!.focusedBorder, InputBorder.none);
  });
}
