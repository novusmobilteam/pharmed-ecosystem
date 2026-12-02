import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/logging/app_logging.dart';
import 'package:pharmed_manager/core/storage/manager_storage.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:media_kit/media_kit.dart';
import 'package:pharmed_manager/core/flavor/app_flavor.dart';

import 'package:pharmed_manager/features/dashboard/notifier/out_of_cabin_alert_notifier.dart';
import 'package:pharmed_manager/features/home/notifier/home_notifier.dart';
import 'package:pharmed_manager/features/settings/notifier/settings_notifier.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/core.dart';
import 'core/providers/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized(); // operasyon kaydı oynatıcısı
  final prefs = await SharedPreferences.getInstance();
  FlavorConfig.initialize(AppFlavor.dev); // geliştirme için
  await initManagerLogging(verbose: true);
  await initManagerStorage();
  runApp(ManagerApp(prefs: prefs));
}

class ManagerApp extends StatelessWidget {
  const ManagerApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ...CoreProviders.providers(prefs: prefs),
        ...AuthProviders.providers(),
        ...DatasourceProviders.providers(),
        ...RepositoryProviders.providers(),
        ...UsecaseProviders.providers(),
        ChangeNotifierProvider(
          create: (ctx) => HomeNotifier(getFilteredMenusUseCase: ctx.read(), authNotifier: ctx.read()),
        ),
        // Kabin dışı malzeme uyarısı — app bar'da her ekranda (#315).
        ChangeNotifierProvider(
          lazy: false,
          create: (ctx) => OutOfCabinAlertNotifier(getOrderedNotLoaded: ctx.read(), authNotifier: ctx.read()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SettingsNotifier(
            cache: ctx.read(),
            tokenHolder: ctx.read(),
            getSystemParametersUseCase: ctx.read(),
            updateSystemParametersUseCase: ctx.read(),
          )..getSettings(),
        ),
      ],
      child: InputFieldTheme(
        style: InputFieldStyle.manager,
        child: Consumer<SettingsNotifier>(
          builder: (context, settings, _) {
            setCurrentLocale(settings.language.locale);

            return MaterialApp(
              title: 'Pharmed Manager',
              theme: MedTheme.manager(),
              debugShowCheckedModeBanner: false,
              locale: settings.language.locale,
              localizationsDelegates: [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('tr'), Locale('en'), Locale('fr')],
              home: AppRouter(),
            );
          },
        ),
      ),
    );
  }
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}
