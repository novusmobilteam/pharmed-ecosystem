import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/mixins/api_request_mixin.dart';
import 'package:pharmed_client/core/mixins/witness_mixin.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../../core/cache/witness_session_store.dart';
import '../../../../core/hardware/printer/printer.dart';
import '../../../../core/providers/providers.dart';
import '../../../auth/auth.dart';
import '../../../dashboard/dashboard.dart';
import 'waste_medicine_group.dart';

// [SWREQ-CLI-MWASTE-002] [IEC 62304 §5.5]
// İlaç-merkezli master kabin FİRE/İMHA akışını yöneten ChangeNotifier.
//
// Donanım/çekmece kuyruğu YOKTUR — "Fire Et"/"İmha Et" İLAÇ (grup) bazında,
// o grupta seçili kalemleri sırayla API'ye gönderir (bkz. skill
// master-cabin-operations §6: fire/imha ayrı bir Executing fazı kullanmaz).
// Şahit atama mantığı MasterIntakeNotifier.addWitness/resolveExistingWitness
// ile birebir aynıdır (WitnessContext üzerinden, bkz. skill patient-gateway).
//
// Sınıf: Class B

enum DisposeType { wastage, destruction }

extension DisposeTypeX on DisposeType {
  String localizedLabel(BuildContext context) => switch (this) {
    DisposeType.wastage => context.l10n.waste_action_wastage,
    DisposeType.destruction => context.l10n.waste_action_destruction,
  };
}

final masterWasteSelectionNotifierProvider = ChangeNotifierProvider<MasterWasteNotifier>((ref) {
  return MasterWasteNotifier(
    authNotifier: ref.read(authNotifierProvider.notifier),
    witnessStore: ref.read(witnessSessionStoreProvider),
    getDisposables: ref.read(getMasterDisposablesUseCaseProvider),
    getStation: ref.read(getCurrentStationUseCaseProvider),
    wastage: ref.read(masterWastageUseCaseProvider),
    destruction: ref.read(masterDestructionUseCaseProvider),
    receiptService: ref.read(operationReceiptServiceProvider),
  );
});

class MasterWasteNotifier extends ChangeNotifier with ApiRequestMixin, WitnessMixin<DisposableItem> {
  MasterWasteNotifier({
    required AuthNotifier authNotifier,
    required WitnessSessionStore witnessStore,
    required GetMasterDisposablesUseCase getDisposables,
    required GetCurrentStationUseCase getStation,
    required MasterWastageUseCase wastage,
    required MasterDestructionUseCase destruction,
    required OperationReceiptService receiptService,
  }) : _authNotifier = authNotifier,
       _witnessStore = witnessStore,
       _getDisposables = getDisposables,
       _wastage = wastage,
       _destruction = destruction,
       _receiptService = receiptService;

  final AuthNotifier _authNotifier;
  final GetMasterDisposablesUseCase _getDisposables;
  final MasterWastageUseCase _wastage;
  final MasterDestructionUseCase _destruction;
  final OperationReceiptService _receiptService;
  final WitnessSessionStore _witnessStore;

  final OperationKey fetchDisposablesOp = OperationKey.custom('fetch-disposables');
  final OperationKey submitOp = OperationKey.submit();
  bool get isSubmitting => isLoading(submitOp);

  Station? _currentStation;

  Hospitalization? _selectedHospitalization;
  Hospitalization? get selectedHospitalization => _selectedHospitalization;

  List<DisposableItem> _disposables = [];
  List<DisposableItem> get disposables => _disposables;

  List<WasteMedicineGroup> get groups => WasteMedicineGroup.groupByMedicineName(_disposables);

  final Set<int> _selectedItemIds = {};
  Set<int> get selectedItemIds => Set.unmodifiable(_selectedItemIds);
  bool isSelected(int itemId) => _selectedItemIds.contains(itemId);

  final Map<int, double> _wasteQuantities = {};

  num amountFor(int itemId) {
    final item = _disposables.firstWhereOrNull((it) => it.id == itemId);
    return _wasteQuantities[itemId] ?? item?.dosePiece ?? 0;
  }

  /// [SWREQ-CORE-MED-UNIT-001] Ölçü birimli ilaçta fire/imha miktarı order
  /// miktarına sabittir — kullanıcı değiştiremez (#301).
  bool isFixedAmount(int itemId) {
    final medicine = _disposables.firstWhereOrNull((it) => it.id == itemId)?.medicine;
    return medicine is Drug && medicine.isMeasureUnit;
  }

  /// Uygulanmış dozdan (item.dosePiece) fazlası fire/imha edilemez.
  num maxAmountFor(int itemId) {
    final item = _disposables.firstWhereOrNull((it) => it.id == itemId);
    return item?.dosePiece ?? 0;
  }

  String? _submittingGroupName;
  DisposeType? _submittingType;

  bool isGroupSubmitting(String groupName, DisposeType type) =>
      isSubmitting && _submittingGroupName == groupName && _submittingType == type;

  Future<void> init(StationCabinsContext ctx) async {
    _currentStation = ctx.station;
  }

  @override
  WitnessSessionStore get witnessStore => _witnessStore;

  void clearSelection() {
    _selectedHospitalization = null;
    _disposables.clear();
    _selectedItemIds.clear();
    _wasteQuantities.clear();
    notifyListeners();
  }

  void selectHospitalization(Hospitalization hosp) {
    if (_selectedHospitalization?.id == hosp.id) {
      clearSelection();
      return;
    }
    _selectedHospitalization = hosp;
    _selectedItemIds.clear();
    _wasteQuantities.clear();
    notifyListeners();
    _fetch();
  }

