// [SWREQ-UI-INPUT-DEC-001] [SWREQ-UI-ATOM-CHK-001] [SWREQ-UI-ATOM-SEG-001]
// Yeni tasarım (Claude Design "04 · Form elemanları", #500) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Widget _host(Widget child, {MedDensity density = MedDensity.touch}) => MaterialApp(
  theme: ThemeData(extensions: [density]),
  home: Scaffold(body: Center(child: SizedBox(width: 400, child: child))),
);

BoxDecoration _fieldBox(WidgetTester tester) {
  final c = tester.widget<AnimatedContainer>(
    find.descendant(of: find.byType(MedInputDecorator), matching: find.byType(AnimatedContainer)),
  );
  return c.decoration! as BoxDecoration;
}

void main() {
  group('MedDensity', () {
    test('kiosk alanı 52 px, 16 px metin; manager 34 px, 13 px metin', () {
      expect(MedDensity.touch.inputMinHeight, 52);
      expect(MedDensity.touch.inputFontSize, 16);
      expect(MedDensity.touch.labelUpperCase, isFalse);
      expect(MedDensity.compact.inputMinHeight, 34);
      expect(MedDensity.compact.inputFontSize, 13);
      expect(MedDensity.compact.labelUpperCase, isFalse);
    });
  });

  group('MedInputDecorator', () {
    testWidgets('boşta: kiosk surface2 zemin, ince kenar, halka yok', (tester) async {
      await tester.pumpWidget(_host(const MedInputDecorator(label: 'Kullanıcı adı', child: SizedBox(height: 20))));
      final box = _fieldBox(tester);
      expect(box.color, MedColors.surface2);
      expect(box.boxShadow, isNull);
      expect(tester.getSize(find.byType(AnimatedContainer)).height, greaterThanOrEqualTo(52));
    });

    testWidgets('odakta: beyaz zemin, mavi kenar ve halka', (tester) async {
      await tester.pumpWidget(_host(const MedInputDecorator(isFocused: true, child: SizedBox(height: 20))));
      final box = _fieldBox(tester);
      expect(box.color, MedColors.surface);
      expect((box.border! as Border).top.color, MedColors.blue);
      expect(box.boxShadow, isNotNull);
    });

    testWidgets('hata: kırmızı kenar, ikonlu mesaj okunabilir kırmızı', (tester) async {
      await tester.pumpWidget(
        _host(const MedInputDecorator(errorText: 'En fazla 120 adet girilebilir', child: SizedBox(height: 20))),
      );
      expect((_fieldBox(tester).border! as Border).top.color, MedColors.red);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
      expect(tester.widget<Text>(find.text('En fazla 120 adet girilebilir')).style!.color, MedColors.redText);
    });

    testWidgets('devre dışı: surface3 zemin, soluk etiket', (tester) async {
      await tester.pumpWidget(
        _host(const MedInputDecorator(label: 'Kabin kodu', enabled: false, child: SizedBox(height: 20))),
      );
      expect(_fieldBox(tester).color, MedColors.surface3);
      expect(tester.widget<Text>(find.text('Kabin kodu')).style!.color, MedColors.text3);
    });

    testWidgets('manager: beyaz zemin, 34 px', (tester) async {
      await tester.pumpWidget(
        _host(const MedInputDecorator(child: SizedBox(height: 10)), density: MedDensity.compact),
      );
      expect(_fieldBox(tester).color, MedColors.surface);
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 34);
    });
  });

  group('MedCheckbox', () {
    testWidgets('dokununca değer tersine döner; devre dışıyken dönmez', (tester) async {
      bool? got;
      await tester.pumpWidget(_host(MedCheckbox(value: false, label: 'Tüm ilaçlar', onChanged: (v) => got = v)));
      await tester.tap(find.text('Tüm ilaçlar'));
      expect(got, isTrue);

      got = null;
      await tester.pumpWidget(
        _host(MedCheckbox(value: false, label: 'Stokta yok', enabled: false, onChanged: (v) => got = v)),
      );
      await tester.tap(find.text('Stokta yok'));
      expect(got, isNull);
      expect(tester.widget<Text>(find.text('Stokta yok')).style!.color, MedColors.text4);
    });
  });

  group('MedSegmentedButton', () {
    testWidgets('parçaya dokununca index bildirilir; kiosk kanal 52 px', (tester) async {
      int? got;
      await tester.pumpWidget(
        _host(
          MedSegmentedButton(selectedIndex: 0, labels: const ['Tümü', 'Bekleyen', 'Tamamlanan'], onChanged: (i) => got = i),
        ),
      );
      await tester.tap(find.text('Tamamlanan'));
      expect(got, 2);
      expect(tester.getSize(find.byType(MedSegmentedButton)).height, 52);
    });
  });

  group('MedDoseStepper (kiosk)', () {
    testWidgets('alt sınırda azalt kapalı, artır çalışır', (tester) async {
      double? got;
      await tester.pumpWidget(_host(MedDoseStepper(value: 0, unit: 'adet', onChanged: (v) => got = v)));
      await tester.tap(find.byIcon(PhosphorIcons.minus()));
      expect(got, isNull);
      await tester.tap(find.byIcon(PhosphorIcons.plus()));
      expect(got, 1);
    });
  });
}
