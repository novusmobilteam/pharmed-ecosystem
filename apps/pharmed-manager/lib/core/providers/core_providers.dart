// [SWREQ-NET-001]
// Ağ katmanı provider'ları.
// Circular dependency önlemi: APIManager → TokenHolder → token string
// AuthNotifier login/logout sonrası TokenHolder'ı günceller.
// Sınıf: Class B

import 'package:pharmed_manager/core/core.dart';
import 'package:pharmed_hardware/pharmed_hardware.dart';
import 'package:pharmed_manager/core/flavor/app_flavor.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';


class CoreProviders {
  static List<SingleChildWidget> providers({required SharedPreferences prefs}) {
    return [
      Provider<SharedPreferences>.value(value: prefs),
      Provider<TokenHolder>(create: (_) => TokenHolder()),
      // RFID etiket atama: client ile aynı sürücü (pharmed_hardware, #352).
      Provider<IRfidService>(create: (_) => RfidService()),
      Provider(create: (context) => AppSettingsCache(context.read())),

      Provider<APIManager>(
        create: (ctx) {
          final config = FlavorConfig.instance;
          final tokenHolder = ctx.read<TokenHolder>();
          return APIManager(
            baseUrl: config.baseUrl,
            tokenProvider: tokenHolder,
            connectTimeout: Duration(milliseconds: config.connectTimeoutMs),
            receiveTimeout: Duration(milliseconds: config.receiveTimeoutMs),
          );
        },
      ),

      // [SWREQ-NET-007] Log gönderimi (#352). Ayrı APIManager: arka plan
      // isteğinin 401'i oturumu kapatmaz. Gönderim kapalıysa (LOG_UPLOAD_ENABLED=false) null.
      Provider<LogUploadWorker?>(
        lazy: false,
        create: (ctx) {
          final shipping = LogShipping.instance;
          if (shipping == null) return null;
          final config = FlavorConfig.instance;
          final tokens = ctx.read<TokenHolder>();
          final api = APIManager(
            baseUrl: config.baseUrl,
            tokenProvider: BackgroundTokenProvider(tokens),
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 30),
          );
          return LogUploadWorker(
            shipping: shipping,
            post: DeviceLogRemoteDataSource(apiManager: api).postBatch,
            // Backend kullanıcıyı token'dan alır — oturum yokken beklenir.
            canUpload: () => (tokens.accessToken ?? '').isNotEmpty,
          )..start();
        },
        dispose: (_, worker) => worker?.dispose(),
      ),
    ];
  }
}
