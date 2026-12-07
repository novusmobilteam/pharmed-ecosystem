// [SWREQ-CLI-MINTAKE-004] [IEC 62304 §5.5]
// Al-Ver aktif serum avadanlığında, kullanıcının Al-Ver tuşlarıyla girdiği
// miktar planlanandan farklıysa alım girilen miktarla kaydedilir (#448).
// Bu dosya girilen miktarın hedefin kalem detaylarına dağıtımını tanımlar.
//
// Sınıf: Class B

/// Al-Ver ile girilen [actual] miktarı, hedefin kalem detaylarına dağıtır.
///
/// [planned] kalem (birleşik hedefin üyeleri) → detay sırasıyla planlanan
/// miktarlardır. Miktar detaylara sırayla, her birine en fazla planlanan
/// kadar verilir; planlanandan fazlası son detaya eklenir. Eksik girişte
/// sondaki detaylar azalır (0'a kadar). Tek kalem/tek detayda sonuç
/// doğrudan [actual]'dır.
List<List<double>> distributeTakeGiveQuantity(List<List<double>> planned, double actual) {
  var remaining = actual < 0 ? 0.0 : actual;
  final result = <List<double>>[];
  for (final member in planned) {
    final doses = <double>[];
    for (final dose in member) {
      final take = remaining < dose ? remaining : dose;
      doses.add(take);
      remaining -= take;
    }
    result.add(doses);
  }

  if (remaining > 0) {
    for (var m = result.length - 1; m >= 0; m--) {
      if (result[m].isEmpty) continue;
      result[m][result[m].length - 1] += remaining;
      break;
    }
  }
  return result;
}
