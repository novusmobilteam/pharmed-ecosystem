import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

class BranchNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<Branch> {
  /// Yeni tablo kaydırdıkça sonraki sayfayı ekler.
  @override
  bool get accumulatePages => true;

  final GetBranchesUseCase _getBranchesUseCase;
  final DeleteBranchUseCase _deleteBranchUseCase;

  BranchNotifier({required GetBranchesUseCase getBranchesUseCase, required DeleteBranchUseCase deleteBranchUseCase})
    : _getBranchesUseCase = getBranchesUseCase,
      _deleteBranchUseCase = deleteBranchUseCase;

  OperationKey deleteOp = OperationKey.delete();
  OperationKey fetchOp = OperationKey.fetch();

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      fetchMethod: (skip, take) =>
          _getBranchesUseCase.call(GetBranchesParams(skip: skip, take: take, search: searchQuery)),
    );
  }

  Future<void> deleteBranch(Branch branch, {Function(String? msg)? onFailed, Function(String? msg)? onSuccess}) async {
    await executeVoid(
      deleteOp,
      operation: () => _deleteBranchUseCase.call(branch),
      onSuccess: () {
        onSuccess?.call(null);
        fetch();
      },
      onFailed: (error) => onFailed?.call(error.message),
    );
  }
}
