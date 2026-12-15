// [SWREQ-NET-008] Sunucuya erişilebilirlik — üst bardaki bağlantı göstergesi.
// Ayrı bir "ping" isteği atılmaz: uygulamanın kendi istekleri gözlenir.
//   • Herhangi bir HTTP yanıtı (hata kodu dahil) → sunucuya ulaşıldı.
//   • Bağlantı kurulamadı / zaman aşımı → ulaşılamıyor.
// İlk istekten önce durum bilinmez (null).
// Sınıf: Class B (yalnızca gösterim; iş mantığını etkilemez)

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

abstract final class ServerReachability {
  static final ValueNotifier<bool?> _reachable = ValueNotifier<bool?>(null);

  /// true: son istek sunucuya ulaştı · false: ulaşamadı · null: henüz istek yok.
  static ValueListenable<bool?> get reachable => _reachable;

  /// Sunucu adresi (üst barda gösterilir), APIManager kurulurken verilir.
  static String? host;

  @visibleForTesting
  static void reset() => _reachable.value = null;

  static void _set(bool value) {
    if (_reachable.value != value) _reachable.value = value;
  }
}

class ServerReachabilityInterceptor extends Interceptor {
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    ServerReachability._set(true);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null) {
      ServerReachability._set(true);
    } else if (_isNetworkFailure(err.type)) {
      ServerReachability._set(false);
    }
    handler.next(err);
  }

  static bool _isNetworkFailure(DioExceptionType type) => switch (type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.unknown => true,
    DioExceptionType.cancel || DioExceptionType.badCertificate || DioExceptionType.badResponse => false,
  };
}
