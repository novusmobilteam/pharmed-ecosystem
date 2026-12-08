// [SWREQ-DATA-INCONSISTENCY-002]
// GET /CabinDrawrStock/mobileExcessStock yanıt satırı (#470).

class MobileExcessStockDto {
  const MobileExcessStockDto({
    this.inconsistencyId,
    this.cabinId,
    this.cabinName,
    this.cabinDrawerDetailId,
    this.drawerOrderNo,
    this.stepNo,
    this.materialId,
    this.materialName,
    this.barcode,
    this.rfidTag,
    this.quantity,
    this.reportedAt,
  });

  final int? inconsistencyId;
  final int? cabinId;
  final String? cabinName;
  final int? cabinDrawerDetailId;
  final int? drawerOrderNo;
  final int? stepNo;
  final int? materialId;
  final String? materialName;
  final String? barcode;
  final String? rfidTag;
  final num? quantity;
  final DateTime? reportedAt;

  factory MobileExcessStockDto.fromJson(Map<String, dynamic> json) => MobileExcessStockDto(
    inconsistencyId: (json['inconsistencyId'] as num?)?.toInt(),
    cabinId: (json['cabinId'] as num?)?.toInt(),
    cabinName: json['cabinName'] as String?,
    cabinDrawerDetailId: (json['cabinDrawrDetailId'] as num?)?.toInt(),
    drawerOrderNo: (json['drawerOrderNo'] as num?)?.toInt(),
    stepNo: (json['stepNo'] as num?)?.toInt(),
    materialId: (json['materialId'] as num?)?.toInt(),
    materialName: json['materialName'] as String?,
    barcode: json['barcode'] as String?,
    rfidTag: json['rfidCardTag'] as String?,
    quantity: json['quantity'] as num?,
    reportedAt: json['reportedAt'] == null ? null : DateTime.tryParse(json['reportedAt'] as String)?.toLocal(),
  );
}
