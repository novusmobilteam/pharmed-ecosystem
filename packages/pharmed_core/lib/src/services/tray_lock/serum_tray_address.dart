// [SWREQ-HW-TRAY-002] [IEC 62304 §5.5]
// Serum avadanlığının kilit kartı adresi (kart ID + port) — yerleşimden türetilir.
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

/// Elektromanyetik kilitli bir raftaki avadanlığın donanım adresi.
final class SerumTrayAddress {
  const SerumTrayAddress({
    required this.deviceId,
    required this.port,
    required this.cellId,
    required this.alverMask,
    this.isTakeGiveEnabled = false,
  });

  /// Rafın kilit kartı ID'si (`<iXX:…>` içindeki XX).
  final int deviceId;

  /// Avadanlığın kart üzerindeki portu (1-8).
  final int port;

  /// Aranan hücre (avadanlık ya da gözü) id'si — log ve eşleştirme için.
  final int cellId;

  /// Açmada (`o`) gönderilen Al-Ver göz maskesi (v1.r1, #403): avadanlığın
  /// kapladığı TÜM alanlar. Al-Ver rafta kapalı olsa da gönderilir — LED'ler
  /// kullanıcıya avadanlığı gösterir, sayı yok sayılır.
  final int alverMask;

  /// Rafta Al-Ver tuşlarıyla miktar doğrulaması açık mı (raf ayarı).
  /// İlacın ayarıyla birlikte değerlendirilir — bkz. CabinOperationTarget.
  final bool isTakeGiveEnabled;

  /// [cellId]'li avadanlığın (ya da gözünün) adresini serum yerleşiminden çözer.
  ///
  /// Avadanlık bulunamazsa ya da rafı kilitli DEĞİLSE null döner — kilitsiz
  /// rafta kilit kartı yoktur, çağıran taraf yalnızca serum kapağıyla ilerler.
  ///
  /// EŞLEME KURALLARI (backend port dönmediği sürece yerleşimden hesaplanır):
  ///   - deviceId = raf sırası (orderNo; Raf 1 en üst → kart 01)
  ///   - port     = avadanlığın raftaki SIRASI (sağdan sola 1'den başlar).
  ///                Avadanlıklar portlara boşluksuz, yan yana bağlıdır;
  ///                avadanlık boyutu port atlatmaz.
  ///     Örn. sağdan sola [büyük, orta, küçük] → portlar 1, 2, 3;
  ///          [orta, orta, küçük ×4] → portlar 1-6.
  ///   - alverMask = avadanlığın kapladığı FİZİKSEL alanların gözleri
  ///                 (alanlar sağdan sola 1..8). Port ile göz artık aynı
  ///                 numara değildir.
  ///     Örn. [büyük, orta, küçük] → 0x0F, 0x30, 0x40;
  ///          [orta, orta, küçük ×4] → 0x03, 0x0C, 0x10, 0x20, 0x40, 0x80.
  static SerumTrayAddress? resolve({required List<SerumShelfLayout> shelves, required int cellId}) {
    for (final shelf in shelves) {
      var areaOffset = 0;
      for (var index = 0; index < shelf.trays.length; index++) {
        final tray = shelf.trays[index];
        if (tray.ownsCell(cellId)) {
          // Açık rafta kilit kartı kullanılmaz.
          if (!shelf.isLocked || shelf.isOpenShelf) return null;
          return SerumTrayAddress(
            deviceId: shelf.orderNo,
            port: index + 1,
            cellId: cellId,
            alverMask: TrayLockProtocol.maskFor(firstArea: areaOffset + 1, areaSize: tray.size.areaSize),
            isTakeGiveEnabled: shelf.isTakeGiveVerified,
          );
        }
        areaOffset += tray.size.areaSize;
      }
    }
    return null;
  }

  /// Avadanlığa yapılmış atamanın ([MedicineAssignment.cabinDrawerDetailId])
  /// kilit adresi — kabin görselindeki serum yerleşimlerinden çözülür.
  /// Serum ataması değilse ya da rafı kilitsizse null.
  static SerumTrayAddress? forAssignment(MedicineAssignment assignment, List<DrawerGroup> groups) {
    final cellId = assignment.cabinDrawerDetailId;
    if (cellId == null) return null;
    for (final group in groups) {
      final shelves = group.serumShelves;
      if (shelves == null) continue;
      final address = resolve(shelves: shelves, cellId: cellId);
      if (address != null) return address;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SerumTrayAddress &&
          other.deviceId == deviceId &&
          other.port == port &&
          other.cellId == cellId &&
          other.alverMask == alverMask &&
          other.isTakeGiveEnabled == isTakeGiveEnabled;

  @override
  int get hashCode => Object.hash(deviceId, port, cellId, alverMask, isTakeGiveEnabled);

  @override
  String toString() =>
      'SerumTrayAddress(device: $deviceId, port: $port, mask: 0x${alverMask.toRadixString(16).toUpperCase().padLeft(2, '0')}, cell: $cellId${isTakeGiveEnabled ? ', takeGive' : ''})';
}
