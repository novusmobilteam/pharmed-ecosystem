import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show LogUnit, MedLogger;
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../../core/cache/app_settings_cache.dart';
import '../../../../core/hardware/hardware.dart';
import '../../../../core/mixins/api_request_mixin.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/router/navigation_lock_notifier.dart';
import '../../../auth/auth.dart';

final dashboardNotifierProvider = ChangeNotifierProvider<DashboardNotifier>((ref) {
  return DashboardNotifier(
    getFilteredMenus: ref.read(getFilteredMenusUseCaseProvider),
    getUpcomingTreatments: ref.read(getUpcomingTreatmensUseCaseProvider),
    getDrugActivities: ref.read(getDrugActivitiesUseCaseProvider),
    getUnappliedPrescriptions: ref.read(getUnappliedPrescriptionsUseCaseProvider),
    getUnreadQrCodes: ref.read(getUnreadQrCodesUseCaseProvider),
    getMobileExcessStocks: ref.read(getMobileExcessStocksUseCaseProvider),
    getExpiringStocks: ref.read(getExpiringStocksUseCaseProvider),
    getOrderedNotLoadedMaterials: ref.read(getOrderedNotLoadedMaterialsUseCaseProvider),
    getCurrentStation: ref.read(getCurrentStationUseCaseProvider),
    getCabinVisualizer: ref.read(getCabinVisualizerDataUseCaseProvider),
    settings: ref.read(appSettingsCacheProvider),
    authNotifier: ref.read(authNotifierProvider.notifier),
    cabinConnectionNotifier: ref.read(cabinConnectionProvider.notifier),
    navigationLock: ref.read(navigationLockProvider),
  );
});

class DashboardNotifier extends ChangeNotifier with ApiRequestMixin {
  DashboardNotifier({
    required GetFilteredMenusUseCase getFilteredMenus,
    required GetUpcomingTreatmentsUseCase getUpcomingTreatments,
    required GetDrugActivitiesUseCase getDrugActivities,
    required GetDashboardUnappliedPrescriptionsUseCase getUnappliedPrescriptions,
    required GetUnreadQrcodesUsecase getUnreadQrCodes,
    required GetMobileExcessStocksUseCase getMobileExcessStocks,
    required GetExpiringStocksUseCase getExpiringStocks,
    required GetOrderedNotLoadedMaterialsUseCase getOrderedNotLoadedMaterials,
    required GetCurrentStationUseCase getCurrentStation,
    required GetCabinVisualizerDataUseCase getCabinVisualizer,
    required AppSettingsCache settings,
    required AuthNotifier authNotifier,
    required CabinConnectionNotifier cabinConnectionNotifier,
    required NavigationLockNotifier navigationLock,
  }) : _getFilteredMenus = getFilteredMenus,
       _getUpcomingTreatments = getUpcomingTreatments,
       _getDrugActivities = getDrugActivities,
       _getUnapplied = getUnappliedPrescriptions,
       _getUnreadQrCodes = getUnreadQrCodes,
       _getMobileExcessStocks = getMobileExcessStocks,
       _getExpiringStocks = getExpiringStocks,
       _getOrderedNotLoadedMaterials = getOrderedNotLoadedMaterials,
       _getCurrentStation = getCurrentStation,
       _getCabinVisualizer = getCabinVisualizer,
       _settings = settings,
       _authNotifier = authNotifier,
       _cabinConnectionNotifier = cabinConnectionNotifier,
       _navigationLock = navigationLock;

  final GetFilteredMenusUseCase _getFilteredMenus;
  final GetUpcomingTreatmentsUseCase _getUpcomingTreatments;
  final GetDrugActivitiesUseCase _getDrugActivities;
  final GetDashboardUnappliedPrescriptionsUseCase _getUnapplied;
  final GetUnreadQrcodesUsecase _getUnreadQrCodes;
  final GetMobileExcessStocksUseCase _getMobileExcessStocks;
  final GetExpiringStocksUseCase _getExpiringStocks;
  final GetOrderedNotLoadedMaterialsUseCase _getOrderedNotLoadedMaterials;
  final GetCurrentStationUseCase _getCurrentStation;
  final GetCabinVisualizerDataUseCase _getCabinVisualizer;
  final AuthNotifier _authNotifier;
  final AppSettingsCache _settings;
  final CabinConnectionNotifier _cabinConnectionNotifier;
  final NavigationLockNotifier _navigationLock;

  Timer? _secondaryDataRefreshTimer;

