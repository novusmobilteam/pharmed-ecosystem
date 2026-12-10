# Ortak altyapı gereksinimleri (`SWREQ-CMN-*`)

| Alan | Değer |
|---|---|
| **Kapsam** | Client ve manager'ın paylaştığı, tek bir ekrana ait olmayan davranışlar: ağ, idempotency, oturum, yerel depo ve önbellek, log ve hata modeli, seri port, RFID, şahit, ölçü birimi |
| **Paketler** | `pharmed_data` (ağ, depo, önbellek), `pharmed_ui` (log, gönderim), `pharmed_core` (hata modeli, domain kuralları), `pharmed_hardware` (seri, RFID, trafik kaydı) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 17377b0, 10.12.2026 |
| **İlgili** | [risk-kaydi.md](risk-kaydi.md) (HAZ/RCM), [teknik-degerlendirme-2026-12.md](teknik-degerlendirme-2026-12.md), [../backend/idempotency.md](../backend/idempotency.md) |

Ekran dokümanlarındaki gereksinimler bu dosyadaki gereksinimlere dayanır; aynı davranış ekran dokümanında tekrar yazılmaz, kimliğiyle anılır. Biçim [swreq-standardi.md](swreq-standardi.md) §3'teki gibidir. Kimlik numaraları modül içinde sıralıdır.

---

## 1. Ağ (`NET`)

#### SWREQ-CMN-NET-001: Oturum başlığı ve 401 yenileme
- **İfade:** Sistem her API isteğine yetki ve dil başlığını eklemeli; 401 yanıtında refresh token ile oturumu yenileyip isteği yalnızca bir kez tekrar göndermeli; yenileme başarısızsa ya da tekrar gönderilen istek yine 401 alırsa oturumu kapatmalıdır.
- **Kod:** `pharmed_data/network/token_interceptor.dart`
- **Risk:** HAZ-004 · **Doğrulama:** T · **Eski kimlik:** SWREQ-NET-001, SWREQ-DATA-AUTH-005

#### SWREQ-CMN-NET-002: Stok değiştiren isteklerde Idempotency-Key
- **İfade:** Sistem, `idempotent: true` işaretli her stok değiştiren POST/PUT isteğine `Idempotency-Key` başlığı eklemelidir. Anahtar, akış kimliği, yöntem, yol ve gövdeden türetilmeli (SHA-256, ilk 32 hex); aynı akışta aynı uca aynı gövdeyle giden tekrar isteği aynı anahtarı taşımalıdır.
- **Kod:** `pharmed_data/network/idempotency.dart`, `base_remote_datasource.dart`
- **Risk:** HAZ-014 / RCM-004 · **Doğrulama:** T (istemci), backend testi · **Eski kimlik:** SWREQ-DATA-NET-IDEM-*

#### SWREQ-CMN-NET-003: Yoldaki isteğin ikinci kez gönderilmemesi
- **İfade:** Sistem, aynı `Idempotency-Key` ile bir istek hâlâ yanıt beklerken gelen ikinci isteği ağa göndermemeli, ilk isteğin sonucunu paylaşmalıdır (çift dokunma koruması).
- **Kod:** `InFlightDeduper` · **Risk:** HAZ-014 / RCM-004 · **Doğrulama:** T

#### SWREQ-CMN-NET-004: Sonucu bilinmeyen mutasyon
- **İfade:** Sistem, stok değiştiren bir istek zaman aşımına uğradığında bunu `net.mutation_outcome_unknown` olayıyla WARN seviyesinde loglamalı; kullanıcı aynı akışta tekrar denerse aynı anahtarı göndermelidir.
- **Risk:** HAZ-014 / RCM-004 · **Doğrulama:** T · **Açık:** sunucuda durum sorgusu (`GET /api/Idempotency/{key}`) yok — [idempotency.md](../backend/idempotency.md) "Açık konular"

#### SWREQ-CMN-NET-005: İstek ve akış kimlikleri
- **İfade:** Sistem her HTTP denemesine benzersiz `X-Request-Id`, bir işlem akışına ait isteklere `X-Flow-Id` başlığı eklemelidir.
- **Risk:** HAZ-017 / RCM-007 · **Doğrulama:** T

