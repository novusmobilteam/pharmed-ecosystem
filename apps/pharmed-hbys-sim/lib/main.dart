// [IEC 62304] Test aracı — tıbbi cihaz yazılımının parçası değildir. Dış hasta
// kayıt sistemini taklit eder: DemoPatient kayıtlarını yönetir, PharMed'e aktarır.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart' show pharmedLogDirectory;
import 'package:pharmed_ui/pharmed_ui.dart';

import 'core/env.dart';
import 'core/language.dart';
import 'core/providers.dart';
import 'features/login/login_page.dart';
import 'features/patients/patients_page.dart';
import 'l10n/l10n.dart';

/// Doğrudan `lib/main.dart` çalıştırılırsa dev ortamı kullanılır.
Future<void> main() async {
  AppEnv.init(flavor: 'dev', baseUrl: ApiConstants.baseUrl);
  await run();
}

Future<void> run() async {
  WidgetsFlutterBinding.ensureInitialized();
  // <log klasörü>/pharmed-hbys-sim-YYYY-MM-DD.log. Backend'e gönderilmez.
  MedLogger.configure(verboseLogging: true);
  try {
    final dir = Directory(pharmedLogDirectory());
    MedLogger.addSink(await FileLogSink.open(directory: dir, filePrefix: 'pharmed-hbys-sim'));
  } catch (e) {
    debugPrint('Log klasörü açılamadı: $e');
  }
  await Hive.initFlutter('PharMedHbysSim');
  await openSettingsBox();
  runApp(const ProviderScope(child: HbysSimApp()));
}

class HbysSimApp extends ConsumerWidget {
  const HbysSimApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s != null));
    final locale = ref.watch(languageProvider).locale;
    // Context'siz çözümleyiciler (notifier/veri kaynağı mesajları, pharmed_ui) aynı dili kullansın.
    setSimLocale(locale);
    setCurrentLocale(locale);
    return MaterialApp(
      onGenerateTitle: (context) => context.sim.app_displayName,
      theme: MedTheme.manager(),
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: const [
        SimLocalizations.delegate,
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr'), Locale('en'), Locale('fr')],
      home: loggedIn ? const PatientsPage() : const LoginPage(),
    );
  }
}
