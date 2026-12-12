// [SWREQ-UI-ORG-KB-001] [SWREQ-UI-INPUT-NUMPAD-001]
// Yeni tasarım (Claude Design "07 · Ekran klavyesi", "08 · Sayısal tuş takımı", #504) testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('Türkçe büyük harf', () {
    test('i → İ, ı → I, diğerleri standart', () {
      expect(medTurkishUpper('i'), 'İ');
      expect(medTurkishUpper('ı'), 'I');
      expect(medTurkishUpper('ş'), 'Ş');
      expect(medTurkishUpper('a'), 'A');
    });
  });

  group('MedKeyboardController', () {
    late MedKeyboardController kb;
    late TextEditingController text;

    setUp(() {
      kb = MedKeyboardController(doubleTapWindow: const Duration(seconds: 5));
      text = TextEditingController();
      kb.show(controller: text, focusNode: FocusNode(), label: 'Hasta ara');
    });

    test('shift tek harften sonra kapanır', () {
      kb.toggleShift();
      expect(kb.shiftState, MedShiftState.once);
      kb.pressChar('i');
      kb.pressChar('i');
      expect(text.text, 'İi');
      expect(kb.shift, isFalse);
    });

    test('çift dokunuş Caps Lock olur; harfler büyük kalır', () {
      kb.toggleShift();
      kb.toggleShift();
      expect(kb.capsLock, isTrue);
      kb.pressChar('ı');
      kb.pressChar('i');
      expect(text.text, 'Iİ');
      kb.toggleShift();
      expect(kb.shiftState, MedShiftState.off);
    });

    test('silme ve temizleme; Enter klavyeyi kapatır', () {
      for (final c in ['a', 'b', 'c']) {
        kb.pressChar(c);
      }
      kb.pressChar('backspace');
      expect(text.text, 'ab');
      kb.clear();
      expect(text.text, isEmpty);
      kb.pressChar('enter');
      expect(kb.visible, isFalse);
    });
  });

  group('MedOnScreenKeyboard', () {
    testWidgets('tuşa dokunmak yazar, önizleme gösterir, Kapat gizler', (tester) async {
      tester.view.physicalSize = const Size(1728, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final kb = MedKeyboardController();
      final text = TextEditingController();
      await tester.pumpWidget(
        _host(Align(alignment: Alignment.bottomCenter, child: MedOnScreenKeyboard(controller: kb))),
      );
      kb.show(controller: text, focusNode: FocusNode(), label: 'Hasta ara');
      await tester.pumpAndSettle();

      expect(find.text('Hasta ara'), findsOneWidget);
      await tester.tap(find.text('q'));
      await tester.tap(find.text('ş'));
      await tester.pump();
      expect(text.text, 'qş');
      expect(find.text('qş'), findsOneWidget);

      await tester.tap(find.text('?123'));
      await tester.pump();
      expect(find.text('₺'), findsOneWidget);

      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(kb.visible, isFalse);
      expect(find.text('₺'), findsNothing);
    });

    testWidgets('şifre alanında girilen gizli, Göster ile açılır', (tester) async {
      tester.view.physicalSize = const Size(1728, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final kb = MedKeyboardController();
      final text = TextEditingController(text: 'abc');
      await tester.pumpWidget(_host(MedOnScreenKeyboard(controller: kb)));
      kb.show(
        controller: text,
        focusNode: FocusNode(),
        label: 'Şifre',
        inputType: MedKeyboardInputType.password,
      );
      await tester.pumpAndSettle();
      expect(find.text('•••'), findsOneWidget);
      await tester.tap(find.text('Göster'));
      await tester.pump();
      expect(find.text('abc'), findsOneWidget);
    });
  });

  group('MedNumpad', () {
    Future<TextEditingController> pumpPad(
      WidgetTester tester, {
      MedNumpadKind kind = MedNumpadKind.integer,
      num? min,
      num? max,
      ValueChanged<String>? onSubmit,
    }) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = TextEditingController();
      await tester.pumpWidget(
        _host(
          Center(
            child: MedNumpad(
              controller: c,
              label: 'Dolum',
              unit: 'adet',
              kind: kind,
              min: min,
              max: max,
              onSubmit: onSubmit ?? (_) {},
            ),
          ),
        ),
      );
      return c;
    }

    testWidgets('sınır metni; sınır aşılınca hata ve Onayla pasif', (tester) async {
      String? submitted;
      final c = await pumpPad(tester, min: 0, max: 32, onSubmit: (v) => submitted = v);
      expect(find.text('Min 0 · Maks 32'), findsOneWidget);

      await tester.tap(find.text('4'));
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(c.text, '45');
      expect(find.text('En fazla 32 girilebilir'), findsOneWidget);
      await tester.tap(find.text('Onayla'));
      expect(submitted, isNull);

      await tester.tap(find.byIcon(PhosphorIcons.backspace()));
      await tester.pump();
      await tester.tap(find.text('Onayla'));
      expect(submitted, '4');
    });

    testWidgets('ondalıkta virgül gösterilir, nokta ile döner', (tester) async {
      String? submitted;
      final c = await pumpPad(tester, kind: MedNumpadKind.decimal, onSubmit: (v) => submitted = v);
      await tester.tap(find.text('2'));
      await tester.tap(find.text(','));
      await tester.tap(find.text(','));
      await tester.tap(find.text('5'));
      await tester.pump();
      expect(c.text, '2,5');
      await tester.tap(find.text('Onayla'));
      expect(submitted, '2.5');
    });

    testWidgets('SKT maskesi AA.YYYY', (tester) async {
      String? submitted;
      final c = await pumpPad(tester, kind: MedNumpadKind.monthYear, onSubmit: (v) => submitted = v);
      for (final d in ['0', '7', '2', '0', '2', '7', '9']) {
        await tester.tap(find.text(d).first);
      }
      await tester.pump();
      expect(c.text, '07.2027');
      await tester.tap(find.text('Onayla'));
      expect(submitted, '07.2027');
    });

    testWidgets('Temizle alanı boşaltır', (tester) async {
      final c = await pumpPad(tester);
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('Temizle'));
      await tester.pump();
      expect(c.text, isEmpty);
    });
  });
}