  Future<void> _fetch() async {
    if (_selectedHospitalization == null) return;
    final id = _selectedHospitalization!.id ?? 0;

    await execute(
      fetchDisposablesOp,
      operation: () => _getDisposables.call(id),
      onData: (items) {
        _disposables = reapplyConfirmedWitnesses(items);
        notifyListeners();
      },
    );
  }

  void toggleItem(int itemId) {
    if (isSubmitting) return;
    if (_selectedItemIds.contains(itemId)) {
      _selectedItemIds.remove(itemId);
    } else {
      _selectedItemIds.add(itemId);
    }
    notifyListeners();
  }

  void updateAmount(int itemId, double amount, {void Function(String message)? onFailed}) {
    if (isSubmitting || isFixedAmount(itemId)) return;
    if (amount <= 0) {
      onFailed?.call(contextlessL10n().waste_error_amountZero);
      return;
    }
    final max = maxAmountFor(itemId);
    if (amount > max) {
      onFailed?.call(contextlessL10n().waste_error_wastageAmountExceeded);
      return;
    }
    _wasteQuantities[itemId] = amount;
    notifyListeners();
  }

  Future<void> disposeGroup(
    WasteMedicineGroup group,
    DisposeType type, {
    VoidCallback? onSuccess,
    void Function(String message)? onFailed,
    void Function(PrinterFailureReason reason)? onReceiptFailed,
  }) async {
    if (isSubmitting) return;

    final selected = group.items.where((i) => _selectedItemIds.contains(i.id)).toList();
    if (selected.isEmpty) return; // buton zaten disabled ama savunma amaçlı

    _submittingGroupName = group.name;
    _submittingType = type;
    notifyListeners();

    var successCount = 0;
    String? failureMessage;
    // [SWREQ-PRN-095] Fişe yalnızca kaydı başarılı kalemler girer.
    final receiptLines = <OperationReceiptLine>[];

    for (final item in selected) {
      var succeeded = false;
      // Başarıda miktar listeden silindiği için kayıttan ÖNCE okunur.
      final quantity = amountFor(item.id);

      await _submitOne(
        item,
        type,
        onSuccess: () {
          succeeded = true;
          _selectedItemIds.remove(item.id);
          _wasteQuantities.remove(item.id);
        },
        onFailed: (message) => failureMessage = message,
      );

      if (succeeded) {
        successCount++;
        receiptLines.add(
          OperationReceiptLine(
            medicineName: item.medicine?.name ?? '—',
            // Reçete adedi → hacim: 2 × 20 ml → "40 ml" (#301).
            quantityLabel: item.medicine?.dispensedQuantityLabel(item.medicine!.prescriptionAmountOf(quantity)) ??
                receiptQuantityLabel(null, quantity),
            hospitalization: item.hospitalization,
            barcode: item.medicine?.barcode,
          ),
        );
      } else {
        break; // İlk hatada kuyruğu durdur — kalan seçili item'lara dokunma.
      }
    }

    _submittingGroupName = null;
    _submittingType = null;
    notifyListeners();

    if (receiptLines.isNotEmpty) {
      unawaited(
        _printReceipt(type, receiptLines, onReceiptFailed: onReceiptFailed),
      );
    }

    // En az bir başarılı gönderim olduysa liste artık sunucuyla senkron değildir —
    // item başına DEĞİL, döngü bitince TEK seferde yeniden çekilir.
    if (successCount > 0) {
      await _fetch();
    }

    if (failureMessage != null) {
      onFailed?.call(failureMessage!);
    } else {
      onSuccess?.call();
    }
  }

  /// Best-effort: yazdırma hatası fire/imha kaydını etkilemez, yalnızca bildirilir.
  Future<void> _printReceipt(
    DisposeType type,
    List<OperationReceiptLine> lines, {
    void Function(PrinterFailureReason reason)? onReceiptFailed,
  }) async {
    final result = await _receiptService.printOperation(
      kind: switch (type) {
        DisposeType.wastage => OperationReceiptKind.wastage,
        DisposeType.destruction => OperationReceiptKind.destruction,
      },
      lines: lines,
    );
    result.when(ok: (_) {}, error: (e) => onReceiptFailed?.call(printerFailureReasonOf(e)));
  }

  Future<void> _submitOne(
    DisposableItem item,
    DisposeType type, {
    VoidCallback? onSuccess,
    void Function(String message)? onFailed,
  }) async {
    final amount = amountFor(item.id);
    final params = WasteParams(
      prescriptionItemId: item.id,
      witnessId: item.witnessContext.witness?.id,
      // Reçete adedi → backend birimi: ölçü birimli ilaçta ml (2 × 20 ml → 40) (#301).
      quantity: item.medicine?.prescriptionAmountOf(amount) ?? amount.toDouble(),
    );

    await executeVoid(
      submitOp,
      operation: () => type == DisposeType.wastage ? _wastage.call(params) : _destruction.call(params),
      onFailed: (error) => onFailed?.call(error.message),
      onSuccess: () => onSuccess?.call(),
    );
  }

  @override
  int? get currentWitnessUserId => _authNotifier.currentUser?.id;

  @override
  int idOf(DisposableItem item) => item.id;

  @override
  bool needsWitness(DisposableItem item) => item.needsWitness(currentStation: _currentStation);

  @override
  DisposableItem withWitness(DisposableItem item, User witness) =>
      item.copyWith(witnessContext: item.witnessContext.copyWith(witness: witness));

  @override
  WitnessContext witnessContextOf(DisposableItem item) => item.witnessContext;

  void addWitness(int itemId, User user) {
    final target = _disposables.firstWhereOrNull((i) => i.id == itemId);
    if (target == null) return;
    _disposables = applyWitness(target: target, user: user, pool: _disposables);
    notifyListeners();
  }
}