#### SWREQ-CMN-NET-006: Sunucu saati
- **İfade:** Sistem, sunucu yanıtlarından sunucu saatini izlemeli; tazelik ve süre hesaplarında cihaz saati yerine sunucu saatini (`ServerClock`) kullanmalıdır.
- **Kod:** `server_clock_interceptor.dart` · **Risk:** HAZ-013 · **Doğrulama:** T

## 2. Oturum ve yetki (`AUTH`)

#### SWREQ-CMN-AUTH-001: Hareketsizlik zaman aşımı
- **İfade:** Sistem, kullanıcı tanımlı süre boyunca etkileşimde bulunmazsa uyarı göstermeli ve süre dolunca oturumu kapatmalıdır. Client'ta uzun süren donanım işlemleri sırasında sayaç durdurulmalı (iç içe çağrılara dayanıklı sayaçla) ve her durdurma için karşılık gelen devam ettirme çağrısından sonra yeniden başlamalıdır.
- **Parametre:** `param.auth.clientIdleMinutes`, `param.auth.managerIdleMinutes`, `param.auth.idleWarningSeconds` · **Risk:** HAZ-004 · **Doğrulama:** T · **Ekran:** [client/auth.md](../screens/client/auth.md), [manager/auth-settings.md](../screens/manager/auth-settings.md)
- **Kod:** client `auth_notifier.dart` (`pauseInactivityTimer` / `resumeInactivityTimer`)
- **Not:** Her kabin işlem ekranının durdurma/devam çağrılarını eşli yaptığı doğrulanmalıdır; eşsiz bir durdurma oturumun hiç kapanmamasına yol açar.

#### SWREQ-CMN-AUTH-002: Menü yetki matrisi
- **İfade:** Sistem, oturum açan kullanıcıya yalnızca rol ve kullanıcı menü yetkisinin izin verdiği menüleri ve rotaları göstermelidir; yetkisiz rotaya doğrudan gidilememelidir.
- **Risk:** HAZ-004 · **Doğrulama:** T · **Ekran:** [manager/users.md](../screens/manager/users.md)

#### SWREQ-CMN-AUTH-003: Token'ların güvenli saklanması
- **İfade:** Sistem oturum token'larını şifreli yerel depoda tutmalı; client ve manager aynı cihazda çalışsa bile birbirinin verisini okumamalıdır (uygulama ve cihaz başına ayrı veri kökü).
- **Risk:** HAZ-016 / RCM-006 · **Doğrulama:** T, S

## 3. Yerel depo ve önbellek (`STORE`)

#### SWREQ-CMN-STORE-001: Yerel depo şifrelemesi
- **İfade:** Sistem yerel Hive kutularını, ilk açılışta üretilip işletim sisteminin güvenli deposunda (Windows Kimlik Bilgisi Yöneticisi / DPAPI, macOS Keychain) saklanan 32 baytlık AES anahtarıyla şifrelemelidir. Güvenli depo okunamazsa uygulama açılmaya devam etmeli ve durumu ERROR olarak loglamalıdır.
- **Kod:** `pharmed_data/storage/secure_hive_key.dart` · **Risk:** HAZ-016 / RCM-006 · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-STORE-002
- **Not:** Şifresiz devam etme kararı KVKK açısından risk yönetimiyle gözden geçirilmelidir.

#### SWREQ-CMN-STORE-002: Veri türüne göre önbellek politikası
- **İfade:** Sistem işlem verisini (stok, order, hasta) önbelleğe almamalı, her zaman ağdan okumalıdır. Kabin geometrisi en fazla 10 dakika, referans veri en fazla 24 saat taze sayılmalıdır.
- **Kod:** `pharmed_data/cache/cache_policy.dart` · **Risk:** HAZ-013 / RCM-003 · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-CACHE-001

#### SWREQ-CMN-STORE-003: Ağ yokken bayat kopya
- **İfade:** Sistem, tazelik süresi geçmiş geometri veya referans veriyi ağdan yenileyemezse bayat kopyayı kullanabilmeli, bunu kopyanın yaşıyla `cache.stale_used` olayıyla WARN seviyesinde loglamalıdır. Kopya yoksa ağ hatası dönmelidir.
- **Risk:** HAZ-013 / RCM-003 · **Doğrulama:** T

