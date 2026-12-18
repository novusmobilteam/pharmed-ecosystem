// [SWTEST-UI-ORG-KB-001] Pharmed ekran klavyesi: metin alanı odak alınca
// dokununca açılır (autofocus'ta açılmaz), tuşlar alana kullanıcı girişi olarak
// yazar (onChanged çalışır), Enter kapatır; sayısal ve karekod alanlarında
// açılmaz (#506).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/keyboard/pharmed_keyboard_host.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

void main() {
  late MedKeyboardController keyboard;

  Future<void> pumpField(WidgetTester tester, TextField field, {bool tap = true}) async {
    keyboard = MedKeyboardController();
    final control = PharmedTextInputControl(keyboard: keyboard, isBlocked: () => false);
    TextInput.setInputControl(control);
    control.startPointerTracking();
    addTearDown(() {
      control.stopPointerTracking();
      TextInput.restorePlatformInputControl();
    });
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 300, child: field)))));
    await tester.pump();
    if (tap) {
      await tester.tap(find.byType(TextField));
      await tester.pump();
    }
  }

  testWidgets('metin alanı odak alınca klavye açılır, tuş yazar, Enter kapatır', (tester) async {
    final controller = TextEditingController();
    String? submitted;
    final changes = <String>[];
    await pumpField(
      tester,
      TextField(controller: controller, onChanged: changes.add, onSubmitted: (v) => submitted = v),
    );

    expect(keyboard.visible, isTrue);
    expect(keyboard.inputType, MedKeyboardInputType.text);

    keyboard.pressChar('a');
    await tester.pump();
    expect(controller.text, 'a');
    // Arama gibi onChanged'e bağlı davranışlar ekran klavyesiyle de çalışır.
    expect(changes, ['a']);

    keyboard.pressChar('enter');
    await tester.pump();
    expect(submitted, 'a');
    expect(keyboard.visible, isFalse);
  });

  testWidgets('autofocus alanında ekran açılınca klavye açılmaz, dokununca açılır', (tester) async {
    await pumpField(tester, const TextField(autofocus: true), tap: false);
    expect(keyboard.visible, isFalse);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(keyboard.visible, isTrue);
  });

  testWidgets('şifre alanında şifre düzeni açılır', (tester) async {
    await pumpField(tester, const TextField(obscureText: true));
    expect(keyboard.visible, isTrue);
    expect(keyboard.inputType, MedKeyboardInputType.password);
  });

  testWidgets('sayısal alanda klavye açılmaz', (tester) async {
    await pumpField(tester, const TextField(keyboardType: TextInputType.number));
    expect(keyboard.visible, isFalse);
  });

  testWidgets('karekod okuma alanında (TextInputType.none) klavye açılmaz', (tester) async {
    await pumpField(tester, const TextField(keyboardType: TextInputType.none));
    expect(keyboard.visible, isFalse);
  });

  test('atlanan giriş türleri', () {
    expect(pharmedKeyboardSkips(const TextInputType.numberWithOptions(decimal: true)), isTrue);
    expect(pharmedKeyboardSkips(TextInputType.emailAddress), isFalse);
  });
}
