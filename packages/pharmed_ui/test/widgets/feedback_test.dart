// [SWREQ-UI-FEEDBACK-001] [SWREQ-UI-FEEDBACK-002] [SWREQ-UI-FEEDBACK-003]
// [SWREQ-UI-FEEDBACK-004] [SWREQ-UI-FEEDBACK-005]
// Yeni tasarım (Claude Design "05 · Yapı ve geri bildirim", #502) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

Widget _host(Widget child, {MedDensity density = MedDensity.touch}) => MaterialApp(
  theme: ThemeData(extensions: [density]),
  home: Scaffold(body: Center(child: SizedBox(width: 900, child: child))),
);

void main() {
  testWidgets('MedBanner: başlık, açıklama ve eylem', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        MedBanner(
          title: 'Kabin bağlantısı kesildi',
          message: 'Çekmeceler açılamaz.',
          tone: MedTone.error,
          actionLabel: 'Yeniden dene',
          onAction: () => taps++,
        ),
      ),
    );
    expect(find.text('Çekmeceler açılamaz.'), findsOneWidget);
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    await tester.tap(find.text('Yeniden dene'));
    expect(taps, 1);
  });

  testWidgets('MedToast: koyu zemin, beyaz metin, eylem', (tester) async {
    var undo = 0;
    await tester.pumpWidget(
      _host(MedToast(message: 'İlaç alımı kaydedildi', tone: MedTone.success, actionLabel: 'Geri al', onAction: () => undo++)),
    );
    expect(tester.widget<Text>(find.text('İlaç alımı kaydedildi')).style!.color, Colors.white);
    await tester.tap(find.text('Geri al'));
    expect(undo, 1);
  });

  testWidgets('MedAlertDialog: iki eylem, ana eylem sağda', (tester) async {
    var confirmed = 0;
    var cancelled = 0;
    await tester.pumpWidget(
      _host(
        MedAlertDialog(
          title: 'Çekmece açık kaldı',
          message: 'B-03 çekmecesi hâlâ açık.',
          tone: MedTone.warning,
          cancelLabel: 'Vazgeç',
          onCancel: () => cancelled++,
          confirmLabel: 'Düzelt',
          onConfirm: () => confirmed++,
        ),
      ),
    );
    final cancelX = tester.getCenter(find.text('Vazgeç')).dx;
    final confirmX = tester.getCenter(find.text('Düzelt')).dx;
    // Test fontu (Ahem) geniş olduğundan kısa etiketler: iki buton tek satırda kalır.
    expect(confirmX, greaterThan(cancelX));
    await tester.tap(find.text('Vazgeç'));
    await tester.tap(find.text('Düzelt'));
    expect((cancelled, confirmed), (1, 1));
  });

  testWidgets('MedStepIndicator: tamamlanan tik, aktif numara', (tester) async {
    await tester.pumpWidget(
      _host(const MedStepIndicator(steps: ['Kabin seçimi', 'Çekmece tarama', 'Tasarım', 'Onay'], currentIndex: 2)),
    );
    expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('MedListTile: kiosk en az 72 px, seçiliyken mavi zemin, dokunma', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        MedListTile(
          title: 'Mehmet Aksoy',
          subtitle: 'P-0042 · Oda 312',
          initials: 'MA',
          selected: true,
          onTap: () => taps++,
        ),
      ),
    );
    final box = tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
    expect(box.color, MedColors.blueLight);
    expect(tester.getSize(find.byType(AnimatedContainer)).height, greaterThanOrEqualTo(72));
    await tester.tap(find.text('Mehmet Aksoy'));
    expect(taps, 1);
  });
}
