import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/providers/usecase_providers.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import '../../../core/mixins/api_request_mixin.dart';
import '../../../core/mixins/pagination_mixin.dart';

final drugActivityNotifierProvider = ChangeNotifierProvider.autoDispose<DrugActivityNotifier>((ref) {
  return DrugActivityNotifier(
    getCurrentStationDrugActivityUseCase: ref.watch(getCurrentStationDrugActivityUseCaseProvider),
  );
});

/// İlaç Aktivite durum sekmeleri (Claude Design "Rapor – Client İlaç Aktivite").
/// Her sekme sunucuya `detailStatusId` filtresi olarak gider.
enum DrugActivityTab {
  all([]),
  applied([PrescriptionMovementType.applied]),
  returns([PrescriptionMovementType.returnPending, PrescriptionMovementType.returned]),
  waste([PrescriptionMovementType.wastaged, PrescriptionMovementType.destructed]);

  const DrugActivityTab(this.types);
  final List<PrescriptionMovementType> types;
}

class DrugActivityNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<PrescriptionItemMovement> {
  final GetCurrentStationDrugActivityUseCase _getCurrentStationDrugActivityUseCase;

  DrugActivityNotifier({required GetCurrentStationDrugActivityUseCase getCurrentStationDrugActivityUseCase})
    : _getCurrentStationDrugActivityUseCase = getCurrentStationDrugActivityUseCase {
    // Tasarım: ekran "Bugün" ile açılır (setDateRange yüklemeyi başlatır).
    final now = ServerClock.now();
    setDateRange(DateTimeRange(start: now.startOfDay, end: now.endOfDay));
  }

  OperationKey fetchOp = OperationKey.fetch();

  @override
  bool get accumulatePages => true;

  DrugActivityTab _tab = DrugActivityTab.all;
  DrugActivityTab get tab => _tab;

  /// Detayı açık hareket.
  PrescriptionItemMovement? _selected;
  PrescriptionItemMovement? get selected => _selected;

  void selectTab(DrugActivityTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    _selected = null;
    resetFilters(notify: false, resetDate: false);
    notifyListeners();
    fetch();
  }

  void select(PrescriptionItemMovement? item) {
    _selected = (item != null && _selected?.id == item.id) ? null : item;
    notifyListeners();
  }

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      op: fetchOp,
      fetchMethod: (skip, take) => _getCurrentStationDrugActivityUseCase.call(
        params: PagedQueryParams(
          skip: skip,
          take: take,
          searchQuery: searchQuery,
          startDate: startDate,
          endDate: endDate,
          filters: _tab.types.isEmpty ? null : [Filter.inList('detailStatusId', _tab.types.map((t) => t.id).toList())],
        ),
      ),
    );
  }
}
