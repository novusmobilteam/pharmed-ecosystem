import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

class RoleTableNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<Role> {
  /// Yeni tablo kaydırdıkça sonraki sayfayı ekler.
  @override
  bool get accumulatePages => true;

  final GetRolesUseCase _getRolesUseCase;

  RoleTableNotifier({required GetRolesUseCase getRolesUseCase}) : _getRolesUseCase = getRolesUseCase;

  OperationKey fetchOp = OperationKey.fetch();

  bool get isFetching => isTableLoading;

  String _searchQuery = '';

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      fetchMethod: (int skip, int take) async {
        return _getRolesUseCase.call(GetRolesParams(search: _searchQuery, skip: skip, take: take));
      },
    );
  }
}
