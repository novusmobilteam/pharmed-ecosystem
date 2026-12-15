import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import 'package:pharmed_manager/core/core.dart';

import '../../auth/notifier/auth_notifier.dart';

class HomeNotifier extends ChangeNotifier with ApiRequestMixin {
  final GetFilteredMenusUseCase _getFilteredMenusUseCase;
  final AuthNotifier _authNotifier;

  HomeNotifier({required GetFilteredMenusUseCase getFilteredMenusUseCase, required AuthNotifier authNotifier})
    : _getFilteredMenusUseCase = getFilteredMenusUseCase,
      _authNotifier = authNotifier {
    _wasLoggedIn = _authNotifier.isLoggedIn;
    _authNotifier.addListener(_onAuthChanged);
  }

  bool _wasLoggedIn = false;

  OperationKey fetchOp = OperationKey.fetch();

  List<MenuItem> _menuTree = [];
  List<MenuItem> get menuItems => _menuTree;

  MenuItem? _activeChildMenu;
  MenuItem? get activeChildMenu => _activeChildMenu;

  List<MenuItem> _flattenedMenus = [];
  List<MenuItem> get allMenuItemsFlattened => _flattenedMenus;

  int _activeTab = 0;
  int get activeTab => _activeTab;

  bool get isFetching => isLoading(fetchOp);

  /// Bu oturumda menü isteği sonuçlandı mı (başarılı ya da hatalı). Login
  /// sonrası ilk frame'de "yetkili menü yok" ekranının yanıp sönmemesi için.
  bool _menusResolved = false;
  bool get menusResolved => _menusResolved;
  bool get isEmpty => _menuTree.isEmpty;

  String? get statusMessage => message(fetchOp);

  AppUser? get currentUser => _authNotifier.currentUser;

  bool get isDashboard => _activeTab == -1;

  MenuItem? get activeMenu {
    final parents = parentMenuItems;
    if (parents.isEmpty || _activeTab < 0 || _activeTab >= parents.length) return null;
    return parents[_activeTab];
  }

  /// Sidebar için parentlar
  List<MenuItem> get parentMenuItems =>
      _menuTree.where((menu) => menu.parentId == null && menu.label != 'Diğer').toList();

  /// Bir alt menünün üst menüsü (breadcrumb, sol menüde grubun açılması).
  /// Üst menünün kendisi verilirse null.
  MenuItem? parentOf(MenuItem item) {
    for (final parent in parentMenuItems) {
      if (parent.children.any((c) => c.id == item.id)) return parent;
    }
    return null;
  }

  /// Menü aramasında seçilebilen ekranlar: alt menüler ve alt menüsü olmayan üst menüler.
  List<MenuItem> get navigableMenus => [
    for (final parent in parentMenuItems)
      if (parent.children.isEmpty) parent else ...parent.children,
  ];

  List<MenuItem> getChildMenuItems(int parentIndex) {
    final parents = parentMenuItems;
    if (parentIndex >= parents.length) return [];
    return parents[parentIndex].children;
  }

  /// Seçili tabın çocukları (Grid için)
  List<MenuItem> get activeTabMenuItems {
    final parents = parentMenuItems;
    if (parents.isEmpty || _activeTab >= parents.length) return [];
    return parents[_activeTab].children;
  }

  Future<void> fetchMenus() async {
    await execute(
      fetchOp,
      operation: () => _getFilteredMenusUseCase.call(userId: _authNotifier.currentUser?.id),
      onData: (data) {
        // İstek uçuştayken oturum kapandıysa eski kullanıcının menüleri yazılmasın.
        if (!_authNotifier.isLoggedIn) return;
        _menusResolved = true;
        _activeTab = 0;
        // Yeni oturum her zaman dashboard'dan başlar.
        _activeChildMenu = null;
        _menuTree = data.tree.sorted((a, b) => (b.orderNo ?? 0).compareTo(a.orderNo ?? 0)).toList();
        _flattenedMenus = data.flattened;
        notifyListeners();
      },
      onFailed: (_) {
        _menusResolved = true;
        notifyListeners();
      },
    );
  }

  void changeTab(MenuItem menu) {
    final index = parentMenuItems.indexOf(menu);
    if (index == -1 || _activeTab == index) return;
    _activeTab = index;
    notifyListeners();
  }

  void selectChild(MenuItem child) {
    debugPrint(child.route);
    _activeChildMenu = child;
    notifyListeners();
  }

  void navigateHome() {
    _activeTab = -1;
    _activeChildMenu = null;
    notifyListeners();
  }

  /// Oturum kapanınca (manuel çıkış, zaman aşımı, 401) navigasyon ve menüler
  /// sıfırlanır: sonraki girişte son açık ekran değil dashboard açılır ve
  /// önceki kullanıcının yetkili menüleri bir sonraki kullanıcıya taşınmaz.
  void _onAuthChanged() {
    final loggedIn = _authNotifier.isLoggedIn;
    if (loggedIn == _wasLoggedIn) return;
    _wasLoggedIn = loggedIn;
    if (loggedIn) return;

    _menuTree = [];
    _flattenedMenus = [];
    _menusResolved = false;
    _activeTab = 0;
    _activeChildMenu = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authNotifier.removeListener(_onAuthChanged);
    super.dispose();
  }
}