## 4. Log (`LOG`)

#### SWREQ-CMN-LOG-001: Kişisel veri maskeleme
- **İfade:** Sistem log kayıtlarında kişisel veri alanlarını (soyad, TC kimlik no, doğum tarihi, anne/baba adı, telefon, e-posta, adres, protokol no, sicil no, kilo/boy, parola, token) maskelemeli; kişiye ait nesnelerde ad alanlarını da maskelemeli; anahtardan bağımsız olarak geçerli TC kimlik numarası ve e-posta adreslerini maskelemelidir. İlaç, miktar ve konum bilgisi açık kalmalıdır.
- **Kod:** `pharmed_ui/logging/log_privacy.dart` · **Risk:** HAZ-015 / RCM-005 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-LOG-007
- **Not:** RCM-005 önceden "allowlist" olarak tanımlıydı; uygulama anahtar + değer kuralı kullanıyor. Risk kaydı bu PR'da uygulamaya göre düzeltildi.

#### SWREQ-CMN-LOG-002: İşlem akışı kimliği ve sabit olay kodları
- **İfade:** Sistem her kabin işlem akışına bir `flowId` atamalı, akışın tüm log kayıtlarında ve API isteklerinde bu kimliği taşımalı; kayıtlarda serbest metin yerine sabit olay kodları (ör. `serial.queue_timeout`) kullanmalıdır.
- **Risk:** HAZ-017 / RCM-007 · **Doğrulama:** T · **Ekran:** [client/cabop.md](../screens/client/cabop.md) (SWREQ-CLI-CABOP-033)

#### SWREQ-CMN-LOG-003: Yerel log saklama
- **İfade:** Sistem logları cihazda günlük dosyalara yazmalı ve 14 günden eski dosyaları açılışta ve gün değişiminde silmelidir.
- **Kod:** `file_log_sink.dart` · **Risk:** HAZ-017, HAZ-015 · **Doğrulama:** T

