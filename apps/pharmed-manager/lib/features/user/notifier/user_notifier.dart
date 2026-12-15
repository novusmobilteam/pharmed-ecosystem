import 'package:flutter/material.dart';

import '../../../core/core.dart';

class UserNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<User>, SidePanelMixin<User, Never> {
  /// Yeni tablo kaydırdıkça sonraki sayfayı ekler.
  @override
  bool get accumulatePages => true;

  final GetUsersUseCase _getUsersUseCase;
  final DeleteUserUseCase _deleteUserUseCase;
  final BulkUpdateValidDateUseCase _bulkUpdateValidDateUseCase;

  UserNotifier({
    required GetUsersUseCase getUsersUseCase,
    required DeleteUserUseCase deleteUserUseCase,
    required BulkUpdateValidDateUseCase bulkUpdateValidDateUseCase,
  }) : _getUsersUseCase = getUsersUseCase,
       _deleteUserUseCase = deleteUserUseCase,
       _bulkUpdateValidDateUseCase = bulkUpdateValidDateUseCase;

  final OperationKey deleteOp = OperationKey.delete();
  final OperationKey updateValidDateOp = OperationKey.custom('update_valid_date');

  final Map<UserType, int> _totalCountByType = {UserType.normal: 0, UserType.timeBased: 0, UserType.temporary: 0};

  UserType _selectedCategory = UserType.normal;
  UserType get selectedCategory => _selectedCategory;

  List<User> _selectedUsers = [];
  DateTime validDate = DateTime.now();

  bool get isFetching => isTableLoading;
  bool get showValidDateIcon => _selectedCategory == UserType.timeBased && _selectedUsers.isNotEmpty;

  /// Seçili tipin yüklenmiş kullanıcıları (kaydırdıkça sayfa eklenir).
  List<User> get users => items;

  /// Sekme sayacı (tip başına toplam kayıt).
  int countOf(UserType type) => _totalCountByType[type] ?? 0;

  /// Toplu işlem için seçili kullanıcılar.
  List<User> get selectedUsers => List.unmodifiable(_selectedUsers);

  /// Pagination footer için: seçili tipin toplam kayıt sayısı
  int get currentTypeTotal => _totalCountByType[_selectedCategory] ?? 0;

  List<TableSideCategory> tableCategories(BuildContext context) => [
    TableSideCategory(
      id: UserType.normal.name,
      label: context.l10n.user_categoryNormalLabel,
      count: _totalCountByType[UserType.normal] ?? 0,
    ),
    TableSideCategory(
      id: UserType.timeBased.name,
      label: context.l10n.user_categoryTimeBasedLabel,
      count: _totalCountByType[UserType.timeBased] ?? 0,
    ),
    TableSideCategory(
      id: UserType.temporary.name,
      label: context.l10n.user_categoryTemporaryLabel,
      count: _totalCountByType[UserType.temporary] ?? 0,
    ),
  ];

  /// İlk açılış: sekme sayıları + seçili tipin ilk sayfası.
  Future<void> init() async {
    await Future.wait([_refreshCounts(), fetch()]);
  }

  /// Üç tipin toplam kayıt sayısı (sekme sayaçları) — take=1 sorgularıyla.
  Future<void> _refreshCounts() async {
    try {
      final results = await Future.wait([
        for (final type in UserType.values) _getUsersUseCase.call(GetUsersParams(type: type, skip: 0, take: 1)),
      ]);
      for (var i = 0; i < UserType.values.length; i++) {
        _totalCountByType[UserType.values[i]] = results[i].data?.totalCount ?? 0;
      }
      notifyListeners();
    } catch (e, st) {
      // #351 — sessizce yutulmuyor; sayılar boş kalırsa nedeni logda görünür.
      MedLogger.error(
        unit: LogUnit.ui,
        swreq: 'SWREQ-MGR-USER-001',
        message: 'Kullanıcı sayıları yüklenemedi',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      fetchMethod: (skip, take) {
        return _getUsersUseCase.call(
          GetUsersParams(type: _selectedCategory, skip: skip, take: take, search: searchQuery),
        );
      },
    );
    _totalCountByType[_selectedCategory] = totalCount;
    notifyListeners();
  }

  void selectCategory(UserType type) {
    if (_selectedCategory == type) return;
    _selectedCategory = type;
    _selectedUsers.clear();
    resetFilters(notify: false);
    notifyListeners();
    fetch();
  }

  void selectUsers(Set<User> selected) {
    _selectedUsers = selected.toList();
    notifyListeners();
  }

  Future<void> deleteUser(User user, {String? successMessage}) async {
    await executeVoid(
      deleteOp,
      operation: () => _deleteUserUseCase.call(user.id ?? 0),
      // Sayaçlar + seçili tipin listesi tazelenir.
      onSuccess: () => Future.wait([_refreshCounts(), fetch()]),
      successMessage: successMessage,
    );
  }

  Future<void> updateValidDate({String? successMessage}) async {
    final ids = _selectedUsers.map((u) => u.id ?? 0).toList();
    await executeVoid(
      updateValidDateOp,
      operation: () => _bulkUpdateValidDateUseCase.call(BulkUpdateValidDateParams(date: validDate, ids: ids)),
      onSuccess: () {
        _selectedUsers.clear();
        fetch();
      },
      successMessage: successMessage,
    );
  }

  @override
  void dispose() {
    cancelSearchDebounce();
    super.dispose();
  }
}
