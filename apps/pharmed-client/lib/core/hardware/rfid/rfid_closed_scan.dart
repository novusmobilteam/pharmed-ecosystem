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
//   1. Açılış öncesi tarama ("önce") → [classifyPreOpenScan] ile baseline
//      (kabin içi) ve çevre etiketleri (kabinin yanında). RSSI ile (#428).
//   2. Çekmece açık: RFID kapalı.
//   3. Kapanış sonrası tarama ("sonra") → [reconcileClosedScan] ile
//      baseline'dan çıkanlar (lost) ve kabine yeni girenler (placed).
//   4. Feature kendi işlemine göre olağan dışı hareketleri çıkarır
//      ([RfidAnomaly]); yoksa kaydeder, varsa kullanıcıya sorar.
//
// Sınıf: Class B

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// RSSI'ı okunamayan etiket için kullanılan değer (en zayıf).
const kRfidRssiUnknown = -128;

/// Kabin içi / dışı ayrımının RSSI ayarları (#428).
///
/// İki tarama da kapalı çekmecede ve aynı RF gücüyle yapıldığı için etiket
/// başına RSSI karşılaştırılabilir: kabinin içindeki etiket antene yakın ve
/// güçlü, kabinin yanında (elde, arabada) duran etiket zayıf okunur.
abstract final class RfidRssiConfig {
  /// RSSI ile ayrım açık mı? Kapatılırsa (`--dart-define=RFID_RSSI_CLASSIFY=false`)
  /// kabin içi yalnızca backend listesi ve okundu/okunmadı bilgisiyle belirlenir.
  static const enabled = bool.fromEnvironment('RFID_RSSI_CLASSIFY', defaultValue: true);

  /// İçeride eşiği: backend listesindeki etiketlerin RSSI'larının bu
  /// yüzdelik dilimi ([insidePercentile]) eksi [insideMarginDb].
  static const insidePercentile = 0.1;
  static const insideMarginDb = 6;

  /// Eşiği hesaplamak için gereken en az kabin etiketi. Daha azsa eşik yok;
  /// yalnızca yer değiştirme ([moveDeltaDb]) kuralı uygulanır.
  static const minReferenceTags = 3;

  /// İki tarama arasında RSSI bu kadar değişen etiket yer değiştirmiş sayılır.
  static const moveDeltaDb = 8;
}

/// Açılış öncesi taramadan "kabin içi" RSSI eşiğini çıkarır (#428).
///
/// Backend'e göre kabinde olan ve okunan etiketler referanstır: eşik, bunların
/// RSSI'larının alt yüzdelik dilimi eksi pay. Böylece kabine, RF gücüne ve
/// antene göre her taramada kendiliğinden ayarlanır. Yeterli referans yoksa `null`.
///
/// SWREQ-CLI-RFID-SCAN-007
int? insideRssiThreshold(
  Map<String, int> observed,
  Set<String> cabinEpcs, {
  double percentile = RfidRssiConfig.insidePercentile,
  int marginDb = RfidRssiConfig.insideMarginDb,
  int minReferences = RfidRssiConfig.minReferenceTags,
}) {
  final values = [for (final epc in cabinEpcs) ?observed[epc]].where((v) => v != kRfidRssiUnknown).toList()
    ..sort();
  if (values.length < minReferences) return null;
  return values[(values.length * percentile).floor()] - marginDb;
}

/// Açılış öncesi taramanın sınıflandırılmış hali.
class PreOpenScan {
  const PreOpenScan({required this.baselineEpcs, required this.environmentEpcs, required this.insideThreshold});

  /// Kabinin içinde sayılan etiketler.
  final Set<String> baselineEpcs;

  /// Okunan ama kabinin dışında (yakınında) sayılan etiketler.
  final Set<String> environmentEpcs;

  /// Kabin içi RSSI eşiği; hesaplanamadıysa ya da RSSI kapalıysa `null`.
  final int? insideThreshold;
}

