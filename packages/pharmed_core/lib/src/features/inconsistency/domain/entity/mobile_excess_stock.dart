// [SWREQ-CLI-EXCESS-001] [IEC 62304 §5.5]
// Mobil kabine işlem dışı konan (fazla stok) ilaç tutarsızlığı (#467, #470).
//
// Client'ta çözülür: çekmece açılır, etiketli ilaç çıkarılır, kapanış
// taramasında etiket okunmazsa kayıt kapatılır.
//
// Sınıf: Class B

class MobileExcessStock {
  const MobileExcessStock({
    required this.inconsistencyId,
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

  final int inconsistencyId;
  final int? cabinId;
  final String? cabinName;

  /// Etiketin bulunduğu göz (`MobileDrawerCell.id`).
  final int? cabinDrawerDetailId;

  /// Çekmece sırası (1-tabanlı).
  final int? drawerOrderNo;
  final int? stepNo;
  final int? materialId;
  final String? materialName;
  final String? barcode;

  /// Kabine konan ilacın RFID etiketi; çıkarıldığı kapanış taramasıyla doğrulanır.
  final String? rfidTag;
  final num? quantity;
  final DateTime? reportedAt;
}
