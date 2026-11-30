// [SWREQ-CORE-CABINOP-008] [IEC 62304 §5.5]
//
// Dolum/sayım/boşaltma hedeflerini backend'in tek satırlık kayıt formatına
// çevirir. Kübikte tek satır, birim dozda göz sayısı kadar satır üretilir.
// Hangi miktar alanının gönderileceği [CabinOperationMode]'dan gelir;
// alanı olmayan miktarın key'i JSON'a HİÇ eklenmez. Miktarlar hedefin
// backend değerlerinden okunur — ölçü birimli ilaçta ml, sayım/boşaltmada
// açık şişe kuralı uygulanmış (#301).
//
// Saf domain — Flutter bağımsız.
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// SKT'yi servise günün SONU (23:59:59) olarak gönderir.
///
/// Seçilen tarih gün başı (00:00) olarak tutuluyor; servis SKT'yi şimdiki
/// zamanla karşılaştırdığı için "bugün" seçilen SKT, günün ilk saniyesinden
/// sonra geçmiş sayılıp reddediliyordu. SKT bir gündür — o günün sonuna kadar
/// geçerlidir.
String? miadToJson(DateTime? miad) {
  if (miad == null) return null;
  return DateTime(miad.year, miad.month, miad.day, 23, 59, 59).toIso8601String();
}

class CabinOperationMedicineParams {
  const CabinOperationMedicineParams({
    required this.materialId,
    required this.cabinDrawerDetailId,
    required this.miadDate,
    required this.shelfNo,
    required this.compartmentNo,
    this.countQuantity,
    this.quantity,
  });

  final int materialId;
  final int cabinDrawerDetailId;

  /// null → sayım alanı yok (boşaltma).
  final double? countQuantity;

  /// null → ikincil miktar yok (sayım).
  final double? quantity;

  final DateTime? miadDate;
  final int shelfNo;
  final int compartmentNo;

  Map<String, dynamic> toJson() => {
    "materialId": materialId,
    "cabinDrawrDetailId": cabinDrawerDetailId,
    if (countQuantity != null) "censusQuantity": countQuantity,
    if (quantity != null) "quantity": quantity,
    "miadDate": miadToJson(miadDate),
    "shelfNo": shelfNo,
    "corpartmentNo": compartmentNo,
  };
}

/// Bir hedefin backend'e gidecek tek bir göz satırı — DTO'dan bağımsız.
/// Dolum/sayım/boşaltma ve dolum listesi mapper'ları bunu kendi DTO'larına çevirir.
typedef CabinOperationCellRow = ({
  int detailId,
  int shelfNo,
  int compartmentNo,
  double? countQuantity,
  double? quantity,
  DateTime? miadDate,
});

abstract final class CabinOperationParamsMapper {
  static List<CabinOperationMedicineParams> toParams(CabinOperationDrawerJob job) => [
    for (final target in job.targets) ...toParamsForTarget(target),
  ];

  static List<CabinOperationMedicineParams> toParamsForTarget(CabinOperationTarget target) {
    final materialId = target.assignment.medicine?.id ?? 0;
    return [
      for (final r in cellRows(target))
        CabinOperationMedicineParams(
          materialId: materialId,
          cabinDrawerDetailId: r.detailId,
          countQuantity: r.countQuantity,
          quantity: r.quantity,
          miadDate: r.miadDate,
          shelfNo: r.shelfNo,
          compartmentNo: r.compartmentNo,
        ),
    ];
  }

  /// Hedefin göz satırları: kübikte / serum avadanlığında (girdi varsa) tek satır, birim dozda göz
  /// sayısı kadar satır. Adres, miktar alanları ve SKT kuralı tek yerde.
  static List<CabinOperationCellRow> cellRows(CabinOperationTarget target) {
    final mode = target.mode;
    final assignment = target.assignment;
    final unit = assignment.drawerUnit;

    CabinOperationCellRow row(
      int detailId,
      int shelfNo,
      int compartmentNo,
      double count,
      double secondary,
      DateTime? miad,
    ) => (
      detailId: detailId,
      shelfNo: shelfNo,
      compartmentNo: compartmentNo,
      countQuantity: mode.hasCountField ? count : null,
      quantity: mode.hasSecondaryField ? secondary : null,
      miadDate: miad,
    );

    if (target.isKubik) {
      if (!target.showsCount && !target.hasEntry) return const [];

      final isEmpty = (target.cubicCount ?? 0) == 0 && target.cubicSecondary == 0;
      // Serum avadanlığı: göz kaydı atamanın kendisinde; göz no = raftaki sıra.
      final serumCellId = assignment.cabinDrawerDetailId;
      final serumCell = serumCellId == null
          ? null
          : assignment.cabinDrawerDetail?.firstWhereOrNull((c) => c.id == serumCellId);
      return [
        row(
          serumCellId ?? assignment.cabinDrawerDetail?.firstOrNull?.id ?? 0,
          unit?.orderNo ?? 1,
          serumCellId != null ? (serumCell?.stepNo ?? 0) : (unit?.compartmentNo ?? 0),
          target.backendCubicCount,
          target.backendCubicSecondary,
          // Birim dozla aynı kural: backend SKT'yi zorunlu tutuyor.
          isEmpty ? kEmptyCellMiad : target.cubicMiad,
        ),
      ];
    }
    final cells = assignment.cabinDrawerDetail ?? const <DrawerCell>[];
    return [
      for (var i = 0; i < target.steps.length; i++)
        () {
          final step = target.steps[i];
          // Göz kaydı pozisyonla değil stepNo ile bulunur — backend sırasız gönderiyor.
          final cell = cells.firstWhereOrNull((c) => c.stepNo == i + 1);
          final isEmpty = (step.countQuantity ?? 0) == 0 && (step.secondaryQuantity ?? 0) == 0;
          return row(
            cell?.id ?? 0,
            unit?.compartmentNo ?? 0,
            cell?.stepNo ?? i + 1,
            target.backendStepCount(i),
            target.backendStepSecondary(i),
            // Backend SKT'yi zorunlu tutuyor — boş göze işaret tarihi gider.
            isEmpty ? kEmptyCellMiad : (step.miadDate ?? target.singleMiad),
          );
        }(),
    ];
  }
}
