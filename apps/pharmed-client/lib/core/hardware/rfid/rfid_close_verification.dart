// [SWREQ-CLI-RFID-SCAN-005] [IEC 62304 §5.5]
// Mobil kabinde çekmece kapandıktan sonra yapılan RFID doğrulamasının saf
// karar fonksiyonları ve ayarları (#414).
//
// Neden var:
//   Okuyucu çekmecenin içiyle hemen önünü ayıramaz. Çekmece açıkken
//   "alındı" / "yerleştirildi" bilgisi kesin değildir: elde tutulan ilaç
//   kabinde görünür. Bu yüzden kayıt, çekmece kapandıktan ve kısa bir
//   doğrulama süresi geçtikten sonra yapılır:
//     - Alım: seçili ilacın etiketi kapanıştan sonra kaybolursa (kullanıcı
//       ilacı götürdü) alındı kesinleşir.
//     - Dolum: yerleştirilen ilacın etiketi süre boyunca okunmaya devam
//       ederse yerleştirildi kesinleşir.
//
// Kapalı çekmece okunabiliyor mu?
//   Kapalı çekmecedeki etiketler okuyucuya görünmüyorsa (kabin gövdesi
//   sinyali kesiyorsa) kapanıştan sonra HER etiket kaybolur ve "kayboldu"
//   bilgisi anlamsızlaşır. Bunu, kapanış anında okunan diğer etiketlerin
//   (referans) süre sonunda hâlâ okunup okunmadığına bakarak anlarız:
//   [closedDrawerVisible]. Görünmüyorsa kapanış sonrası kayıplar yok sayılır.
//
// RSSI ile hareket (deneysel, RFID_RSSI_MOTION):
//   Süre sonunda hâlâ okunan seçili ilacın sinyal gücü baseline'daki
//   değerinden belirgin sapmışsa ilaç yerinden alınmış demektir (ör. kabinin
//   yanındaki arabada duruyor). Çekmecenin kapanması tüm etiketlerin RSSI'ını
//   birlikte kaydırır; bu ortak kayma referans etiketlerin medyan farkından
//   hesaplanıp düşülür: [detectRssiMoved].
//
// Sınıf: Class B

/// Kapanış doğrulamasının ayarları.
abstract final class RfidCloseVerificationConfig {
  /// Alım: kapanıştan sonra seçili ilaçların kaybolması için en fazla beklenen süre.
  static const intakeMaxWindow = Duration(seconds: 12);

  /// Alım: tüm seçili ilaçlar kaybolsa da beklenen en kısa süre. Presence
  /// timeout'tan (3 sn) uzun olmalı; yoksa kapalı çekmece görünürlüğü
  /// ([closedDrawerVisible]) ölçülemeden karar verilir.
  static const intakeMinWindow = Duration(seconds: 5);

  /// Dolum: yerleştirilen ilaçların okunmaya devam ettiğini görmek için
  /// beklenen süre. Elde tutulup götürülen ilacın kaybolmasına yetmeli.
  static const refillWindow = Duration(seconds: 8);

  /// Referans etiketlerin en az bu oranı süre sonunda okunuyorsa kapalı
  /// çekmece okuyucuya görünür kabul edilir.
  static const visibleReferenceRatio = 0.5;

  /// RSSI hareket algılama açık mı? Sahada sorun çıkarsa
  /// `--dart-define=RFID_RSSI_MOTION=false` ile kapatılır.
  static const rssiMotionEnabled = bool.fromEnvironment('RFID_RSSI_MOTION', defaultValue: true);

  /// Ortak kayma düşüldükten sonra bu kadar (dB) sapan etiket yerinden oynamış sayılır.
  static const rssiMotionThresholdDb = 8;

  /// Ortak kaymayı hesaplamak için gereken en az referans etiket sayısı.
  /// Daha azsa RSSI ile karar verilmez.
  static const rssiMinReferences = 2;
}

