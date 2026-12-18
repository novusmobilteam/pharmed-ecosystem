import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'core/flavor/app_flavor.dart';
import 'core/logging/app_logging.dart';
import 'core/providers/providers.dart';
import 'core/router/app_router.dart';
import 'core/services/service.dart';
import 'core/storage/client_storage.dart';
import 'features/settings/notifier/settings_notifier.dart';
import 'widgets/build_variant_badge.dart';
import 'widgets/mock_rfid_panel.dart';
import 'core/keyboard/pharmed_keyboard_host.dart';

/// `-t` verilmeden çalıştırılırsa (ör. `flutter run`) dev ortamı açılır —
/// main_dev.dart ile aynı: flavor, dosya log ve depo kurulmadan açılmaz (#356).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.initialize(AppFlavor.dev);
  await initAppLogging(verbose: true);
  await initClientStorage();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});
  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final SerialPortLifecycleObserver _observer;
  final _navigatorKey = GlobalKey<NavigatorState>(); // <-- ekle

  @override
  void initState() {
    super.initState();
    _observer = SerialPortLifecycleObserver(ref.read(serialServiceProvider));
    WidgetsBinding.instance.addObserver(_observer);

    // [SWREQ-CAM-023] Kamera kayıt hattı: çökme kurtarma → saklama/temizlik →
    // upload. Operasyonlar girişten sonra başladığı için kurtarma onlardan önce
    // biter.
    ref.read(recordingPipelineBootstrapProvider);

    // [SWREQ-NET-007] Log gönderimi (LOG_UPLOAD_ENABLED=false ise bir şey yapmaz).
    ref.read(logShippingBootstrapProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_observer);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(settingsNotifierProvider.select((s) => s.language.locale));
    return InputFieldTheme(
      style: InputFieldStyle.client,
      child: MaterialApp(
        title: 'Pharmed',
        theme: MedTheme.client(),
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('tr'), Locale('en'), Locale('fr')],
        // [SWREQ-CORE-002] Test sürümlerinde köşede DEV · PC / DEV · KABİN etiketi.
        // [SWREQ-CORE-007] Sahte RFID'de etiket paneli (dialogların üstünde).
        // [SWREQ-UI-ORG-KB-001] Pharmed ekran klavyesi; Windows klavyesinin yerine (#506).
        builder: (context, child) => BuildVariantBadge(
          child: MockRfidPanelHost(child: PharmedKeyboardHost(child: child ?? const SizedBox.shrink())),
        ),
        home: const AppRouter(),
      ),
    );
  }
}