/// Açılış öncesi taramayı kabin içi / dışı olarak ayırır (#428).
///
/// Kabin içi (baseline): backend listesindeki ([cabinEpcs]) ya da işlem
/// kapsamındaki ([trackedEpcs]) etiketler + RSSI'ı içeride eşiğinin üstünde
/// olanlar (backend listesi eksik olsa da kabindeki ilacı yakalamak için).
/// Dolum hedefleri ([incomingEpcs]) baseline'a girmez. Kalanlar çevredir.
///
/// SWREQ-CLI-RFID-SCAN-007
PreOpenScan classifyPreOpenScan({
  required Map<String, int> observed,
  required Set<String> cabinEpcs,
  Set<String> trackedEpcs = const {},
  Set<String> incomingEpcs = const {},
  bool rssiEnabled = RfidRssiConfig.enabled,
}) {
  final threshold = rssiEnabled ? insideRssiThreshold(observed, cabinEpcs) : null;
  bool inside(String epc) =>
      cabinEpcs.contains(epc) || trackedEpcs.contains(epc) || (threshold != null && observed[epc]! >= threshold);
  final baseline = {
    for (final epc in observed.keys)
      if (!incomingEpcs.contains(epc) && inside(epc)) epc,
  };
  return PreOpenScan(
    baselineEpcs: baseline,
    environmentEpcs: observed.keys.toSet().difference(baseline).difference(incomingEpcs),
    insideThreshold: threshold,
  );
}

/// Kapanış sonrası taramanın açılış öncesine göre sonucu.
class ClosedScanResult {
  const ClosedScanResult({required this.baselineEpcs, required this.baselineLostEpcs, required this.placedEpcs});

  /// Açılış öncesi baseline (değişmeden).
  final Set<String> baselineEpcs;

  /// Baseline'dan kabinin dışına çıkanlar.
  final Set<String> baselineLostEpcs;

  /// Kabinin içine girenler. Dolum hedefleri ve yabancı etiketler buradadır.
  final Set<String> placedEpcs;
}

/// Kapanış sonrası taramayı ([after]) açılış öncesi taramayla ([before])
/// karşılaştırır.
///
/// RSSI açıkken (#428):
/// - Baseline etiketi **çıktı**: okunmuyor, ya da sinyali içeride eşiğinin
///   altına inip [moveDeltaDb] kadar düştü (elde, kabinin yanında tutuluyor).
/// - Baseline dışı etiket **girdi**: sinyali içeride eşiğinin üstünde, ya da
///   açılıştan önce de okunuyordu ve [moveDeltaDb] kadar güçlendi. Açılıştan
///   önce okunmayıp eşik yokken okunan etiket de girdi sayılır.
/// - Yakında duran, yer değiştirmeyen etiketler yok sayılır.
///
/// RSSI kapalıyken (#422 davranışı): okunmayan baseline etiketi çıktı;
/// baseline'da olmayıp çevrede de okunmamış (dolum hedefleri hariç) etiket girdi.
///
/// SWREQ-CLI-RFID-SCAN-006
ClosedScanResult reconcileClosedScan({
  required Set<String> baselineEpcs,
  required Set<String> environmentEpcs,
  required Map<String, int> before,
  required Map<String, int> after,
  Set<String> incomingEpcs = const {},
  int? insideThreshold,
  bool rssiEnabled = RfidRssiConfig.enabled,
  int moveDeltaDb = RfidRssiConfig.moveDeltaDb,
}) {
  final afterEpcs = after.keys.toSet();
  if (!rssiEnabled) {
    return ClosedScanResult(
      baselineEpcs: baselineEpcs,
      baselineLostEpcs: baselineEpcs.difference(afterEpcs),
      placedEpcs: afterEpcs.difference(baselineEpcs).difference(environmentEpcs.difference(incomingEpcs)),
    );
  }

  int? delta(String epc) {
    final b = before[epc], a = after[epc];
    if (b == null || a == null || b == kRfidRssiUnknown || a == kRfidRssiUnknown) return null;
    return a - b;
  }

  bool isInside(String epc) => insideThreshold != null && after[epc]! >= insideThreshold;

  bool wentOut(String epc) {
    if (!after.containsKey(epc)) return true;
    if (insideThreshold == null || isInside(epc)) return false;
    return (delta(epc) ?? 0) <= -moveDeltaDb;
  }

  bool cameIn(String epc) {
    if (isInside(epc)) return true;
    if (before.containsKey(epc)) return (delta(epc) ?? 0) >= moveDeltaDb;
    return insideThreshold == null;
  }

  return ClosedScanResult(
    baselineEpcs: baselineEpcs,
    baselineLostEpcs: {for (final epc in baselineEpcs) if (wentOut(epc)) epc},
    placedEpcs: {for (final epc in afterEpcs.difference(baselineEpcs)) if (cameIn(epc)) epc},
  );
}