  String _activeRoute = 'dashboard';
  String get activeRoute => _activeRoute;

  int? _activeCabinId;
  int? get activeCabinId => _activeCabinId;

  String? _pendingCabinRoute;
  String? get pendingCabinRoute => _pendingCabinRoute;

  CabinType? _deviceMode;
  CabinType? get deviceMode => _deviceMode;

  FilteredMenus? _menus;
  FilteredMenus? get menus => _menus;

  List<MenuItem>? _menuTree;
  List<MenuItem>? get menuTree => _menuTree;

  List<MenuItem>? _flattenedMenus;
  List<MenuItem>? get flattenedMenus => _flattenedMenus;

  Station? _station;
  Station? get station => _station;

  List<Cabin> get cabins => _station?.cabins ?? [];

  Map<Cabin, CabinVisualizerData> _cabinVisualizerDataByCabin = {};
  Map<Cabin, CabinVisualizerData> get cabinVisualizerDataByCabin => _cabinVisualizerDataByCabin;

  Cabin? get activeCabin =>
      _cabinVisualizerDataByCabin.entries.firstWhereOrNull((e) => e.key.id == _activeCabinId)?.key;

  List<UpcomingTreatment>? _upcomingTreatments;
  List<UpcomingTreatment>? get upcomingTreatments => _upcomingTreatments;

  List<PrescriptionItemMovement>? _drugActivities;
  List<PrescriptionItemMovement>? get drugActivities => _drugActivities;

  List<PrescriptionItem>? _unappliedPrescriptions;
  List<PrescriptionItem>? get unappliedPrescriptions => _unappliedPrescriptions;

  /// Oturumdaki kullanıcının, uyarısı açık okutulmayan karekodları. Boşsa
  /// app bar'da uyarı gösterilmez.
  List<PrescriptionItem> _unreadQrCodes = const [];
  List<PrescriptionItem> get unreadQrCodes => _unreadQrCodes;

  final OperationKey fetchUnreadQrCodesKey = OperationKey.custom('fetch-unread-qr-codes');

  /// [SWREQ-CLI-EXCESS-001] Mobil kabine işlem dışı konan ilaç (fazla stok)
  /// tutarsızlıkları (#470). Boşsa app bar'da uyarı gösterilmez. Yalnızca
  /// mobil kabin cihazında ve oturum açıkken çekilir.
  List<MobileExcessStock> _mobileExcessStocks = const [];
  List<MobileExcessStock> get mobileExcessStocks => _mobileExcessStocks;

  /// Mobil kabinin görsel verisi (fazla stok çözümünde çekmece → port için).
  CabinVisualizerData? get mobileCabinVisualizerData =>
      _cabinVisualizerDataByCabin.entries.firstWhereOrNull((e) => e.key.type == CabinType.mobile)?.value;

  /// [SWREQ-UI-DASH-ALERT-001] SKT'si yaklaşan kabin stokları. Boşsa app bar'da
  /// uyarı gösterilmez. İstasyon bazlıdır (sunucu istasyonu cihazdan çözer).
  List<CabinStock> _expiringStocks = const [];
  List<CabinStock> get expiringStocks => _expiringStocks;

  /// [SWREQ-UI-DASH-ALERT-002] Kabin dışı malzemeler — aktif order'ı olup bu
  /// istasyonun kabinlerinde stoğu olmayan malzemeler. Boşsa uyarı gösterilmez.
  List<OrderedNotLoadedMaterial> _orderedNotLoadedMaterials = const [];
  List<OrderedNotLoadedMaterial> get orderedNotLoadedMaterials => _orderedNotLoadedMaterials;

  AppUser? get currentUser => _authNotifier.currentUser;

  OperationKey fetchMenusKey = OperationKey.custom('fetch-menus');
  OperationKey fetchCurrentStationKey = OperationKey.custom('fetch-current-station');
  OperationKey fetchCabinVisualizerDataKey = OperationKey.custom('fetch-cabin-visualizer-data');

  bool get isMainDataLoading =>
      isLoading(fetchMenusKey) || isLoading(fetchCurrentStationKey) || isLoading(fetchCabinVisualizerDataKey);

  bool get isActiveRouteDashboard => _activeRoute == 'dashboard';

  CabinVisualizerData? primaryCabinData() {
    final targetCabin = _deviceMode == CabinType.mobile
        ? cabins.firstOrNull
        : cabins.firstWhereOrNull((c) => c.type == CabinType.master);

    if (targetCabin == null) return null;
    // Cabin'de == yok — istasyon yeniden çekilince nesneler değişir, id ile eşle.
    return _dataForCabinId(targetCabin.id);
  }

