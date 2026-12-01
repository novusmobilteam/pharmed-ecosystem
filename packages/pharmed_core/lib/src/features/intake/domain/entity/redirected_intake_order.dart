import 'package:equatable/equatable.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:collection/collection.dart';

class RedirectedIntakeOrder extends Equatable {
  const RedirectedIntakeOrder({
    required this.id,
    this.prescriptionDetailId,
    this.dosePiece,
    this.time,
    this.firstDoseEmergency = false,
    this.askDoctor = false,
    this.inCaseOfNecessity = false,
    this.medicine,
    this.hospitalization,
    this.sendStationName,
    this.sendServiceName,
    this.sendUserName,
    this.receiveDate,
    this.isCancel = false,
    this.stocks = const [],
    this.prescriptionItem,
    this.isEquivalent = false,
  });

  final int id; // check/complete'e giden id
  final int? prescriptionDetailId;
  final double? dosePiece;
  final DateTime? time;
  final bool firstDoseEmergency;
  final bool askDoctor;
  final bool inCaseOfNecessity;
  final Medicine? medicine;
  final Hospitalization? hospitalization;
  final String? sendStationName;
  final String? sendServiceName;
  final String? sendUserName;
  final DateTime? receiveDate;
  final bool isCancel;
  final List<CabinStock> stocks;
  final PrescriptionItem? prescriptionItem;
  final bool isEquivalent;

  bool get isPending => receiveDate == null && !isCancel;

  /// Mevcut intake pipeline'ına sokabilmek için IntakeItem'a çevirir.
  ///
  /// [SWREQ-CLI-MINTAKE-REDIRECT-001] Kalemin id'si REÇETE KALEMİ id'sidir
  /// (prescriptionDetailId) — referral id ([id]) reçete kalemi id'leriyle
  /// çakışabileceği için seçim/şahit/doz anahtarı olarak kullanılmaz; check ve
  /// kayıt `redirectedOrder.id` ile yapılır (#307).
  IntakeItem toIntakeItem() {
    // Reçete dozu ölçü birimi adedi, stok adet — ölçü birimli ilaçta 3 × 10 mg
    // 100 mg'lık şişenin 0,3'ü (#301).
    final dose = dosePiece ?? 0;
    final neededPieces = medicine?.prescriptionStockPiecesOf(dose) ?? dose;
    final resolvedStock =
        stocks.firstWhereOrNull((s) => (s.quantity ?? 0) >= neededPieces - 1e-6) ?? stocks.firstOrNull;

    // Yönlendirilen order yanıtındaki stoklar gerçek bir atama taşımıyor;
    // CabinStockMapper cabinDrawrDetail zincirinden STOKSUZ sentetik bir
    // assignment kuruyor. hasNoStock ve doz sınırları assignment.stocks'a
    // baktığı için alınacak stok atamaya eklenir. Ordered check de yalnızca
    // resolvedStock'tan tek detay ürettiğinden kapsam bununla aynı.
    final assignment = resolvedStock == null ? null : resolvedStock.assignment?.copyWith(stocks: [resolvedStock]);

    return IntakeItem(
      id: prescriptionDetailId ?? id,
      type: IntakeType.ordered,
      medicine: medicine,
      dosePiece: dosePiece,
      prescriptionDose: dosePiece,
      firstDoseEmergency: firstDoseEmergency,
      askDoctor: askDoctor,
      inCaseOfNecessity: inCaseOfNecessity,
      assignment: assignment,
      stock: resolvedStock,
      redirectedOrder: this,
      // Kart "Reçete Tarihi"ni ve reçeteyi yazanı bunlardan okur.
      time: time,
      prescriptionItem: prescriptionItem,
    );
  }

  @override
  List<Object?> get props => [
    id,
    prescriptionDetailId,
    dosePiece,
    time,
    medicine,
    hospitalization,
    sendStationName,
    sendServiceName,
    sendUserName,
    receiveDate,
    isCancel,
    stocks,
  ];
}
