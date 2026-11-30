import 'package:pharmed_core/pharmed_core.dart';

class IntakeParams {
  final IntakeType type;
  final int? hospitalizationId;
  final int? prescriptionDetailId;
  final int? userId;
  final List<IntakeDetail> details;

  /// Uygulama saati geçmiş kalem için gecikme açıklaması (yalnızca ordered).
  final String? overdueDescription;

  /// Stoğun ilacı — detay miktarları (ADET) gönderilirken backend birimine
  /// çevrilir: ölçü birimli ilaçta ml (#301). null → çevrim yok.
  final Medicine? stockMedicine;

  IntakeParams({
    required this.type,
    this.hospitalizationId,
    this.prescriptionDetailId,
    this.userId,
    required this.details,
    this.overdueDescription,
    this.stockMedicine,
  });

  Map<String, dynamic> toJson() {
    var paramKey = type != IntakeType.ordered ? "patientHospitalizationId" : "prescriptionDetailId";
    var paramVal = type != IntakeType.ordered ? hospitalizationId : prescriptionDetailId;
    final description = overdueDescription?.trim();
    return {
      paramKey: paramVal,
      "userId": userId,
      if (description != null && description.isNotEmpty) "delayDescription": description,
      "detail": details.map((x) => x.toJson(stockMedicine)).toList(),
    };
  }
}

/// Bir stok kaydından yapılacak alım. Miktarlar STOK ADEDİdir — ölçü birimli
/// ilaçta kesirli olabilir (40 ml / 100 ml'lik şişe → 0,4) (#301).
class IntakeDetail {
  final int stockId;
  final double dosePiece;

  /// Sayım sonucu gözdeki stok (adet) — kullanıcının şişe sayımı açık şişe
  /// kuralıyla stoğa çevrilmiş haliyle.
  double? censusQuantity;

  IntakeDetail({required this.stockId, required this.dosePiece, this.censusQuantity});

  /// [stockMedicine] verilirse miktarlar backend birimine (ölçü birimli
  /// ilaçta ml) çevrilir.
  Map<String, dynamic> toJson([Medicine? stockMedicine]) {
    final count = censusQuantity;
    return {
      "cabinDrawrStockId": stockId,
      "dosePiece": stockMedicine?.toBackendQuantity(dosePiece) ?? dosePiece,
      "censusQuantity": count == null ? null : (stockMedicine?.toBackendQuantity(count) ?? count),
    };
  }
}