  /// Order/tedavi uyarısının oturum durumundan bağımsız güncel kalması için
  /// secondaryData periyodik olarak yenilenir (bkz. issue #32). Süre için
  /// şimdilik 30sn seçildi, gerekirse ayarlanabilir.
  static const _secondaryDataRefreshInterval = Duration(seconds: 300);

  void _startSecondaryDataRefreshTimer() {
    _secondaryDataRefreshTimer?.cancel();
    _secondaryDataRefreshTimer = Timer.periodic(_secondaryDataRefreshInterval, (_) => _loadSecondaryData());
  }

  @override
  void dispose() {
    _secondaryDataRefreshTimer?.cancel();
    super.dispose();
  }

  /// Kabin seçimi gerektiren route'lar — bu listedeki bir hedefe navigateTo
  /// çağrıldığında doğrudan gidilmez, önce CabinSelectionView gösterilir.
  ///
  /// Şu an BOŞ: kabin işlem ekranlarının tamamı istasyon geneli açılır, kabin
  /// ekran içindeki kabin şeridinden görüntülenir (bkz. StationCabinScope).
  /// Ön seçim gerektiren yeni bir route çıkarsa buraya eklenir.
  static const Set<String> _cabinScopedRoutes = {};

  /// Master'da istasyon geneli açılan, mobilde ise istasyonun tek kabinine
  /// bağlanan route'lar — mobil view'lar hâlâ CabinRouteContext.cabinData
  /// üzerinden çalışıyor.
  static const _stationWideCabinRoutes = {
    'drug-assignment',
    'drug-refill',
    'drug-unload',
    'drug-census',
    'return-box-unload',
    'drawer-malfunction',
    'cabin-stock',
    'drug-destruction',
  };

  /// Dashboard'un İLK RENDER'I için gereken veri: kurulum durumu, cihaz
  /// modu, menüler ve istasyon+kabin görselleştirme verisi. Kabin verisi
  /// istasyon geldikten SONRA tetiklenir (bkz. _fetchCurrentStation).
  Future<void> initialize() async {
    final isSetupComplete = await _settings.isSetupComplete();
    _deviceMode = isSetupComplete ? await _resolveDeviceMode() : null;
    notifyListeners();

    if (isSetupComplete) {
      unawaited(_cabinConnectionNotifier.connect());
    }

    await Future.wait([_fetchMenus(), if (isSetupComplete) _fetchCurrentStation()]);

    // Tedavi/aktivite/reçete section'ları primary veriyi bloklamasın diye
    // arka planda, beklenmeden başlatılır.
    unawaited(_loadSecondaryData());

    // Oturum durumundan bağımsız olarak (login/logout, session expiry)
    // sürekli çalışır — order uyarısı gecikmeden yansısın diye (issue #32).
    _startSecondaryDataRefreshTimer();
  }

  Future<void> refresh({bool forceRefresh = true}) async {
    final isSetupComplete = await _settings.isSetupComplete();
    _deviceMode = isSetupComplete ? await _resolveDeviceMode() : null;

    if (!forceRefresh) {
      await _loadSecondaryData();
      return;
    }

    await Future.wait([_fetchMenus(), if (isSetupComplete) _fetchCurrentStation(forceRefreshCabins: forceRefresh)]);

    await _loadSecondaryData();
  }

  Future<void> _fetchMenus() => execute(
    fetchMenusKey,
    operation: () => _getFilteredMenus.call(userId: currentUser?.id),
    onData: (data) {
      _menus = data;
      _menuTree = data.tree;
      _flattenedMenus = data.flattened;
      notifyListeners();
    },
  );

  /// İstasyonu çeker; başarılı olursa kabin görselleştirme verisini de
  /// hemen tetikler — station olmadan cabin visualizer istekleri anlamsız.
  Future<void> _fetchCurrentStation({bool forceRefreshCabins = true}) => execute(
    fetchCurrentStationKey,
    operation: () => _getCurrentStation.call(),
    onData: (data) {
      _station = data;
      _pruneRemovedCabins();
      notifyListeners();
      unawaited(_loadAllCabinData(forceRefresh: forceRefreshCabins));
    },
  );

