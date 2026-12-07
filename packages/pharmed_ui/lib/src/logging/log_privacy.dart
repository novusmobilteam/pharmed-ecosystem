// [SWREQ-CORE-LOG-007] [KVKK] Loglarda kişisel veri maskeleme (#345).
//
// Loglar cihazda 14 gün şifresiz dosyada durur ve log sunucusuna gider. Bu
// yüzden hasta ve personel kimliği hiçbir log kaydına açık metin olarak girmez.
//
// Üç katman:
//   1. Anahtar kuralı — adı kişisel veri olan alanlar her zaman maskelenir
//      (soyad, TC kimlik no, doğum tarihi, anne/baba adı, telefon, e-posta,
//      adres, protokol no, sicil no, kilo/boy, parola, token…).
//   2. Kişi nesnesi kuralı — bir map kişiye aitse (soyad, TC no, doğum tarihi
//      gibi alanlardan biri varsa) içindeki `name`, `userName` ve adı `name`
//      ile biten her alan da maskelenir. Böylece ilaç adı (`drugName`), istasyon
//      adı gibi teşhis için gereken alanlar açık kalırken hasta/kullanıcı adı gizlenir.
//   3. Değer kuralı — anahtardan bağımsız olarak her metinde geçerli TC kimlik
//      numarası (11 hane, kontrol haneleri tutan) ve e-posta adresi maskelenir.
//
// Neden saf allowlist değil: istek/yanıt gövdelerinde yüzlerce farklı alan var;
// hepsini tek tek "güvenli" diye işaretlemek pratik değil ve teşhis için gereken
// ilaç, miktar, konum bilgisini de kaybettirir. Kişisel veri alanları ise sınırlı
// ve backend DTO'larından bilinir. Yeni bir kişisel veri alanı eklendiğinde
// [personalKeys]'e eklenir (testi: log_privacy_test).
//
// Sınıf: Class B

abstract final class LogPrivacy {
  static const masked = '***';

  /// Her zaman maskelenen anahtarlar (küçük harf, tam eşleşme).
  static const Set<String> personalKeys = {
    // Kimlik
    'surname', 'lastname', 'firstname', 'fullname', 'namesurname', 'adsoyad', 'soyad',
    'patientname', 'patientsurname', 'patientfullname', 'doctorname', 'username',
    'tcno', 'tckn', 'tckimlikno', 'identitynumber', 'identityno', 'nationalid', 'passportno',
    'birtdate', 'birthdate', 'dateofbirth', 'dogumtarihi',
    'mothername', 'fathername',
    // İletişim (`address` burada YOK: donanım adresi de bu adı taşır; kişi
    // nesnesindeki adres [_personOnlyKeys] ile maskelenir)
    'phone', 'phonenumber', 'gsm', 'email',
    // Kurum içi kimlik
    'protocolno', 'registrationnumber', 'managercard', 'managecardvalue', 'cardno', 'badgeno',
    // Sağlık
    'weigh', 'weight', 'height', 'diagnosis', 'tani',
  };

  /// Adında bu parçalardan biri geçen anahtarlar maskelenir (gizli bilgi).
  static const List<String> secretKeyParts = [
    'password',
    'token',
    'secret',
    'authorization',
    'fingerprint',
    'template',
  ];

  /// Bu alanlardan biri bulunan map bir kişiye (hasta, kullanıcı, doktor) aittir.
  static const Set<String> personMarkerKeys = {
    'surname',
    'lastname',
    'tcno',
    'tckn',
    'birtdate',
    'birthdate',
    'dateofbirth',
    'mothername',
    'fathername',
    'protocolno',
    'registrationnumber',
  };

  /// Anahtar her koşulda maskelenir mi?
  static bool isSensitiveKey(String key) {
    final k = key.toLowerCase();
    return personalKeys.contains(k) || secretKeyParts.any(k.contains);
  }

  /// Map bir kişiye mi ait?
  static bool isPersonMap(Map<dynamic, dynamic> map) =>
      map.keys.any((k) => personMarkerKeys.contains(k.toString().toLowerCase()));

  /// Yalnızca kişi nesnesi içindeyse maskelenen anahtarlar (başka bağlamda
  /// teşhis için gerekli: kart adresi, cihaz adı…).
  static const Set<String> _personOnlyKeys = {'address'};

  /// Kişi nesnesi içinde ad ya da adres taşıyan anahtar mı?
  static bool _isPersonNameKey(String key) {
    final k = key.toLowerCase();
    return k == 'name' || k.endsWith('name') || _personOnlyKeys.contains(k);
  }

  /// Bir map girdisinin değeri maskelenmeli mi?
  static bool shouldMask(String key, {required bool inPersonMap}) =>
      isSensitiveKey(key) || (inPersonMap && _isPersonNameKey(key));

  /// Değeri özyinelemeli olarak maskeler: map anahtarları ve metin içerikleri.
  /// Sayı, bool ve null olduğu gibi kalır. Diğer türler değişmeden döner
  /// (çağıran gerekiyorsa önce metne çevirir).
  static Object? scrub(Object? value) => switch (value) {
    null || num() || bool() => value,
    String s => scrubText(s),
    Map m => scrubMap(m),
    List l => [for (final e in l) scrub(e)],
    _ => value,
  };

  static Map<String, dynamic> scrubMap(Map<dynamic, dynamic> map) {
    final person = isPersonMap(map);
    return {
      for (final e in map.entries)
        e.key.toString(): shouldMask(e.key.toString(), inPersonMap: person) && e.value != null
            ? masked
            : scrub(e.value),
    };
  }

  static final RegExp _elevenDigits = RegExp(r'(?<!\d)[1-9]\d{10}(?!\d)');
  static final RegExp _email = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');

  /// Metindeki TC kimlik numaralarını ve e-posta adreslerini maskeler.
  static String scrubText(String text) {
    if (text.length < 6) return text;
    var out = text;
    if (out.contains('@')) out = out.replaceAll(_email, masked);
    out = out.replaceAllMapped(_elevenDigits, (m) => isTcKimlik(m[0]!) ? '***********' : m[0]!);
    return out;
  }

  /// Türkiye Cumhuriyeti kimlik numarası kontrol hanesi doğrulaması.
  static bool isTcKimlik(String s) {
    if (s.length != 11 || s.codeUnitAt(0) == 0x30) return false;
    final d = [for (final c in s.codeUnits) c - 0x30];
    if (d.any((x) => x < 0 || x > 9)) return false;
    final odd = d[0] + d[2] + d[4] + d[6] + d[8];
    final even = d[1] + d[3] + d[5] + d[7];
    final d10 = ((odd * 7 - even) % 10 + 10) % 10;
    if (d10 != d[9]) return false;
    final d11 = (d.take(10).fold<int>(0, (a, b) => a + b)) % 10;
    return d11 == d[10];
  }
}
