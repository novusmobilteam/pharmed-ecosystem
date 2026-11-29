// [SWREQ-CORE-001]
// Backend adresi. Her kurumun kendi sunucusu olduğundan adres derleme
// zamanında `--dart-define=API_BASE_URL=<sunucu>` ile verilebilir.
// Verilmezse varsayılan (agena) sunucu kullanılır.
//
// Örnek: --dart-define=API_BASE_URL=https://10.0.0.5:8443
//        → https://10.0.0.5:8443/api
// Değer `/api` ile verilirse tekrar eklenmez; sondaki `/` atılır.

class ApiConstants {
  ApiConstants._();

  static const String defaultServerUrl = 'https://agena.novusyazilim.com';

  static const String _definedServerUrl = String.fromEnvironment('API_BASE_URL');

  /// `API_BASE_URL` derleme sırasında verildi mi?
  static bool get isCustomServer => _definedServerUrl.trim().isNotEmpty;

  /// Servis istekleri için temel adres (sonu `/api`).
  static String get baseUrl {
    var url = isCustomServer ? _definedServerUrl.trim() : defaultServerUrl;
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url.endsWith('/api') ? url : '$url/api';
  }
}