  /// Kabin dizaynında kalıcı bir değişiklik kaydedildikten sonra çağrılır
  /// (tasarım, ad/adres/port, iade çekmecesi, serum yerleşimi, yeni kabin,
  /// aktif/pasif). İstasyon ve TÜM kabinlerin görselleştirme verisi cache'siz
  /// yeniden çekilir; route context'leri bu state'ten türediği için diğer
  /// ekranlar da güncel tasarımı görür. Master portu değiştiyse donanım
  /// bağlantısı yeni portla yeniden kurulur.
  Future<void> reloadStationCabins() async {
    final previousMasterPort = _masterComPortLabel;

    Station? refreshed;
    await execute(
      fetchCurrentStationKey,
      operation: () => _getCurrentStation.call(),
      onData: (data) => refreshed = data,
    );
    if (refreshed == null) return;

    _station = refreshed;
    _pruneRemovedCabins();
    notifyListeners();
    await _loadAllCabinData(forceRefresh: true);

    MedLogger.info(
      unit: LogUnit.dashboard,
      swreq: 'SWREQ-CLI-CABIN-DESIGN-001',
      message: 'Kabin dizaynı sonrası istasyon kabinleri yenilendi',
      context: {'cabinCount': cabins.length},
    );

    if (_masterComPortLabel != previousMasterPort) {
      unawaited(_cabinConnectionNotifier.reconnect());
    }
  }

  String? get _masterComPortLabel => cabins.firstWhereOrNull((c) => c.type == CabinType.master)?.comPort?.label;

  CabinVisualizerData? _dataForCabinId(int? cabinId) =>
      cabinId == null ? null : _cabinVisualizerDataByCabin.entries.firstWhereOrNull((e) => e.key.id == cabinId)?.value;

  /// Aynı kabinin eski Cabin anahtarını atıp yenisiyle yazar (Cabin'de == yok;
  /// yoksa yeniden yüklemede eski tasarım haritada kalır).
  void _putCabinData(Cabin cabin, CabinVisualizerData data) {
    _cabinVisualizerDataByCabin = {
      for (final e in _cabinVisualizerDataByCabin.entries)
        if (e.key.id != cabin.id) e.key: e.value,
      cabin: data,
    };
  }

  /// İstasyonda artık olmayan kabinlerin verisini haritadan çıkarır.
  void _pruneRemovedCabins() {
    final ids = cabins.map((c) => c.id).whereType<int>().toSet();
    _cabinVisualizerDataByCabin = {
      for (final e in _cabinVisualizerDataByCabin.entries)
        if (ids.contains(e.key.id)) e.key: e.value,
    };
  }

  /// İstasyondaki tüm kabinlerin görselleştirme verisini paralel çeker.
  /// Her kabin kendi OperationKey'i ile izlenir — biri hata verse diğerleri
  /// etkilenmez, geldikçe haritaya eklenir.
  Future<void> _loadAllCabinData({bool forceRefresh = true}) {
    final currentStation = _station;
    final mode = _deviceMode;
    if (currentStation == null || mode == null) return Future.value();

    return Future.wait([
      for (final cabin in currentStation.cabins.where((c) => c.id != null))
        execute(
          fetchCabinVisualizerDataKey,
          operation: () => _getCabinVisualizer.call(deviceMode: mode, cabin: cabin, forceRefresh: forceRefresh),
          onData: (data) {
            if (data.cabin.comPort != null) {
              _settings.saveComPort(data.cabin.comPort!.label);
            }
            _putCabinData(cabin, data);
            notifyListeners();
          },
        ),
    ]);
  }

  /// Tüm kabinlerin görselleştirme verisini yeniden çeker — "Tekrar Dene"
  /// butonu bunu çağırır (bkz. dashboard_content.dart).
  void refreshCabinData({bool forceRefresh = true}) => unawaited(_loadAllCabinData(forceRefresh: forceRefresh));

  /// Tek bir kabinin görselleştirme verisini yeniden çeker — diğer
  /// kabinlere dokunmaz. Kabin ekranından "yenile" tetiklendiğinde kullanılır.
  Future<void> refreshCabinVisualizer(int cabinId) async {
    final mode = _deviceMode;
    final cabin = cabins.firstWhereOrNull((c) => c.id == cabinId);
    if (mode == null || cabin == null) return;

    await execute(
      OperationKey.custom('fetch-cabin-visualizer-$cabinId'),
      operation: () => _getCabinVisualizer.call(deviceMode: mode, cabin: cabin, forceRefresh: true),
      onData: (data) {
        _putCabinData(cabin, data);
        notifyListeners();
      },
    );
  }

