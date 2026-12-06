// [SWREQ-CLI-RFID-SCAN-006] [IEC 62304 §5.5]
// Mobil kabin işlemlerinde (dolum, alım, boşaltma, sayım) RFID yalnızca
// çekmece KAPALIYKEN okunur (#420). Bu dosya kapanış sonrası taramayı açılış
// öncesi taramayla karşılaştıran saf fonksiyonları ve olağan dışı hareket
// modelini içerir.
//
// Neden:
//   RFID anteni kabinin içinde kalıyor. Çekmece açıkken uç taraftaki ilaçlar
//   okunamıyor; RF gücü artırılınca da etraftaki ilgisiz etiketler okunuyor.
//   Kapalı çekmecedeki tüm etiketler antene yakındır ve iki okuma aynı
//   koşulda yapılır; karşılaştırma güvenilir olur.
//
// Akış:
//   1. Açılış öncesi tarama ("önce") → [partitionRfidSnapshot] ile baseline
//      (kabine ait / kapsamdaki etiketler) ve çevre etiketleri (yok sayılan).
//   2. Çekmece açık: RFID kapalı.
//   3. Kapanış sonrası tarama ("sonra") → [reconcileClosedScan] ile
//      baseline'dan çıkanlar (lost) ve kabine yeni girenler (placed).
//   4. Feature kendi işlemine göre olağan dışı hareketleri çıkarır
//      ([RfidAnomaly]); yoksa kaydeder, varsa kullanıcıya sorar.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import 'rfid_baseline_partition.dart';

/// Kapanış sonrası taramanın açılış öncesine göre sonucu.
class ClosedScanResult {
  const ClosedScanResult({required this.baselineEpcs, required this.baselineLostEpcs, required this.placedEpcs});

  /// Baseline; açılış öncesi taramanın kaçırdığı kabin etiketleri eklenmiş hali.
  final Set<String> baselineEpcs;

  /// Baseline'da olup kapanış sonrası okunmayanlar (kabinden çıkarıldı).
  final Set<String> baselineLostEpcs;

  /// Baseline'da olmayıp kapanış sonrası okunanlar (kabine konuldu).
  /// Dolum hedefleri ve yabancı etiketler buradadır.
  final Set<String> placedEpcs;
}

/// Kapanış sonrası taramayı ([after]) açılış öncesi kümelerle karşılaştırır.
///
/// - [baselineEpcs]: açılış öncesi kabinde olan (kabine ait / kapsamdaki) etiketler.
/// - [environmentEpcs]: açılış öncesi okunan ama kabine ait olmayan etiketler
///   (kabinin yanındaki araba vb.). Kapanıştan sonra da okunurlarsa "konuldu"
///   sayılmazlar.
/// - [cabinEpcs] / [trackedEpcs] / [incomingEpcs]: bkz. [isLateCabinRead].
///   Açılış öncesi okunmayan ama kabine ait bir etiket kapanıştan sonra
///   okunursa ilk tarama kaçırmış demektir: baseline'a eklenir, "konuldu"
///   sayılmaz. Dolum hedefleri her zaman "konuldu" sayılır.
///
/// SWREQ-CLI-RFID-SCAN-006
ClosedScanResult reconcileClosedScan({
  required Set<String> baselineEpcs,
  required Set<String> environmentEpcs,
  required Set<String> after,
  required Set<String> cabinEpcs,
  Set<String> trackedEpcs = const {},
  Set<String> incomingEpcs = const {},
}) {
  final newOnes = after.difference(baselineEpcs).difference(environmentEpcs.difference(incomingEpcs));
  final lateCabin = newOnes
      .where((e) => isLateCabinRead(e, cabinEpcs: cabinEpcs, trackedEpcs: trackedEpcs, incomingEpcs: incomingEpcs))
      .toSet();
  final baseline = <String>{...baselineEpcs, ...lateCabin};
  return ClosedScanResult(
    baselineEpcs: baseline,
    baselineLostEpcs: baseline.difference(after),
    placedEpcs: newOnes.difference(lateCabin),
  );
}

/// Kapanış sonrası taramada bulunan olağan dışı hareket türü.
enum RfidAnomalyKind {
  /// Dolum: kabine konacağı taahhüt edilen ilaç konmadı. Kayda girmez, bildirim yok.
  notPlaced,

