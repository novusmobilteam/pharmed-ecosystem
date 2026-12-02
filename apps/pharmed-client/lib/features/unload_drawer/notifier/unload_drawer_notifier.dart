import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/hardware/cabin/master_drawer/master_drawer_orchestrator.dart';
import '../../../../core/hardware/hardware.dart';
import '../../../../core/providers/providers.dart';
import '../../dashboard/dashboard.dart';
import 'unload_drawer_state.dart';

final unloadDrawerNotifierProvider = NotifierProvider<UnloadDrawerNotifier, UnloadDrawerState>(
  UnloadDrawerNotifier.new,
);

class UnloadDrawerNotifier extends Notifier<UnloadDrawerState> {
  late final MasterDrawerOrchestrator _orchestrator;
  UnloadDrawerMode _mode = UnloadDrawerMode.drawer;

  /// İstasyon geneli kabin kapsamı — kabin seçim adımı yok. İade çekmecesi
  /// GÖRÜNTÜLENEN kabinden açılır; açılışta iade çekmecesi olan ilk kabin
  /// görüntülenir.
  final StationCabinScope scope = StationCabinScope();

  int get _cabinId => scope.viewedCabinId ?? 0;

  /// Görüntülenen kabinde iade çekmecesi tanımlı mı.
  bool get viewedCabinHasReturnDrawer => _hasReturnDrawer(scope.viewedCabinId);

  bool _hasReturnDrawer(int? cabinId) => scope.groupsOf(cabinId).any((g) => g.isReturnDrawer);

  GetReturnDrawerMedicinesUseCase get _getDrawerMedicines => ref.read(getReturnDrawerMedicinesUseCaseProvider);
  UnloadReturnDrawerUseCase get _unloadDrawer => ref.read(unloadReturnDrawerUseCaseProvider);
  GetReturnBoxMedicinesUseCase get _getBoxMedicines => ref.read(getReturnBoxMedicinesUseCaseProvider);
  UnloadReturnBoxUseCase get _unloadBox => ref.read(unloadReturnBoxUseCaseProvider);

  @override
  UnloadDrawerState build() {
    _orchestrator = MasterDrawerOrchestrator(ref: ref);
    _orchestrator.init(onStageChange: _onDrawerStage);
    ref.onDispose(() => _endFlow('screenClosed'));
    ref.onDispose(_orchestrator.dispose);
    return const UnloadDrawerUninitialized();
  }

  /// İade çekmecesi boşaltma işleminin log akışı (#343).
  String? _flowId;

  void _endFlow(String result) {
    final id = _flowId;
    _flowId = null;
    if (id != null && MedLogger.currentFlowId == id) MedLogger.endFlow(result);
  }

  Future<void> init(StationCabinsContext ctx) async {
    scope.attach(ctx);
    scope.preferViewed(_hasReturnDrawer);
    _mode = UnloadDrawerMode.drawer;
    state = UnloadDrawerLoading(mode: _mode);
    await _loadItems();
  }

  Future<void> switchMode(UnloadDrawerMode mode) async {
    final s = state;
    if (s is UnloadDrawerExecuting) return; // donanım açıkken mod değişimi engellenir
    if (s is UnloadDrawerSelection && s.mode == mode) return;
    _mode = mode;
    state = UnloadDrawerLoading(mode: mode);
    await _loadItems();
  }

  Future<void> _loadItems() async {
    final result = _mode == UnloadDrawerMode.drawer ? await _getDrawerMedicines.call() : await _getBoxMedicines.call();

    result.when(
      ok: (items) => state = UnloadDrawerSelection(cabinId: _cabinId, mode: _mode, items: items ?? const []),
      error: (e) => state = UnloadDrawerError(
        failure: CabinApiFailure(message: e.message),
        previousState: UnloadDrawerSelection(cabinId: _cabinId, mode: _mode, items: const []),
      ),
    );
  }

  /// Kabin şeridinden kabin değiştirildiğinde — donanım açıkken engellenir.
  void viewCabin(int cabinId) {
    final s = state;
    if (s is UnloadDrawerExecuting) return;
    if (s is UnloadDrawerError && s.previousState is UnloadDrawerExecuting) return;
    if (!scope.view(cabinId)) return;
    switch (s) {
      case UnloadDrawerSelection sel:
        state = sel.copyWith(cabinId: cabinId);
      case UnloadDrawerError(previousState: UnloadDrawerSelection sel):
        state = sel.copyWith(cabinId: cabinId);
      default:
        break;
    }
  }

  void toggleItem(int itemId) {
    final s = state;
    if (s is! UnloadDrawerSelection || s.isSubmitting) return;
    final next = Set<int>.from(s.selectedIds);
    next.contains(itemId) ? next.remove(itemId) : next.add(itemId);
    state = s.copyWith(selectedIds: next);
  }

  void onSearchChanged(String value) {
    final s = state;
    if (s is! UnloadDrawerSelection) return;
    state = s.copyWith(search: value);
  }

