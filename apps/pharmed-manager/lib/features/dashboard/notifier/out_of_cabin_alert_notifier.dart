import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../auth/notifier/auth_notifier.dart';

// [SWREQ-MGR-DASH-004] [IEC 62304 §5.5]
// Kabin dışı malzeme uyarısı (#315) — app bar'da her ekranda görünür, bu
// yüzden dashboard'dan bağımsız, uygulama genelinde yaşar. Oturum açılınca
// yüklenir ve periyodik yenilenir; oturum kapanınca temizlenir.
// Sınıf: Class B

class OutOfCabinAlertNotifier extends ChangeNotifier {
  OutOfCabinAlertNotifier({
    required GetOrderedNotLoadedMaterialsUseCase getOrderedNotLoaded,
    required AuthNotifier authNotifier,
  }) : _getOrderedNotLoaded = getOrderedNotLoaded,
       _authNotifier = authNotifier {
    _authNotifier.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  /// Dashboard'un kabin döndürme aralığıyla aynı.
  static const refreshInterval = Duration(minutes: 4);

  final GetOrderedNotLoadedMaterialsUseCase _getOrderedNotLoaded;
  final AuthNotifier _authNotifier;

  Timer? _timer;
  bool _disposed = false;
  bool _active = false;

  List<OrderedNotLoadedMaterial> _items = const [];
  List<OrderedNotLoadedMaterial> get items => _items;
  int get count => _items.length;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void _onAuthChanged() {
    final loggedIn = _authNotifier.isLoggedIn;
    if (loggedIn == _active) return;
    _active = loggedIn;
    _timer?.cancel();
    if (loggedIn) {
      load(silent: true);
      _timer = Timer.periodic(refreshInterval, (_) => load(silent: true));
    } else {
      _items = const [];
      _error = null;
      _isLoading = false;
      _safeNotify();
    }
  }

  /// "Order Edilmiş / Yüklenmemiş" raporunun servisi; istasyon listesi olarak
  /// [0] gönderilince servis TÜM istasyonları döndürür. Tarih ve sayfalama
  /// gönderilmez (aktif tüm kayıtlar). [silent] → hata gösterilmez, eski veri
  /// korunur (uyarı ikincil bilgidir).
  Future<void> load({bool silent = false}) async {
    if (!_active) return;
    _isLoading = true;
    _error = null;
    _safeNotify();

    final result = await _getOrderedNotLoaded.call(
      PagedQueryParams(
        filters: [
          Filter.inList('stationId', [0]),
        ],
      ),
    );
    if (_disposed || !_active) return;

    result.when(
      ok: (response) => _items = response?.data ?? const [],
      error: (e) {
        if (!silent) _error = e.message;
        MedLogger.error(
          unit: 'OutOfCabinAlertNotifier',
          swreq: 'SWREQ-MGR-DASH-004',
          message: 'Kabin dışı malzemeler çekilemedi',
          context: {'error': e.message},
        );
      },
    );
    _isLoading = false;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _authNotifier.removeListener(_onAuthChanged);
    super.dispose();
  }
}