/// Kapalı çekmece okuyucuya görünüyor mu?
///
/// [references]: kapanış anında okunan ve süre boyunca kabinde kalması
/// beklenen etiketler. [presentNow]: süre sonunda okunanlar.
///
/// `true` → görünür, `false` → görünmüyor (kapanışta hepsi kayboldu),
/// `null` → referans yok, bilinemez.
///
/// SWREQ-CLI-RFID-SCAN-005
bool? closedDrawerVisible({required Set<String> references, required Set<String> presentNow}) {
  if (references.isEmpty) return null;
  final stillRead = references.intersection(presentNow).length;
  return stillRead / references.length >= RfidCloseVerificationConfig.visibleReferenceRatio;
}

/// RSSI'ı baseline'a göre belirgin sapmış (yerinden oynamış) adayları döner.
///
/// - [baselineRssi]: çekmece açıkken baseline anındaki medyan RSSI'lar.
/// - [currentRssi]: şimdiki medyan RSSI'lar.
/// - [candidates]: karar verilecek etiketler (hâlâ okunan seçili ilaçlar).
/// - [references]: yerinde kalması beklenen etiketler (ortak kayma için).
///
/// Ortak kayma = referansların (şimdi − baseline) farklarının medyanı.
/// Aday için kalan sapma = (şimdi − baseline) − ortak kayma.
/// |kalan sapma| ≥ [thresholdDb] ise aday hareket etmiş sayılır.
/// Yeterli referans yoksa boş döner (karar verilmez).
///
/// SWREQ-CLI-RFID-SCAN-005
Set<String> detectRssiMoved({
  required Map<String, int> baselineRssi,
  required Map<String, int> currentRssi,
  required Set<String> candidates,
  required Set<String> references,
  int thresholdDb = RfidCloseVerificationConfig.rssiMotionThresholdDb,
  int minReferences = RfidCloseVerificationConfig.rssiMinReferences,
}) {
  final drifts = <int>[
    for (final epc in references)
      if (baselineRssi[epc] case final before?)
        if (currentRssi[epc] case final now?) now - before,
  ];
  if (drifts.length < minReferences) return const {};

  drifts.sort();
  final commonDrift = drifts[drifts.length ~/ 2];

  return {
    for (final epc in candidates)
      if (baselineRssi[epc] case final before?)
        if (currentRssi[epc] case final now?)
          if ((now - before - commonDrift).abs() >= thresholdDb) epc,
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// Alım
// ─────────────────────────────────────────────────────────────────────────────

/// Alımın kapanış doğrulaması sonucu.
class IntakeCloseVerification {
  const IntakeCloseVerification({
    required this.baselineLostEpcs,
    required this.unverifiedEpcs,
    required this.rssiMovedEpcs,
    required this.drawerVisible,
  });

  /// Kabul edilen "baseline'dan çıktı" kümesi. Alındı (seçili) ve izinsiz
  /// çıkış (seçili değil) bundan türetilir.
  final Set<String> baselineLostEpcs;

  /// Seçili, kabinde okunan ama alındığı kesinleşmeyen ilaçlar. Kayda girmez.
  final Set<String> unverifiedEpcs;

  /// RSSI sapmasıyla alındı sayılan ilaçlar (log / izleme için).
  final Set<String> rssiMovedEpcs;

  /// Kapalı çekmece okuyucuya görünüyor muydu (bkz. [closedDrawerVisible]).
  final bool? drawerVisible;
}

/// Alım: kapanış anındaki ve doğrulama sonundaki kümelerden kararı verir.
///
/// - Kapanıştan önce kaybolan seçili ilaç → alındı (çekmece açıkken çıkarıldı).
/// - Kapanıştan sonra kaybolan etiket → yalnızca kapalı çekmece okuyucuya
///   görünüyorsa kabul edilir; görünmüyorsa her etiket kaybolacağı için
///   anlamsızdır.
/// - Süre sonunda hâlâ okunan seçili ilaç → RSSI baseline'dan belirgin
///   saptıysa alındı ([rssiMotionEnabled]), yoksa doğrulanamadı.
///
/// SWREQ-CLI-RFID-SCAN-005
IntakeCloseVerification resolveIntakeCloseVerification({
  required Set<String> expectedEpcs,
  required Set<String> baselineEpcs,
  required Set<String> lostAtClose,
  required Set<String> lostNow,
  required Set<String> presentNow,
  Map<String, int> baselineRssi = const {},
  Map<String, int> currentRssi = const {},
  bool rssiMotionEnabled = RfidCloseVerificationConfig.rssiMotionEnabled,
}) {
  // Kapanışta kabinde olup alınması beklenen seçili ilaçlar.
  final pending = expectedEpcs.intersection(baselineEpcs).difference(lostAtClose);
  // Kapanışta kabinde olan, seçili olmayan etiketler — yerinde kalması beklenir.
  final references = baselineEpcs.difference(lostAtClose).difference(expectedEpcs);
  final visible = closedDrawerVisible(references: references, presentNow: presentNow);

  final lostAfterClose = lostNow.difference(lostAtClose);
  final accepted = <String>{...lostAtClose, if (visible == true) ...lostAfterClose};

  var moved = const <String>{};
  if (rssiMotionEnabled && visible == true) {
    moved = detectRssiMoved(
      baselineRssi: baselineRssi,
      currentRssi: currentRssi,
      candidates: pending.difference(accepted).intersection(presentNow),
      references: references.intersection(presentNow),
    );
    accepted.addAll(moved);
  }

  return IntakeCloseVerification(
    baselineLostEpcs: accepted,
    unverifiedEpcs: pending.difference(accepted),
    rssiMovedEpcs: moved,
    drawerVisible: visible,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Dolum
// ─────────────────────────────────────────────────────────────────────────────

/// Dolumun kapanış doğrulaması sonucu.
class RefillCloseVerification {
  const RefillCloseVerification({
    required this.placedEpcs,
    required this.baselineLostEpcs,
    required this.unverifiedEpcs,
    required this.drawerVisible,
  });

  /// Kabul edilen yerleştirmeler.
  final Set<String> placedEpcs;

  /// Kabul edilen "baseline'dan çıktı" kümesi.
  final Set<String> baselineLostEpcs;

  /// Kapanışta yerleştirilmiş görünen ama süre boyunca kabinde kalmayan
  /// dolum hedefleri (elde tutulup götürülmüş). Kayda girmez.
  final Set<String> unverifiedEpcs;

  final bool? drawerVisible;
}

/// Dolum: yerleştirilen ilacın kapanıştan sonra okunmaya devam edip
/// etmediğine göre karar verir.
///
/// Kapalı çekmece görünmüyorsa (kapanışta etiketlerin hepsi kayboldu) ya da
/// bilinemiyorsa doğrulama yapılamaz: kapanış anındaki kümeler kullanılır
/// (bugünkü davranış) ve çağıran loglar.
///
/// SWREQ-CLI-RFID-SCAN-005
RefillCloseVerification resolveRefillCloseVerification({
  required Set<String> expectedEpcs,
  required Set<String> baselineEpcs,
  required Set<String> placedAtClose,
  required Set<String> lostAtClose,
  required Set<String> lostNow,
  required Set<String> presentNow,
}) {
  final references = <String>{...baselineEpcs.difference(lostAtClose), ...placedAtClose};
  final visible = closedDrawerVisible(references: references, presentNow: presentNow);

  if (visible != true) {
    return RefillCloseVerification(
      placedEpcs: placedAtClose,
      baselineLostEpcs: lostAtClose,
      unverifiedEpcs: const {},
      drawerVisible: visible,
    );
  }

  final placed = placedAtClose.intersection(presentNow);
  return RefillCloseVerification(
    placedEpcs: placed,
    baselineLostEpcs: lostNow,
    unverifiedEpcs: expectedEpcs.intersection(placedAtClose).difference(placed),
    drawerVisible: visible,
  );
}
