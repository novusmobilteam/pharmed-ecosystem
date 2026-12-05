// [SWREQ-CLI-RFID-SCAN-004] [IEC 62304 §5.5]
// Mobil kabin çekmece işlemlerinde (dolum, alım, boşaltma, sayım) baseline
// RFID snapshot'ını reconciliation kümelerine ayıran saf fonksiyonlar.
//
// Neden var (#412):
//   Okuyucu çekmecenin içini, hemen önünden ayıramaz. Baseline "o an okunan
//   her şey" olarak kurulduğunda:
//     - dolum yapılacak ilaç (kullanıcının elinde) baseline'a giriyor ve
//       "zaten kabinde" sayılıyordu → dolum tamamlanamıyordu,
//     - yakındaki, kabine ait olmayan etiketler baseline'a girip uzaklaşınca
//       "plan dışı çıkış" sayılıyordu,
//     - Tekrar Dene (reopen) baseline'ı yeni snapshot ile değiştiriyor, alınan
//       ilaçlar hem "alındı" hem "bulunamadı" oluyordu.
//
// Kural:
//   - Baseline yalnızca kabine ait (GetCabinExpectedEpcs) ya da işlemin
//     kapsamındaki (seçili/listelenen) etiketlerden kurulur.
//   - Kabine dışarıdan gelecek etiketler (dolum hedefleri) baseline'a
//     GİRMEZ; okunuyorsa doğrudan "yerleştirildi" (placed) sayılır.
//   - Kalanlar yok sayılır (çağıran loglar). Bu, bugünkü davranışla
//     aynıdır: baseline anında okunan yabancı etiket zaten uyarı üretmiyordu.
//   - Reopen'da baseline KORUNUR; yeni snapshot yalnızca hangi baseline
//     etiketinin eksik olduğunu ve hangi yerleştirmenin durduğunu günceller.
//
// Sınıf: Class B

/// Baseline snapshot'ının reconciliation kümelerine ayrılmış hali.
class RfidBaselinePartition {
  const RfidBaselinePartition({
    required this.baselineEpcs,
    required this.baselineLostEpcs,
    required this.placedEpcs,
    required this.ignoredEpcs,
  });

  /// İşlem başında kabinde olan (kabine ait / kapsamdaki) etiketler.
  final Set<String> baselineEpcs;

  /// Baseline'da olup şu an okunmayan etiketler (yalnızca reopen'da dolar).
  final Set<String> baselineLostEpcs;

  /// Kabine sonradan giren etiketler (dolum hedefleri + reopen'da duran yerleştirmeler).
  final Set<String> placedEpcs;

  /// Okunan ama hiçbir kümeye alınmayan etiketler (kabin dışı, log için).
  final Set<String> ignoredEpcs;
}

/// İlk açılışta ya da reopen'da alınan snapshot'ı kümelere ayırır.
///
/// - [observed]: snapshot'ta okunan etiketler.
/// - [cabinEpcs]: backend'e göre kabinde olması gereken etiketler.
/// - [trackedEpcs]: işlemin kapsamındaki, kabinde olması beklenen etiketler
///   (alımda seçilenler, sayım/boşaltmada listelenenler). Backend listesi
///   eksik olsa bile kabine ait sayılır.
/// - [incomingEpcs]: kabine dışarıdan gelecek etiketler (dolum hedefleri).
///   Baseline'a asla girmez; okunuyorsa [RfidBaselinePartition.placedEpcs]'e gider.
/// - [previous]: reopen ise önceki kümeler. `null` → ilk açılış.
///
/// SWREQ-CLI-RFID-SCAN-004
RfidBaselinePartition partitionRfidSnapshot({
  required Set<String> observed,
  required Set<String> cabinEpcs,
  Set<String> trackedEpcs = const {},
  Set<String> incomingEpcs = const {},
  RfidBaselinePartition? previous,
}) {
  final incomingNow = observed.intersection(incomingEpcs);

  if (previous == null) {
    // İlk açılış: kabine ait olanlar baseline, dolum hedefleri placed.
    final baseline = observed
        .where((e) => !incomingEpcs.contains(e) && (cabinEpcs.contains(e) || trackedEpcs.contains(e)))
        .toSet();
    return RfidBaselinePartition(
      baselineEpcs: baseline,
      baselineLostEpcs: const {},
      placedEpcs: incomingNow,
      ignoredEpcs: observed.difference(baseline).difference(incomingNow),
    );
  }

  // Reopen: baseline korunur. Çekmece kapalıyken olanlar canlı event'lerle
  // izlenemediği için kümeler yeni snapshot'a göre yeniden türetilir:
  //   - baseline'dan okunmayan → lost (alındı / çıkarıldı)
  //   - önceden yerleştirilip hâlâ duran + şimdi okunan dolum hedefi → placed
  final baseline = previous.baselineEpcs;
  final placed = <String>{...previous.placedEpcs.intersection(observed), ...incomingNow};
  return RfidBaselinePartition(
    baselineEpcs: baseline,
    baselineLostEpcs: baseline.difference(observed),
    placedEpcs: placed,
    ignoredEpcs: observed.difference(baseline).difference(placed),
  );
}

/// Baseline sonrası okunan, baseline'da olmayan bir etiketin kabine ait olup
/// olmadığını söyler. Kabine aitse snapshot'ın kaçırıp geç okuduğu bir kabin
/// etiketidir: baseline'a eklenmeli, "sonradan konan" sayılmamalıdır.
/// Dolum hedefleri ([incomingEpcs]) her zaman yerleştirme sayılır.
///
/// SWREQ-CLI-RFID-SCAN-004
bool isLateCabinRead(
  String epc, {
  required Set<String> cabinEpcs,
  Set<String> trackedEpcs = const {},
  Set<String> incomingEpcs = const {},
}) {
  if (incomingEpcs.contains(epc)) return false;
  return cabinEpcs.contains(epc) || trackedEpcs.contains(epc);
}