  Future<void> _loadSecondaryData() async {
    final mac = await DeviceInfo.getMacAddress();
    Future.wait([
      execute(
        OperationKey.custom('fetch-upcoming-treatments'),
        operation: () => _getUpcomingTreatments.call(mac: mac),
        onData: (data) {
          _upcomingTreatments = data;
          notifyListeners();
        },
      ),
      execute(
        OperationKey.custom('fetch-drug-activities'),
        operation: () => _getDrugActivities.call(mac: mac),
        onData: (data) {
          _drugActivities = data;
          notifyListeners();
        },
      ),
      execute(
        OperationKey.custom('fetch-unapplied-prescriptions'),
        operation: () => _getUnapplied.call(),
        onData: (data) {
          _unappliedPrescriptions = data;
          notifyListeners();
        },
      ),
      refreshUnreadQrCodes(),
      refreshStockAlerts(),
      refreshMobileExcessStocks(),
    ]);
  }

  /// SKT yaklaşan ve kabin dışı malzeme uyarılarını yeniler. Uyarılar yalnızca
  /// oturum açıkken gösterildiği için (hasta adı içerir) oturum yokken istek
  /// atılmaz, listeler boşalır. Rapor ekranlarının aksine tarih filtresi ve
  /// sayfalama gönderilmez — tüm aktif kayıtlar gelir.
  Future<void> refreshStockAlerts() async {
    if (currentUser == null) {
      clearStockAlerts();
      return;
    }

    final stationId = _station?.id;
    await Future.wait([
      execute(
        OperationKey.custom('fetch-expiring-stocks-alert'),
        operation: () => _getExpiringStocks.call(params: const PagedQueryParams()),
        onData: (response) {
          _expiringStocks = currentUser == null ? const [] : (response?.data ?? const []);
          notifyListeners();
        },
      ),
      if (stationId != null)
        execute(
          OperationKey.custom('fetch-ordered-not-loaded-alert'),
          operation: () => _getOrderedNotLoadedMaterials.call(
            PagedQueryParams(
              filters: [
                Filter.inList('stationId', [stationId]),
              ],
            ),
          ),
          onData: (response) {
            _orderedNotLoadedMaterials = currentUser == null ? const [] : (response?.data ?? const []);
            notifyListeners();
          },
        ),
    ]);
  }

  /// Oturum kapanınca çağrılır — uyarılar bir sonraki kullanıcıya taşınmasın.
  void clearStockAlerts() {
    if (_expiringStocks.isEmpty && _orderedNotLoadedMaterials.isEmpty) return;
    _expiringStocks = const [];
    _orderedNotLoadedMaterials = const [];
    notifyListeners();
  }

  /// Okutulmayan karekod uyarılarını yeniler. Kullanıcıya özgüdür (sunucu
  /// kullanıcıyı token'dan alır); oturum yokken istek atılmaz, liste boşalır.
  /// Periyodik yenilemeye ek olarak giriş sonrası ve okutma sonrası çağrılır.
  ///
  /// Mobil kabinde karekod okutma akışı yok: uyarı (app bar, ana sayfa,
  /// menü sayacı) hiç gösterilmez, istek de atılmaz.
  Future<void> refreshUnreadQrCodes() async {
    if (currentUser == null || _deviceMode == CabinType.mobile) {
      clearUnreadQrCodes();
      return;
    }
    await execute(
      fetchUnreadQrCodesKey,
      operation: () => _getUnreadQrCodes.call(),
      onData: (data) {
        // İstek sürerken oturum kapandıysa önceki kullanıcının listesi
        // gösterilmesin.
        _unreadQrCodes = currentUser == null ? const [] : data;
        notifyListeners();
      },
    );
  }

  /// Mobil kabin fazla stok tutarsızlıklarını yeniler (#470). Periyodik
  /// yenilemeye ek olarak giriş sonrası, bir mobil kabin işlemi bitince ve
  /// çözüm dialog'u kapanınca çağrılır.
  Future<void> refreshMobileExcessStocks() async {
    if (currentUser == null || _deviceMode != CabinType.mobile) {
      clearMobileExcessStocks();
      return;
    }
    await execute(
      OperationKey.custom('fetch-mobile-excess-stocks'),
      operation: () => _getMobileExcessStocks.call(),
      onData: (data) {
        _mobileExcessStocks = currentUser == null ? const [] : data;
        notifyListeners();
      },
    );
  }

  /// Oturum kapanınca çağrılır.
  void clearMobileExcessStocks() {
    if (_mobileExcessStocks.isEmpty) return;
    _mobileExcessStocks = const [];
    notifyListeners();
  }

