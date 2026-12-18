// [SWTEST-UI-ORG-KB-001] Pharmed ekran klavyesi: metin alanı odak alınca
// açılır, tuşlar alana yazar, Enter kapatır; sayısal ve karekod alanlarında
// açılmaz (#506).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/core/keyboard/pharmed_keyboard_host.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

void main() {
  late MedKeyboardController keyboard;

  Future<void> pumpField(WidgetTester tester, TextField field) async {
    keyboard = MedKeyboardController();
    TextInput.setInputControl(PharmedTextInputControl(keyboard: keyboard, isBlocked: () => false));
    addTearDown(TextInput.restorePlatformInputControl);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(width: 300, child: field)))));
    await tester.tap(find.byType(TextField));
    await tester.pump();
  }

  testWidgets('metin alanı odak alınca klavye açılır, tuş yazar, Enter kapatır', (tester) async {
    final controller = TextEditingController();
    String? submitted;
    await pumpField(tester, TextField(controller: controller, onSubmitted: (v) => submitted = v));

    expect(keyboard.visible, isTrue);
    expect(keyboard.inputType, MedKeyboardInputType.text);

    keyboard.pressChar('a');
    expect(controller.text, 'a');

    keyboard.pressChar('enter');
    await tester.pump();
    expect(submitted, 'a');
    expect(keyboard.visible, isFalse);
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