/// Bir etiketin hastanın reçete satırlarındaki karşılığı (backend kabin
/// listesinde yoksa eksik stok bildirimi için) (#428).
///
/// SWREQ-CLI-RFID-SCAN-007
int? prescriptionItemIdForTag(String epc, List<PrescriptionItem> items) =>
    items.firstWhereOrNull((i) => i.rfidTag == epc)?.id;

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

/// Olağan dışı hareket işlemin tamamlanmasını engeller mi? (#467)
///
/// Kabine işlem dışı ilaç konması ([RfidAnomalyKind.foreignTag]) ve kabinden
/// işlem dışı ilaç alınması ([RfidAnomalyKind.unplannedRemoval]) engeller:
/// kullanıcı "Bu haliyle tamamla" diyemez, yalnızca çekmeceyi açıp düzeltebilir.
/// Düzeltmeye [kRfidAnomalyAutoCompleteDelay] içinde başlamazsa işlem
/// otomatik tamamlanır ve tutarsızlık bildirimleri gider.
/// Konmayan / alınmayan taahhüt engellemez (kullanıcı vazgeçmiş olabilir).
///
/// SWREQ-CLI-RFID-SCAN-008
bool rfidAnomalyBlocks(RfidAnomalyKind kind) => switch (kind) {
  RfidAnomalyKind.foreignTag || RfidAnomalyKind.unplannedRemoval => true,
  RfidAnomalyKind.notPlaced || RfidAnomalyKind.notRemoved => false,
};

/// Listede tamamlamayı engelleyen bir hareket var mı? (#467)
bool rfidAnomaliesBlock(List<RfidAnomaly> anomalies) => anomalies.any((a) => rfidAnomalyBlocks(a.kind));

/// Engelleyen harekette kullanıcı düzeltmeye bu süre içinde başlamazsa
/// ("Çekmeceyi aç ve düzelt"e basmazsa) işlem otomatik tamamlanır (#467).
const kRfidAnomalyAutoCompleteDelay = Duration(seconds: 10);

/// Engelleyen olağan dışı harekette otomatik tamamlama geri sayımı (#467).
///
/// [arm] engelleyen hareket varsa sayacı kurar ve bitiş anını döner (UI geri
/// sayımı için); yoksa `null`. Süre dolunca hareketler loglanır ve
/// `onExpire` çağrılır. Kullanıcı düzeltmeye başlayınca, işlem iptal
/// edilince ya da notifier kapanınca [disarm] çağrılmalıdır.
///
/// SWREQ-CLI-RFID-SCAN-008
class RfidAnomalyAutoComplete {
  RfidAnomalyAutoComplete({required this.unit, this.delay = kRfidAnomalyAutoCompleteDelay});

  final String unit;
  final Duration delay;
  Timer? _timer;

  bool get isArmed => _timer?.isActive ?? false;

  DateTime? arm(List<RfidAnomaly> anomalies, Future<void> Function() onExpire) {
    disarm();
    if (!rfidAnomaliesBlock(anomalies)) return null;
    _timer = Timer(delay, () {
      _timer = null;
      MedLogger.warn(
        unit: unit,
        swreq: 'SWREQ-CLI-RFID-SCAN-008',
        message: 'Olağan dışı hareket düzeltilmedi; süre dolunca işlem otomatik tamamlandı',
        context: {
          'delaySeconds': delay.inSeconds,
          for (final a in anomalies) a.kind.name: a.epcs.toList(),
        },
      );
      unawaited(onExpire());
    });
    return DateTime.now().add(delay);
  }