  /// Oturum kapanınca çağrılır — uyarı bir sonraki kullanıcıya taşınmasın.
  void clearUnreadQrCodes() {
    if (_unreadQrCodes.isEmpty) return;
    _unreadQrCodes = const [];
    notifyListeners();
  }

  Future<CabinType?> _resolveDeviceMode() async {
    final raw = await _settings.getDeviceMode();
    if (raw == null) return null;
    return CabinType.values.firstWhereOrNull((t) => t.name == raw || 'CabinType.${t.name}' == raw);
  }

  /// [SWREQ-UI-NAV-001] Kabin işlemi sürerken navigasyon reddedilir.
  /// UI zaten kilitli menüleri pasifleştiriyor; bu kontrol UI dışından
  /// (ör. ileride eklenecek kısayollar) tetiklenen geçişlere karşı ikinci
  /// savunma katmanıdır.
  ///
  /// [force] yalnızca oturum sonlanması gibi sistem kaynaklı zorunlu
  /// geçişler içindir — kullanıcı aksiyonlarından ASLA true verilmez.
  bool _isNavigationBlocked(String action, {bool force = false}) {
    if (force || !_navigationLock.isLocked) return false;

    MedLogger.warn(
      unit: LogUnit.ui,
      swreq: 'SWREQ-UI-NAV-001',
      message: 'Kabin işlemi sürerken navigasyon reddedildi',
      context: {'action': action, 'activeRoute': _activeRoute},
    );
    return true;
  }

  void navigateTo(dynamic destination, {bool force = false}) {
    if (_isNavigationBlocked('navigateTo:$destination', force: force)) return;

    final route = switch (destination) {
      int id => _flattenedMenus?.firstWhereOrNull((m) => m.id == id)?.slug ?? 'dashboard',
      String path => path,
      _ => 'dashboard',
    };

    // [SWREQ-CORE-LOG-003] Ekran izi — bir işlemin hangi ekranda başladığı.
    MedLogger.setSessionValue('screen', route);
    MedLogger.info(unit: LogUnit.ui, swreq: 'SWREQ-UI-NAV-001', message: 'Ekran: $route');

    if (route == 'dashboard') {
      _activeRoute = 'dashboard';
      _activeCabinId = null;
      _pendingCabinRoute = null;
      notifyListeners();
      return;
    }

    if (_cabinScopedRoutes.contains(route)) {
      // Mobil istasyonda çoklu-kabin/adresleme mimarisi hiç yok — seçim
      // ekranı atlanır, istasyonun tek (mobil) kabinine doğrudan gidilir.
      if (_deviceMode == CabinType.mobile) {
        _activeRoute = route;
        _activeCabinId = _station?.cabins.firstOrNull?.id;
        _pendingCabinRoute = null;
        notifyListeners();
        return;
      }

      _pendingCabinRoute = route;
      _activeCabinId = null;
      notifyListeners();
      return;
    }

    // Kabin gerektirmeyen düz bir route — eski taslakta bu dal eksikti,
    // yani menüden normal bir sayfaya geçiş hiçbir şey yapmıyordu.
    _activeRoute = route;
    _pendingCabinRoute = null;
    _activeCabinId = _deviceMode == CabinType.mobile && _stationWideCabinRoutes.contains(route)
        ? _station?.cabins.firstOrNull?.id
        : null;
    notifyListeners();
  }

  /// Kabin seçim ekranından bir kabine tıklanınca çağrılır — bekleyen route'a
  /// kabin ID'siyle birlikte geçilir.
  void selectCabinForPendingRoute(int cabinId) {
    final target = _pendingCabinRoute;
    if (target == null) return;

    _activeRoute = target;
    _activeCabinId = cabinId;
    _pendingCabinRoute = null;
    notifyListeners();
  }

  /// Operasyon ekranı içinden "kabin değiştir" tetiklenince — aynı hedef
  /// route için seçim ekranına geri döner.
  void changeCabin() {
    if (_isNavigationBlocked('changeCabin')) return;
    if (_deviceMode == CabinType.mobile) return;
    if (!_cabinScopedRoutes.contains(_activeRoute)) return;

    _pendingCabinRoute = _activeRoute;
    _activeCabinId = null;
    notifyListeners();
  }

  /// Kullanıcı değiştiğinde (bekleme ekranından farklı biriyle giriş)
  /// menü yetkilerini yeniden çeker — menüler userId'ye göre filtreleniyor.
  Future<void> reloadMenus() => _fetchMenus();
}