  Future<void> confirmBoxUnload() async {
    final s = state;
    if (s is! UnloadDrawerSelection || s.mode != UnloadDrawerMode.box || !s.canConfirm) return;

    state = s.copyWith(isSubmitting: true);
    final result = await _unloadBox.call(s.selectedIds.toList());

    result.when(
      ok: (_) => _loadItems(),
      error: (e) => state = UnloadDrawerError(
        failure: CabinApiFailure(message: e.message),
        previousState: s.copyWith(isSubmitting: false),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // DRAWER MODU — donanımlı, tek adım (queue yok)
  // ---------------------------------------------------------------------

  /// CabinDesign'da işaretlenmiş iade çekmecesinin unit'i üzerinden açılış
  /// assignment'ı üretir — refund'daki _resolveReturnDrawerAssignment ile
  /// aynı kaynak, medicine taşımaya gerek yok (execution kartında item
  /// listesi zaten notifier state'inden geliyor, assignment.medicine'e
  /// bağımlı değil).
  MedicineAssignment? _resolveReturnDrawerAssignment() {
    final group = scope.viewedGroups.firstWhereOrNull((g) => g.isReturnDrawer);
    final unit = group?.units.firstOrNull;
    if (group == null || unit == null) return null;

    final resolvedUnit = unit.drawerSlot == null ? unit.copyWith(drawerSlot: group.slot) : unit;

    return MedicineAssignment.empty(cabinDrawerId: unit.id ?? 0).copyWith(drawerUnit: resolvedUnit);
  }

  Future<void> startDrawerUnload() async {
    final s = state;
    if (s is! UnloadDrawerSelection || s.mode != UnloadDrawerMode.drawer || s.items.isEmpty) return;

    final assignment = _resolveReturnDrawerAssignment();
    if (assignment == null) {
      state = UnloadDrawerError(
        failure: const CabinValidationFailure(reason: CabinValidationReason.noValidTargets),
        previousState: s,
      );
      return;
    }

    // ÖN SEÇİM kalktı — kullanıcı hangi ilaçları fiziksel çekmecede
    // gördüyse execution ekranında işaretleyecek. Bu yüzden s.items'ın
    // TAMAMI execution state'ine taşınır, selectedIds boş başlar.
    state = UnloadDrawerExecuting(cabinId: _cabinId, items: s.items, assignment: assignment);
    _flowId = MedLogger.beginFlow('returnDrawerUnload', context: {'items': s.items.length});
    await _orchestrator.open(assignment: assignment);
  }

  void toggleExecutingItem(int itemId) {
    final s = state;
    if (s is! UnloadDrawerExecuting || s.isSaving) return;
    final next = Set<int>.from(s.selectedIds);
    next.contains(itemId) ? next.remove(itemId) : next.add(itemId);
    state = s.copyWith(selectedIds: next);
  }

  void _onDrawerStage(MasterDrawerStage? previous, MasterDrawerStage current) {
    switch (current) {
      case MasterDrawerClosed():
        _onDrawerClosedAfterUnload();
      case MasterDrawerFailed(:final failure, :final detail):
        _onDrawerFailed(failure, detail);
      default:
        break; // MasterDrawerOpened: kübik lid komutu yok, kullanıcı bekleniyor
    }
  }

  Future<void> confirmDrawerUnload() async {
    final s = state;
    if (s is! UnloadDrawerExecuting || s.isSaving || s.selectedIds.isEmpty) return;
    state = s.copyWith(isSaving: true);

    // Artık s.items (tümü) değil, kullanıcının işaretlediği s.selectedItems.
    final ids = s.selectedItems.map((e) => e.id).whereType<int>().toList();
    final result = await _unloadDrawer.call(ids);

    result.when(
      ok: (_) {
        final current = state;
        if (current is UnloadDrawerExecuting) {
          state = current.copyWith(status: CabinOperationJobStatus.completed, isSaving: false);
        }
        _orchestrator.confirmClose();
      },
      error: (e) => state = UnloadDrawerError(
        failure: CabinApiFailure(message: e.message),
        previousState: s.copyWith(isSaving: false),
        isQueueError: true,
      ),
    );
  }

  Future<void> _onDrawerClosedAfterUnload() async {
    _endFlow('completed');
    await _orchestrator.stop();
    _mode = UnloadDrawerMode.drawer;
    state = UnloadDrawerLoading(mode: _mode);
    await _loadItems();
  }

  void _onDrawerFailed(MasterDrawerFailure failure, String? detail) {
    final s = state;
    if (s is! UnloadDrawerExecuting) return;
    state = UnloadDrawerError(
      failure: CabinMasterDrawerFailure(failure: failure, detail: detail),
      previousState: s.copyWith(isSaving: false),
      isQueueError: true,
    );
  }

  Future<void> continueAfterError() async {
    final s = state;
    if (s is! UnloadDrawerError || s.previousState is! UnloadDrawerExecuting) return;
    _endFlow('endedAfterError');
    await _orchestrator.stop();
    _mode = UnloadDrawerMode.drawer;
    state = UnloadDrawerLoading(mode: _mode);
    await _loadItems();
  }

  Future<void> abortAfterError() async {
    final s = state;
    if (s is! UnloadDrawerError || s.previousState is! UnloadDrawerExecuting) return;
    _endFlow('endedAfterError');
    await _orchestrator.stop();
    _mode = UnloadDrawerMode.drawer;
    state = UnloadDrawerLoading(mode: _mode);
    await _loadItems();
  }

  void dismissError() {
    final s = state;
    if (s is UnloadDrawerError) state = s.previousState;
  }
}