  /// Alım: alınacağı taahhüt edilen ilaç kabinden alınmadı. Kayda girmez,
  /// eksik stok bildirimi gönderilmez (kullanıcı unutmuş olabilir).
  notRemoved,

  /// İşlem dışı bir ilaç kabinden çıkarıldı → eksik stok bildirimi.
  unplannedRemoval,

  /// Kabine işlem dışı / farklı bir ilaç konuldu → fazla stok bildirimi.
  foreignTag,
}

/// Bir olağan dışı hareket grubu.
class RfidAnomaly {
  const RfidAnomaly({required this.kind, required this.epcs});

  final RfidAnomalyKind kind;
  final Set<String> epcs;
}

/// Boş olmayan grupları sabit bir sırayla (önce kullanıcının işiyle ilgili
/// olanlar) listeye çevirir.
///
/// SWREQ-CLI-RFID-SCAN-006
List<RfidAnomaly> buildRfidAnomalies({
  Set<String> notPlaced = const {},
  Set<String> notRemoved = const {},
  Set<String> unplannedRemoval = const {},
  Set<String> foreignTag = const {},
}) => [
  if (notPlaced.isNotEmpty) RfidAnomaly(kind: RfidAnomalyKind.notPlaced, epcs: notPlaced),
  if (notRemoved.isNotEmpty) RfidAnomaly(kind: RfidAnomalyKind.notRemoved, epcs: notRemoved),
  if (unplannedRemoval.isNotEmpty) RfidAnomaly(kind: RfidAnomalyKind.unplannedRemoval, epcs: unplannedRemoval),
  if (foreignTag.isNotEmpty) RfidAnomaly(kind: RfidAnomalyKind.foreignTag, epcs: foreignTag),
];

/// Kabine konan yabancı etiketleri hastanın reçete satırlarından çözer.
/// Fazla stok bildirimi ilaç (materialId) ister; etiketi hiçbir satırda
/// bulunmayan EPC'ler için bildirim gönderilemez ([ForeignTagResolution.unresolved]).
class ForeignTagResolution {
  const ForeignTagResolution({required this.resolved, required this.unresolved});

  final Map<String, PrescriptionItem> resolved;
  final Set<String> unresolved;
}

/// SWREQ-CLI-RFID-SCAN-006
ForeignTagResolution resolveForeignTags(Set<String> foreign, List<PrescriptionItem> items) {
  final byTag = {
    for (final i in items)
      if (i.rfidTag case final tag? when (i.medicineId ?? i.medicine?.id) != null) tag: i,
  };
  final resolved = {
    for (final epc in foreign)
      if (byTag[epc] case final item?) epc: item,
  };
  return ForeignTagResolution(resolved: resolved, unresolved: foreign.difference(resolved.keys.toSet()));
}

/// Yabancı etiketler için fazla stok bildirimi gönderir (kayıt sonrası,
/// fire-and-forget). Çözülemeyen etiketler loglanır.
///
/// SWREQ-CLI-RFID-SCAN-006
Future<void> reportForeignTagsAsExcess({
  required Set<String> foreign,
  required List<PrescriptionItem> items,
  required int? hospitalizationId,
  required CabinInventoryType type,
  required ReportExcessStockUseCase reportExcess,
  required String unit,
}) async {
  if (foreign.isEmpty) return;
  final resolution = resolveForeignTags(foreign, items);
  if (resolution.unresolved.isNotEmpty) {
    MedLogger.warn(
      unit: unit,
      swreq: 'SWREQ-CLI-RFID-SCAN-006',
      message: 'Yabancı etiket ilaca çözülemedi, fazla stok bildirimi gönderilemedi',
      context: {'epcs': resolution.unresolved.toList()},
    );
  }
  for (final MapEntry(key: epc, value: item) in resolution.resolved.entries) {
    final r = await reportExcess(
      params: ReportExcessStockParams(
        hospitalizationId: hospitalizationId,
        medicineId: item.medicineId ?? item.medicine?.id,
        quantity: item.dosePiece ?? 1,
      ),
      type: type,
    );
    if (r is Error) {
      MedLogger.error(
        unit: unit,
        swreq: 'SWREQ-CLI-RFID-SCAN-006',
        message: 'otomatik fazla stok bildirimi başarısız (retry yok)',
        context: {'epc': epc, 'error': r.error.message},
      );
    }
  }
}
