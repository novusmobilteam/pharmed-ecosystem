// [SWREQ-CLI-EXCESS-002] [IEC 62304 §5.5]
// Mobil kabin fazla stok tutarsızlık çözümünün saf hesapları (#470):
//   - seçilen kayıtları fiziksel çekmeceye göre sıralı işlere böler
//   - kapanış taramasına göre hangi etiketin kabinden çıktığını bulur
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../../core/hardware/rfid/rfid_closed_scan.dart';

/// Bir çekmecede çözülecek kayıtlar.
class ExcessDrawerJob {
  const ExcessDrawerJob({required this.slot, required this.items});

  final MobileSlotVisual slot;
  final List<MobileExcessStock> items;

  Set<String> get tags => {for (final i in items) ?i.rfidTag};
}

/// Seçilen kayıtların çekmece işleri ve çekmecesi bulunamayan kayıtlar.
class ExcessDrawerPlan {
  const ExcessDrawerPlan({required this.jobs, required this.unlocated});

  final List<ExcessDrawerJob> jobs;
  final List<MobileExcessStock> unlocated;
}

/// Kayıtları çekmecelerine göre gruplar; işler kabindeki çekmece sırasıyla
/// döner (çekmeceler sırayla açılır).
///
/// Çekmece önce göz kimliğinden (`cabinDrawerDetailId` → göz → satır →
/// çekmece), bulunamazsa çekmece sırasından (`drawerOrderNo`) çözülür.
ExcessDrawerPlan buildExcessDrawerPlan(List<MobileExcessStock> selected, CabinVisualizerData data) {
  final slots = data.slots.whereType<MobileSlotVisual>().toList();
  final slotIdByCell = <int, int>{
    for (final s in data.mobileSlots)
      for (final u in s.units)
        for (final c in u.cells) c.id: s.id,
  };
  final slotIdByOrder = {for (final s in data.mobileSlots) s.orderNumber: s.id};

  final byIndex = <int, List<MobileExcessStock>>{};
  final unlocated = <MobileExcessStock>[];
  for (final item in selected) {
    final slotId = slotIdByCell[item.cabinDrawerDetailId] ?? slotIdByOrder[item.drawerOrderNo];
    final index = slots.indexWhere((s) => s.slotId == slotId);
    if (slotId == null || index < 0) {
      unlocated.add(item);
      continue;
    }
    byIndex.putIfAbsent(index, () => []).add(item);
  }

  final indexes = byIndex.keys.toList()..sort();
  return ExcessDrawerPlan(
    jobs: [for (final i in indexes) ExcessDrawerJob(slot: slots[i], items: byIndex[i]!)],
    unlocated: unlocated,
  );
}

/// Kapanış taramasına göre kayıtların durumu.
class ExcessRemovalCheck {
  const ExcessRemovalCheck({required this.removed, required this.stillPresent});

  /// Etiketi kabinden çıkan (kapatılacak) kayıtlar.
  final List<MobileExcessStock> removed;

  /// Etiketi hâlâ kabinde okunan kayıtlar.
  final List<MobileExcessStock> stillPresent;
}

/// Açılış öncesi ([before]) ve kapanış sonrası ([after]) taramaya göre
/// [items]'ın etiketleri kabinden çıktı mı? Dolum/alımdaki kapanış
/// karşılaştırmasıyla ([reconcileClosedScan]) aynı kurallar: okunmayan ya da
/// sinyali belirgin biçimde düşüp kabin dışına inen etiket çıkmış sayılır.
ExcessRemovalCheck checkExcessRemoved({
  required List<MobileExcessStock> items,
  required Map<String, int> before,
  required Map<String, int> after,
  bool rssiEnabled = RfidRssiConfig.enabled,
}) {
  final tags = {for (final i in items) ?i.rfidTag};
  final result = reconcileClosedScan(
    baselineEpcs: tags,
    environmentEpcs: const {},
    before: before,
    after: after,
    insideThreshold: rssiEnabled ? insideRssiThreshold(before, before.keys.toSet()) : null,
    rssiEnabled: rssiEnabled,
  );
  final (removed, stillPresent) = items.partition((i) => result.baselineLostEpcs.contains(i.rfidTag));
  return ExcessRemovalCheck(removed: removed, stillPresent: stillPresent);
}

extension<T> on List<T> {
  (List<T>, List<T>) partition(bool Function(T) test) {
    final a = <T>[], b = <T>[];
    for (final e in this) {
      (test(e) ? a : b).add(e);
    }
    return (a, b);
  }
}

/// [items] içinden etiketi olmayanlar RFID ile doğrulanamaz; seçilemez.
bool isExcessVerifiable(MobileExcessStock item) => item.rfidTag?.isNotEmpty ?? false;

/// Kayıtların kabin id'si (birden fazla kabin varsa ilk kayıttaki).
int? excessCabinIdOf(List<MobileExcessStock> items) => items.firstWhereOrNull((i) => i.cabinId != null)?.cabinId;
