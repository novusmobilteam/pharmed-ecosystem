// [SWREQ-UI-ATOM-BTN-001] [SWREQ-UI-ATOM-BTN-004]
// [SWREQ-UI-ATOM-STATUS-001] [SWREQ-UI-ATOM-STATUS-002]
// Yeni tasarım (Claude Design "02 · Butonlar ve durum", #496) bileşen testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

Widget _host(Widget child, {MedDensity density = MedDensity.touch}) => MaterialApp(
  theme: ThemeData(extensions: [density]),
  home: Scaffold(body: Center(child: child)),
);

BoxDecoration _decorationOf(WidgetTester tester, Finder button) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(of: button, matching: find.byType(AnimatedContainer)).first,
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  group('MedButton', () {
    testWidgets('kiosk varsayılanı 48 px, manager 34 px', (tester) async {
      await tester.pumpWidget(_host(MedButton(label: 'Kaydet', onPressed: () {})));
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 48);

      await tester.pumpWidget(_host(MedButton(label: 'Kaydet', onPressed: () {}), density: MedDensity.compact));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 34);
    });

    testWidgets('lg kiosk 56 px', (tester) async {
      await tester.pumpWidget(_host(MedButton(label: 'Dolumu başlat', size: MedButtonSize.lg, onPressed: () {})));
      expect(tester.getSize(find.byType(AnimatedContainer)).height, 56);
    });

    testWidgets('dokununca onPressed çağrılır', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(MedButton(label: 'Kaydet', onPressed: () => taps++)));
      await tester.tap(find.text('Kaydet'));
      expect(taps, 1);
    });

    testWidgets('devre dışı: soluk zemin ve metin, dokunma çalışmaz', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(MedButton(label: 'Kaydet', isActive: false, onPressed: () => taps++)));
      await tester.tap(find.text('Kaydet'), warnIfMissed: false);
      expect(taps, 0);
      final deco = _decorationOf(tester, find.byType(MedButton));
      expect(deco.color, MedColors.surface3);
      final text = tester.widget<Text>(find.text('Kaydet'));
      expect(text.style!.color, MedColors.text4);
    });

    testWidgets('yüklenirken kilitli, spinner ve loadingLabel görünür', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _host(MedButton(label: 'Kaydet', loadingLabel: 'İşleniyor…', isLoading: true, onPressed: () => taps++)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('İşleniyor…'), findsOneWidget);
      await tester.tap(find.text('İşleniyor…'), warnIfMissed: false);
      expect(taps, 0);
    });

    test('danger kırmızıdır, basılıyken koyu kırmızı', () {
      expect(medButtonColors(MedButtonVariant.danger).background, MedColors.red);
      expect(medButtonColors(MedButtonVariant.danger, pressed: true).background, MedColors.redPress);
      expect(medButtonColors(MedButtonVariant.error).background, MedColors.red);
    });

    test('secondary ve text okunabilir mavi metin kullanır', () {
      expect(medButtonColors(MedButtonVariant.secondary).foreground, MedColors.blueText);
      expect(medButtonColors(MedButtonVariant.text).foreground, MedColors.blueText);
    });
  });

  group('MedIconButton', () {
    testWidgets('kare: kiosk 48×48, manager 34×34', (tester) async {
      await tester.pumpWidget(_host(MedIconButton(icon: Icons.add, tooltip: 'Ekle', onPressed: () {})));
      expect(tester.getSize(find.byType(AnimatedContainer)), const Size(48, 48));

      await tester.pumpWidget(
        _host(MedIconButton(icon: Icons.add, tooltip: 'Ekle', onPressed: () {}), density: MedDensity.compact),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)), const Size(34, 34));
    });
  });

  group('MedCountBadge', () {
    testWidgets('0 ise hiçbir şey çizilmez', (tester) async {
      await tester.pumpWidget(_host(const MedCountBadge(count: 0)));
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('99 üstü 99+ yazılır', (tester) async {
      await tester.pumpWidget(_host(const MedCountBadge(count: 120)));
      expect(find.text('99+'), findsOneWidget);
    });
  });

  group('MedStatusPill', () {
    testWidgets('etiket tonun okunabilir rengiyle yazılır', (tester) async {
      await tester.pumpWidget(_host(const MedStatusPill(label: 'Ağ yok', tone: MedTone.error, icon: Icons.wifi_off)));
      final text = tester.widget<Text>(find.text('Ağ yok'));
      expect(text.style!.color, MedColors.redText);
      expect(tester.getSize(find.byType(MedStatusPill)).height, 44);
    });

    testWidgets('nabız atan nokta hareket azaltma tercihinde durur', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _host(const MedStatusPill(label: 'Tüm sistemler normal', tone: MedTone.success, pulse: true)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tüm sistemler normal'), findsOneWidget);
    });
  });
}
