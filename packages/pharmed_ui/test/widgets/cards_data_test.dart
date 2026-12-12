// [SWREQ-UI-ATOM-CARD-001] [SWREQ-UI-ATOM-CARD-002] [SWREQ-UI-ATOM-CARD-003]
// [SWREQ-UI-ATOM-CARD-004] [SWREQ-UI-ATOM-CARD-005]
// Yeni tasarım (Claude Design "03 · Kartlar ve veri", #498) bileşen testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

Widget _host(Widget child, {MedDensity density = MedDensity.touch}) => MaterialApp(
  theme: ThemeData(extensions: [density]),
  home: Scaffold(body: Center(child: SizedBox(width: 800, child: child))),
);

void main() {
  group('MedNavCard', () {
    testWidgets('veri durumunda değer, birim ve ok görünür; dokunma çalışır', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(
          MedNavCard(
            icon: Icons.medication,
            title: 'Yaklaşan tedaviler',
            value: '3',
            unit: 'hasta',
            caption: '· 7 kalem',
            trailing: const MedNavCardHighlight(overline: 'SIRADAKİ', value: '02:30', caption: 'Oda 312'),
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.textContaining('hasta', findRichText: true), findsOneWidget);
      expect(find.text('SIRADAKİ'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      await tester.tap(find.byType(MedNavCard));
      expect(taps, 1);
    });

    testWidgets('hata durumunda yeniden dene çalışır, kart dokunması devre dışı', (tester) async {
      var retries = 0;
      var taps = 0;
      await tester.pumpWidget(
        _host(
          MedNavCard(
            icon: Icons.medication,
            title: 'Yaklaşan tedaviler',
            state: MedNavCardState.error,
            emptyTitle: 'Veriler alınamadı',
            message: 'Sunucuya ulaşılamadı.',
            retryLabel: 'Yeniden dene',
            onRetry: () => retries++,
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('Veriler alınamadı'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      await tester.tap(find.text('Yeniden dene'));
      expect(retries, 1);
      expect(taps, 0);
    });

    testWidgets('yükleniyor durumunda iskelet çizilir', (tester) async {
      await tester.pumpWidget(
        _host(const MedNavCard(icon: Icons.medication, title: 'X', state: MedNavCardState.loading)),
      );
      expect(find.byType(MedSkeleton), findsNWidgets(4));
      expect(find.text('X'), findsNothing);
    });
  });

  group('MedMetricTile', () {
    testWidgets('veri yokken değer yerine tire', (tester) async {
      await tester.pumpWidget(
        _host(const MedMetricTile(label: 'Akü', value: '26,2', unit: 'V', state: MedMetricState.noData)),
      );
      expect(find.text('—'), findsOneWidget);
      expect(find.text('26,2'), findsNothing);
    });

    testWidgets('kritik: koyu kırmızı değer ve uyarı ikonu', (tester) async {
      await tester.pumpWidget(
        _host(const MedMetricTile(label: 'Sıcaklık', value: '27,8', unit: '°C', state: MedMetricState.critical)),
      );
      expect(tester.widget<Text>(find.text('27,8')).style!.color, MedColors.redText);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('aralıkta: uyarı ikonu yok', (tester) async {
      await tester.pumpWidget(_host(const MedMetricTile(label: 'Nem', value: '50', unit: '%')));
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
      expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    });
  });

  group('MedRangeBar', () {
    testWidgets('değer 0..1 aralığına sıkıştırılır', (tester) async {
      await tester.pumpWidget(_host(const MedRangeBar(value: 1.7)));
      expect(tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor, 1.0);
      await tester.pumpWidget(_host(const MedRangeBar(value: double.nan)));
      expect(tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor, 0.0);
    });
  });

  group('MedSectionCard', () {
    testWidgets('başlık, sağ öğe ve içerik çizilir', (tester) async {
      await tester.pumpWidget(
        _host(
          const MedSectionCard(
            title: 'Kabin durumu',
            icon: Icons.inventory_2_outlined,
            trailing: MedChip(label: 'Bağlı', style: MedChipStyle.success, dot: true, mono: false),
            child: Text('içerik'),
          ),
        ),
      );
      expect(find.text('Kabin durumu'), findsOneWidget);
      expect(find.text('Bağlı'), findsOneWidget);
      expect(find.text('içerik'), findsOneWidget);
    });
  });
}
