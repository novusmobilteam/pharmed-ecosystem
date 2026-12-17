import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/widgets/cabin_operation_execution/cabin_take_give_verification_bar.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('tr'), Locale('en'), Locale('fr')],
  home: Scaffold(body: child),
);

void main() {
  group('CabinTakeGiveVerificationBar (#448)', () {
    testWidgets('çekili ve giriş yokken gecikmeden sonra "itmeden önce girin" uyarısı', (tester) async {
      await tester.pumpWidget(
        _host(CabinTakeGiveVerificationBar(expected: 3, reading: TrayKeypadReading.fresh(0), isTrayPulled: true)),
      );
      final l10n = AppLocalizationsTr();
      expect(find.text(l10n.cabinExecution_takeGive_enterBeforePush(3)), findsNothing);

      await tester.pump(CabinTakeGiveVerificationBar.attentionDelay);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(l10n.cabinExecution_takeGive_enterBeforePush(3)), findsOneWidget);

      // Kullanıcı tuşa bastı → uyarı kalkar, yanlış değer kırmızı mesajıyla görünür.
      await tester.pumpWidget(
        _host(
          CabinTakeGiveVerificationBar(
            expected: 3,
            reading: TrayKeypadReading.fresh(0).withValue(1),
            isTrayPulled: true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text(l10n.cabinExecution_takeGive_enterBeforePush(3)), findsNothing);
      expect(find.text(l10n.cabinExecution_takeGive_wrongValue(3)), findsOneWidget);
    });

    testWidgets('avadanlık çekili değilken uyarı çıkmaz', (tester) async {
      await tester.pumpWidget(_host(CabinTakeGiveVerificationBar(expected: 3, reading: TrayKeypadReading.fresh(0))));
      await tester.pump(CabinTakeGiveVerificationBar.attentionDelay * 2);
      expect(find.text(AppLocalizationsTr().cabinExecution_takeGive_enterBeforePush(3)), findsNothing);
    });

    testWidgets('eşleşen değer: eşleşti mesajı', (tester) async {
      await tester.pumpWidget(
        _host(
          CabinTakeGiveVerificationBar(
            expected: 3,
            reading: TrayKeypadReading.fresh(0).withValue(3),
            isTrayPulled: true,
          ),
        ),
      );
      expect(find.text(AppLocalizationsTr().cabinExecution_takeGive_matched), findsOneWidget);
    });

    testWidgets('yanlış değerle itilip yeniden açıldı: çekip tam adedi girin, buton yok (#475)', (tester) async {
      await tester.pumpWidget(
        _host(CabinTakeGiveVerificationBar(expected: 3, reading: null, retryEntered: 1)),
      );
      await tester.pump();
      final l10n = AppLocalizationsTr();
      expect(find.text(l10n.cabinExecution_takeGive_retryWrong(1, 3)), findsOneWidget);
      // M09: AL-VER kutusunda yalnızca itildiğindeki değer.
      expect(find.text('1'), findsOneWidget);
      expect(find.text(l10n.cabinExecution_takeGive_continueButton), findsNothing);
    });

    testWidgets('0 ile itilip yeniden açıldı: Devam Et çağrılır (#475)', (tester) async {
      var continued = 0;
      await tester.pumpWidget(
        _host(
          CabinTakeGiveVerificationBar(
            expected: 3,
            reading: null,
            retryEntered: 0,
            onContinueWithoutEntry: () => continued++,
          ),
        ),
      );
      await tester.pump();
      final l10n = AppLocalizationsTr();
      expect(find.text(l10n.cabinExecution_takeGive_retryZero(3)), findsOneWidget);
      await tester.tap(find.text(l10n.cabinExecution_takeGive_continueButton));
      await tester.pump();
      expect(continued, 1);
    });

    testWidgets('yeniden açılan avadanlık tekrar çekildi: normal okuma görünür', (tester) async {
      await tester.pumpWidget(
        _host(
          CabinTakeGiveVerificationBar(
            expected: 3,
            reading: TrayKeypadReading.fresh(0).withValue(3),
            isTrayPulled: true,
            retryEntered: 1,
          ),
        ),
      );
      await tester.pump();
      expect(find.text(AppLocalizationsTr().cabinExecution_takeGive_matched), findsOneWidget);
    });
  });
}
