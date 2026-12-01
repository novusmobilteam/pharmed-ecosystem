// [SWREQ-DATA-CABIN-SERUM-002] [IEC 62304 §5.5]
// [#309] Avadanlık bölme sayısının servis hazır olana kadar oturum içi
// önizleme deposu. GEÇİCİDİR — SerumTrayDTO.compartmentApiReady true
// yapıldığında bu sınıf ve kullanımı kaldırılır.
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

/// Kaydedilen bölme sayılarını (serum slot → raf sırası → avadanlık sırası)
/// bellekte tutar ve sonraki okumalarda yerleşime uygular. Uygulama yeniden
/// başlatılınca sıfırlanır; servise hiçbir şey gönderilmez.
///
/// Anahtar id değil sıra numarasıdır: ilk kayıtta (POST) avadanlıkların
/// id'si henüz yoktur.
final class SerumCompartmentPreview {
  SerumCompartmentPreview._();

  static bool get isActive => !SerumTrayDTO.compartmentApiReady;

  /// slotId → (orderNo, stepNo) → bölme sayısı.
  static final Map<int, Map<(int, int), int>> _counts = {};

  /// Kaydedilen yerleşimin bölme sayılarını saklar.
  static void remember(int slotId, List<SerumShelfLayout> shelves) {
    if (!isActive) return;
    _counts[slotId] = {
      for (final shelf in shelves)
        if (shelf.supportsCompartments)
          for (final (i, tray) in shelf.trays.indexed)
            if (tray.hasCompartments) (shelf.orderNo, i + 1): tray.compartmentCount,
    };
  }

  /// Saklanan bölme sayılarını okunan yerleşime uygular.
  static List<SerumShelfLayout> apply(int slotId, List<SerumShelfLayout> shelves) {
    final counts = _counts[slotId];
    if (!isActive || counts == null || counts.isEmpty) return shelves;
    return [
      for (final shelf in shelves)
        if (!shelf.supportsCompartments)
          shelf
        else
          shelf.copyWith(
            trays: [
              for (final (i, tray) in shelf.trays.indexed)
                tray.withCompartments(counts[(shelf.orderNo, i + 1)] ?? tray.compartmentCount),
            ],
          ),
    ];
  }
}