#### SWREQ-CMN-LOG-004: Log gönderimi
- **İfade:** Sistem logları boyut sınırlı bir giden kutusunda biriktirip sunucuya göndermeli; her kayıt cihaz kimliği, uygulama sürümü ve flavor bilgisini taşımalı; mesaj, hata ve yığın izi alanlarını sabit üst sınırlarla kırpmalıdır.
- **Kod:** `pharmed_ui/logging/shipping/` · **Parametre:** `param.log.uploadEnabled` · **Risk:** HAZ-017 / RCM-007 · **Doğrulama:** T
- **Açık:** giriş öncesi log gönderimi (#352).

## 5. Hata modeli (`ERR`)

#### SWREQ-CMN-ERR-001: Yapılandırılmış hata
- **İfade:** Sistem her hatayı kod, kategori (`user`, `rule`, `infra`, `hardware`, `bug`), yeniden denenebilirlik ve parametrelerle temsil etmeli; kullanıcıya gösterilen metni yalnızca UI katmanında koddan çevirmelidir.
- **Kod:** `pharmed_core/failure/app_exceptions.dart`, kabin ekranlarında `CabinOperationFailure` · **Risk:** HAZ-017 / RCM-009, HAZ-004 · **Doğrulama:** T

#### SWREQ-CMN-ERR-002: Hatanın sessiz geçmemesi
- **İfade:** Sistem, bir API isteği veya donanım komutu başarısız olduğunda kullanıcıya hata durumu göstermeli ve hatayı loglamalıdır; başarısız işlem başarılı gibi gösterilmemelidir.
- **Risk:** HAZ-004 · **Doğrulama:** T

## 6. Seri port ve kabin kartları (`HW`)

#### SWREQ-CMN-HW-001: Seri komut kuyruğu
- **İfade:** Sistem seri hatta komutları tek bir FIFO kuyruğundan sırayla göndermeli; bir komut yanıt beklerken başka komut gönderilmemeli ve kuyruk kilidi zorla kırılmamalıdır. Kuyrukta 15 saniyeden uzun bekleyen komut `serial.queue_timeout` olayıyla hata dönmelidir.
- **Kod:** `serial_command_queue.dart`, `serial_communication_service.dart` · **Risk:** HAZ-011 / RCM-002 · **Doğrulama:** T

#### SWREQ-CMN-HW-002: Yanıt-komut eşleşmesi
- **İfade:** Sistem, seri yanıtı yalnızca gönderdiği komuta karşılık geliyorsa kabul etmeli; eşleşmeyen yanıtı yok saymalı ve loglamalıdır.
- **Kod:** `serial_response_matcher.dart` · **Risk:** HAZ-011 / RCM-002 · **Doğrulama:** T

#### SWREQ-CMN-HW-003: Sessiz hat kurtarma
- **İfade:** Sistem, art arda en az 5 komut yanıtsız kaldığında ve hattan 30 saniyeden uzun süredir hiç bayt alınmadığında portu kapatıp yeniden açarak hattı kurtarmalıdır. Başarısız kurtarmadan sonra 3 saniye dolmadan yeni kurtarma denenmemelidir.
- **Risk:** HAZ-011 · **Doğrulama:** T

#### SWREQ-CMN-HW-004: Çekmece ve göz adresleme
- **İfade:** Sistem çekmece/göz adresini kabin dizaynından (kart, port, yön) hesaplamalı; kübik 20'lik çekmecede 4↔5 sütun çapraz kablolamasını uygulamalı, serum avadanlık portlarını 1..n sırasıyla adreslemelidir. Birim doz çekmecede port yönü dizayndaki değerden alınmalıdır.
- **Kod:** `cubic_wiring.dart`, `drawer_address.dart` · **Risk:** HAZ-010 / RCM-001 · **Doğrulama:** T, S
- **Açık — uyumsuzluk:** birim doz port yönü kodda sabit `isReversed: true` (#489). Bu gereksinimin son cümlesi bugün **karşılanmıyor**; #489 kapanana kadar sürüm notunda belirtilmelidir (RCM-010).

#### SWREQ-CMN-HW-005: Donanım trafik kaydı
- **İfade:** Sistem seri ve RFID trafiğinin son çerçevelerini kanal başına 200 kayıtlık halka tamponda tutmalı; donanım kaynaklı bir WARN/ERROR loglandığında kanal başına son 2 dakikadaki en fazla 30 çerçeveyi kayda eklemelidir.
- **Kod:** `hardware_traffic_log.dart` · **Risk:** HAZ-017 / RCM-008 · **Doğrulama:** T

## 7. RFID (`RFID`)

Avadanlık (Al-Ver) gereksinimleri **SWREQ-CMN-TRAY-001…003** de aynı dokümandadır.

Mobil RFID akışının gereksinimleri **SWREQ-CMN-RFID-001…005** (kapalı çekmece taraması, çevre etiketleri, engelleyen anomali, kayıt önce bildirim sonra, düzeltme için yeniden açma) ve test senaryoları [client/cabop.md](../screens/client/cabop.md) §8–9'da tanımlıdır; burada tekrarlanmaz. Bu dosya okuyucu katmanını ekler.

#### SWREQ-CMN-RFID-006: Okuyucu bağlantısı ve yapılandırma
- **İfade:** Sistem UHF RFID okuyucuya TCP üzerinden en fazla 5 saniyelik bağlantı süresiyle bağlanmalı; anten maskesini ve çıkış gücünü yapılandırmalı; komut yanıtını en fazla 3 saniye beklemeli, süre dolarsa hata dönmelidir.
- **Kod:** `pharmed_hardware/rfid/rfid_service.dart` · **Parametre:** `param.rfid.powerDbm` (bugün 30 dBm) · **Risk:** HAZ-A1, HAZ-A4 · **Doğrulama:** T, S

## 8. Şahit (`WITNESS`)

#### SWREQ-CMN-WITNESS-001: Şahitli işlem
- **İfade:** Sistem, ilacın şahitli alım bayrağı (alımda) veya fire/imha şahit bayrağı (fire/imhada) açıksa işlemi şahit kullanıcı kimlik doğrulaması olmadan kaydetmemeli ve kaydı şahidin kimliğiyle göndermelidir. İadede şahit istenmez.
- **Kod:** `witness_context.dart`, `witness_user_login_usecase.dart` · **Parametre:** `feature.witness` · **Risk:** HAZ-A2 · **Doğrulama:** T
- **Açık — uyumsuzluk:** mobil fire/imhada `witnessId` olarak oturumdaki kullanıcı gönderiliyor ([client/waste.md](../screens/client/waste.md)). Şahidin işlemi yapan kullanıcıdan farklı olma kuralı kodda doğrulanmalıdır.

## 9. Ölçü birimi (`MEDUNIT`)

#### SWREQ-CMN-MEDUNIT-001: Adet / ml çevrimi
- **İfade:** Sistem, ölçü birimli ilaçta (`isMeasureUnit`) backend'in ml tuttuğu stok ve eşikleri 1 adet = `dose` ml kuralıyla adede çevirmeli; ekranlar ve domain adetle (kesirli olabilir) çalışmalı; çevrim yalnızca veri sınırında (mapper okurken, DTO yazarken) yapılmalıdır. Sarf malzemeleri ve ölçü birimsiz ilaçlar her zaman adet bazındadır.
- **Kaynak:** #301 · **Risk:** HAZ-A2 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-MED-UNIT-001

#### SWREQ-CMN-MEDUNIT-002: Açık şişe
- **İfade:** Sistem bir gözde en fazla bir açık şişe (stoğun kesirli kısmı) bulunduğunu varsaymalı; boşaltma, imha ve sayımda gözden çıkan ilk şişeyi açık şişe olarak hesaplamalıdır.
- **Risk:** HAZ-A2 · **Doğrulama:** T

---

## 10. Test senaryoları

| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CMN-NET-U-001 | U | NET-001 | İstek 401, refresh başarılı → istek bir kez tekrarlanır |
| TC-CMN-NET-U-002 | U | NET-001 | Tekrar da 401 → oturum kapanır, ikinci tekrar yok |
| TC-CMN-NET-U-003 | U | NET-002 | Aynı akış + yol + gövde → aynı anahtar; gövde farklı → farklı anahtar |
| TC-CMN-NET-U-004 | U | NET-002 | `idempotent: false` uç → başlık yok |
| TC-CMN-NET-U-005 | U | NET-003 | Aynı anahtarla eşzamanlı iki çağrı → ağa tek istek |
| TC-CMN-NET-U-006 | U | NET-004 | Zaman aşımı → `net.mutation_outcome_unknown` WARN |
| TC-CMN-NET-U-007 | U | NET-005 | İki deneme → farklı `X-Request-Id`, aynı `X-Flow-Id` |
| TC-CMN-NET-I-001 | I | NET-002 | Backend aynı anahtarla ikinci isteği işlemez, ilk yanıtı döner |
| TC-CMN-AUTH-U-001 | U | AUTH-001 | Süre − uyarı süresi → uyarı; süre → oturum kapanır |
| TC-CMN-AUTH-U-002 | U | AUTH-001 | 2× pause, 1× resume → sayaç durur; 2. resume → sayaç başlar |
| TC-CMN-AUTH-W-001 | W | AUTH-002 | Yetkisiz menü → menüde yok, rotaya gidilemez |
| TC-CMN-STORE-U-001 | U | STORE-001 | Güvenli depo hatası → uygulama açılır, ERROR log |
| TC-CMN-STORE-U-002 | U | STORE-002 | Geometri 9 dk → kopya; 11 dk → ağ |
| TC-CMN-STORE-U-003 | U | STORE-003 | Ağ hatası + bayat kopya → kopya + `cache.stale_used`; kopya yok → hata |
| TC-CMN-STORE-U-004 | U | STORE-002 | Stok okuma → hiçbir zaman önbellekten değil |
| TC-CMN-LOG-U-001 | U | LOG-001 | `{surname, tcNo, drugName}` → ilk ikisi maskeli, ilaç açık |
| TC-CMN-LOG-U-002 | U | LOG-001 | Serbest metinde geçerli TC no / e-posta → maskeli; geçersiz 11 hane → açık |
| TC-CMN-LOG-U-003 | U | LOG-001 | Kişi nesnesinde `name` → maskeli; istasyon `name` → açık |
| TC-CMN-LOG-U-004 | U | LOG-003 | 15 günlük dosya → açılışta silinir |
| TC-CMN-LOG-U-005 | U | LOG-004 | Sınırı aşan yığın izi → kırpılır |
| TC-CMN-ERR-U-001 | U | ERR-001 | Her failure tipi → kod ve kategori dolu; çeviri UI'de |
| TC-CMN-HW-U-001 | U | HW-001 | Eşzamanlı iki komut → sırayla gider |
| TC-CMN-HW-U-002 | U | HW-001 | Kuyrukta 15 sn → `serial.queue_timeout` |
| TC-CMN-HW-U-003 | U | HW-002 | Başka komutun yanıtı → reddedilir, loglanır |
| TC-CMN-HW-U-004 | U | HW-003 | 5 sessiz komut + 31 sn veri yok → kurtarma; 5 komut ama 10 sn önce veri var → kurtarma yok |
| TC-CMN-HW-U-005 | U | HW-004 | Kübik 20'lik, sütun 4 → kartta sütun 5 adresi |
| TC-CMN-HW-U-006 | U | HW-004 | Birim doz, dizaynda `isPortReversed=false` → adres ters değil (**#489 kapanana kadar başarısız beklenir**) |
| TC-CMN-HW-U-007 | U | HW-005 | 201. çerçeve → en eski düşer; hata kaydına kanal başına en fazla 30 çerçeve |
| TC-CMN-HW-S-001 | S | HW-004 | Sahada her çekmece tipinde hedef göz açılır |
| TC-CMN-RFID-U-001 | U | RFID-006 | Yanıtsız komut → 3 sn'de hata |
| TC-CMN-RFID-U-002 | U | RFID-006 | Bağlantı 5 sn'de kurulamaz → hata, okuyucu durumu "bağlı değil" |
| TC-CMN-WITNESS-U-001 | U | WITNESS-001 | Şahitli ilaç, şahit yok → kayıt gönderilmez |
| TC-CMN-WITNESS-U-002 | U | WITNESS-001 | İade → şahit sorulmaz |
| TC-CMN-WITNESS-U-003 | U | WITNESS-001 | Şahit = işlemi yapan kullanıcı → reddedilir (doğrulanmalı) |
| TC-CMN-MEDUNIT-U-001 | U | MEDUNIT-001 | dose 100, backend 460 ml → 4,6 adet; yazarken 460 ml |
| TC-CMN-MEDUNIT-U-002 | U | MEDUNIT-002 | 4,6 adetten 1 boşalt → ilk çıkan 0,6 açık şişe |

## 11. RCM → gereksinim izlenebilirliği

| RCM | Gereksinim(ler) |
|---|---|
| RCM-001 | SWREQ-CMN-HW-004 |
| RCM-002 | SWREQ-CMN-HW-001, SWREQ-CMN-HW-002 |
| RCM-003 | SWREQ-CMN-STORE-002, SWREQ-CMN-STORE-003 |
| RCM-004 | SWREQ-CMN-NET-002, SWREQ-CMN-NET-003, SWREQ-CMN-NET-004 |
| RCM-005 | SWREQ-CMN-LOG-001 |
| RCM-006 | SWREQ-CMN-AUTH-003, SWREQ-CMN-STORE-001 |
| RCM-007 | SWREQ-CMN-NET-005, SWREQ-CMN-LOG-002, SWREQ-CMN-LOG-004, SWREQ-CLI-CABOP-033 |
| RCM-008 | SWREQ-CMN-HW-005 |
| RCM-009 | SWREQ-CMN-ERR-001 |
| RCM-010 | Süreç (GitHub `safety` etiketi, release kontrolü) — yazılım gereksinimi değil |
| RCM-011 | Süreç (CI) — yazılım gereksinimi değil |
| RCM-012 | Süreç (release notu) — yazılım gereksinimi değil |

## 12. Açık konular

- **#489:** SWREQ-CMN-HW-004 birim doz port yönü kısmı karşılanmıyor (bilerek açık bırakıldı).
- **Şahit:** mobil fire/imhada `witnessId` = oturumdaki kullanıcı; şahit ≠ işlemi yapan kuralı.
- **Şifresiz depo:** güvenli depo okunamazsa şifresiz devam etme kararı risk yönetimine sunulmalı.
- **Durum sorgusu:** zaman aşımından sonra mutasyon sonucunu sorgulayacak backend ucu yok.
- **#352:** giriş öncesi log gönderimi.

## 13. Değişiklik geçmişi

| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm (Parti 5) | #485 |