  void disarm() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Kabine konan yabancı etiketlerin ilaca çözümü (#420, #467).
///
/// Fazla stok bildirimi ilaç (materialId) ister:
/// - [resolved]: ilaca bağlanan etiketler (hastanın kendi satırı, kabinin
///   etiket listesi ya da servis → başka hastanın ilacı).
/// - [unregistered]: hiçbir ilaca atanmamış etiketler; bildirim gönderilemez (#468).
/// - [failed]: servis sorgusu başarısız; ilaç bilinmiyor, bildirim gönderilemez.
class ForeignTagResolution {
  const ForeignTagResolution({required this.resolved, this.unregistered = const {}, this.failed = const {}});

  static const empty = ForeignTagResolution(resolved: {});

  final Map<String, PrescriptionItem> resolved;
  final Set<String> unregistered;
  final Set<String> failed;

  /// İlaca bağlanamayan (bildirimi gönderilemeyecek) etiketler.
  Set<String> get unresolved => {...unregistered, ...failed};
}

int? _medicineIdOf(PrescriptionItem i) => i.medicineId ?? i.medicine?.id;

/// Yabancı etiketleri eldeki verilerden çözer: önce hastanın reçete
/// satırları ([items]), sonra kabinin etiket listesi ([cabinTags]).
/// Bulunamayanlar [ForeignTagResolution.unregistered] olarak döner.
///
/// SWREQ-CLI-RFID-SCAN-006
ForeignTagResolution resolveForeignTags(
  Set<String> foreign,
  List<PrescriptionItem> items, {
  Map<String, CabinExpectedEpc> cabinTags = const {},
}) {
  final resolved = <String, PrescriptionItem>{};
  for (final epc in foreign) {
    final fromItems = items.firstWhereOrNull((i) => i.rfidTag == epc && _medicineIdOf(i) != null);
    if (fromItems != null) {
      resolved[epc] = fromItems;
      continue;
    }
    final tag = cabinTags[epc];
    final fromCabin = tag?.prescriptionItem;
    if (fromCabin != null && _medicineIdOf(fromCabin) != null) {
      resolved[epc] = fromCabin;
    } else if (tag?.cabinStock?.materialId != null) {
      resolved[epc] = PrescriptionItem(id: tag!.prescriptionItemId, medicineId: tag.cabinStock!.materialId, rfidTag: epc);
    }
  }
  return ForeignTagResolution(resolved: resolved, unregistered: foreign.difference(resolved.keys.toSet()));
}

/// [resolveForeignTags] ile çözülemeyen etiketleri servise sorar
/// (`GET Prescription/detail/byRfidTag/{epc}`) (#467). Başka hastanın
/// ilacı böylece bulunur; servis `null` dönerse etiket kayıtsızdır.
///
/// SWREQ-CLI-RFID-SCAN-008
Future<ForeignTagResolution> resolveForeignTagsWithLookup({
  required Set<String> foreign,
  required List<PrescriptionItem> items,
  required Map<String, CabinExpectedEpc> cabinTags,
  required Future<Result<PrescriptionItem?>> Function(String epc) lookup,
  required String unit,
}) async {
  if (foreign.isEmpty) return ForeignTagResolution.empty;
  final local = resolveForeignTags(foreign, items, cabinTags: cabinTags);
  final resolved = {...local.resolved};
  final unregistered = <String>{};
  final failed = <String>{};
  for (final epc in local.unregistered) {
    final r = await lookup(epc);
    switch (r) {
      case Ok(value: final PrescriptionItem item) when _medicineIdOf(item) != null:
        resolved[epc] = item;
      case Ok():
        unregistered.add(epc);
      case Error(:final error):
        failed.add(epc);
        MedLogger.warn(
          unit: unit,
          swreq: 'SWREQ-CLI-RFID-SCAN-008',
          message: 'Yabancı etiket servisten sorgulanamadı',
          context: {'epc': epc, 'error': error.message},
        );
    }
  }
  return ForeignTagResolution(resolved: resolved, unregistered: unregistered, failed: failed);
}

/// Yabancı etiketler için fazla stok bildirimi gönderir (kayıt sonrası,
/// fire-and-forget). İlaca bağlanamayanlar loglanır (#468).
///
/// SWREQ-CLI-RFID-SCAN-006
Future<void> reportForeignTagsAsExcess({
  required ForeignTagResolution resolution,
  required int? hospitalizationId,
  required CabinInventoryType type,
  required ReportExcessStockUseCase reportExcess,
  required String unit,
}) async {
  if (resolution.unresolved.isNotEmpty) {
    MedLogger.warn(
      unit: unit,
      swreq: 'SWREQ-CLI-RFID-SCAN-006',
      message: 'Yabancı etiket ilaca çözülemedi, fazla stok bildirimi gönderilemedi',
      context: {'unregistered': resolution.unregistered.toList(), 'lookupFailed': resolution.failed.toList()},
    );
  }
  for (final MapEntry(key: epc, value: item) in resolution.resolved.entries) {
    final r = await reportExcess(
      params: ReportExcessStockParams(
        hospitalizationId: hospitalizationId,
        medicineId: _medicineIdOf(item),
        quantity: item.dosePiece ?? 1,
        rfidCardTag: epc,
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
