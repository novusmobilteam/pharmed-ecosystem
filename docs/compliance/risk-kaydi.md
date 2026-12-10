# Risk Kaydı (HAZ / RCM) — Taslak

- **Durum:** TASLAK (#485). Bu dosya ISO 14971 risk yönetim dosyasının **yerine geçmez**. Koddaki `HAZ-*` etiketlerinin anlamını tek yerde toplamak ve ekran dokümanlarının bunlara bağlanabilmesi için açıldı. Şiddet, olasılık ve kabul edilebilirlik değerlendirmesi risk yönetimi sürecinde yapılmalı ve buraya işlenmelidir.
- **Kural:** HAZ ve RCM numaraları asla yeniden kullanılmaz.

## 1. Kodda anılan tehlikeler (kullanımdan çıkarıldı)

| HAZ | Tehlike (çıkarım) | Kodda nerede | Durum |
|---|---|---|---|
| HAZ-001 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-002 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-003 | Yanlış/bozuk veri gösterimi (hatalı DTO→domain dönüşümü, yanlış stok rengi/özet) | `MappingException`, kabin özet görünümü, KPI kartı | Çıkarım |
| HAZ-004 | Hatanın/yetkisiz erişimin sessiz geçmesi, denetim izinin kaybolması | `ApiRequestMixin` (client+manager), servis seçimi, navigasyon kilidi | Çıkarım |
| HAZ-005 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-006 | Kabin işlemi yarıda bırakılarak başka ekrana geçilmesi (açık çekmece, kaydedilmemiş stok) | `NavigationLockNotifier` | Çıkarım |
| HAZ-007 | Eski (stale) önbellek verisinin güncelmiş gibi gösterilmesi | `MedStaleBanner`, `MedStatBox`, önbellek politikası | Çıkarım |
| HAZ-008 | Sınır değerde (0/boş) ekranın çökmesi veya yanlış oran göstermesi | `MedRingChart` | Çıkarım |
| HAZ-009 | Oturumun açık kalması, başka kişinin oturumla işlem yapması | Oturum zaman aşımı (client + manager) | Çıkarım |

## 2. Aday tehlikeler (ekran dokümantasyonu sırasında belirlendi)

Bu tehlikeler ekran dokümanlarında risk alanı doldurulurken ihtiyaç duyuldu. Numara verilmeden önce risk yönetimi tarafından değerlendirilmelidir. Dokümanlarda `HAZ-A1` gibi geçici kimlikle anılırlar.

| Geçici | Aday tehlike | İlgili ekranlar |
|---|---|---|
| HAZ-A1 | Yanlış hastaya ilaç verilmesi (yanlış hasta seçimi, başka hastanın ilacının alınması) | Alım (master/mobil), mobil dolum |
| HAZ-A2 | Yanlış ilaç / yanlış miktar alınması | Alım, iade, Al-Ver |
| HAZ-A3 | Miadı geçmiş ilacın kabine konması veya hastaya verilmesi | Dolum, sayım, alım |
| HAZ-A4 | Kayıtlı stok ile fiziksel stoğun ayrışması (kayıtsız çıkarma/koyma) | Tüm kabin işlemleri, RFID uzlaştırma |
| ~~HAZ-A5~~ | Çift kayıt → HAZ-014 olarak numaralandı (§3) | — |
| HAZ-A6 | Çekmece/kapak açık kalması, yetkisiz erişim | Master/mobil çekmece oturumu |
| HAZ-A7 | Şahit gerektiren işlemin şahitsiz yapılması | Alım, fire/imha |
| HAZ-A8 | Kurum konfigürasyonunun yanlış/uyumsuz olması (açık olmaması gereken özelliğin açık olması, bağımlı parametrenin eksik olması) | Tüm parametrik ekranlar, admin panel |
| HAZ-A9 | Karekod izlenebilirliğinin kaybolması | Alım, iade, okutulmayan karekodlar |

## 3. Teknik değerlendirmeden gelen tehlikeler (2 Aralık 2026)

Kaynak: [`teknik-degerlendirme-2026-12.md`](teknik-degerlendirme-2026-12.md). Numara verildi, çünkü kontrol ölçüleri uygulanmış ve issue'larla izleniyor. Şiddet ve olasılık değerlendirmesi yine risk yönetimine aittir.

| HAZ | Tehlike | Kontrol ölçüsü | Durum |
|---|---|---|---|
| HAZ-010 | Yanlış gözün açılması (port yönü / adresleme hatası) | RCM-001 (kübik ve serum adresleme) | **Açık:** birim doz port yönü kodda sabit `true` (#489) |
| HAZ-011 | Seri hatta komut çakışması, yanıtın yanlış komuta eşlenmesi | RCM-002 | Kontrol altında |
| HAZ-012 | Seri port I/O'da uygulamanın donması (kabin işlemi yarıda kalır) | — | **Açık** (#327) |
| HAZ-013 | Bayat kabin geometrisiyle çekmece açılması (süresiz cache) | RCM-003 | Kontrol altında |
| HAZ-014 | Aynı stok hareketinin iki kez işlenmesi (zaman aşımı sonrası tekrar) | RCM-004 | Kontrol altında. Aday HAZ-A5 bununla birleşti |
| HAZ-015 | Hasta verisinin loglara ve sunucuya maskesiz gitmesi (KVKK) | RCM-005 | Kontrol altında |
| HAZ-016 | Oturum anahtarlarının ele geçirilmesi, uygulamalar arası veri karışması | RCM-006 | Kontrol altında |
| HAZ-017 | Sahadaki bir hatanın kök nedeninin bulunamaması (iz kaybı) | RCM-007, RCM-008, RCM-009 | Kontrol altında. Kalan: giriş öncesi log gönderimi (#352) |

Aday tehlikelerden **HAZ-A3** (miadı geçmiş ilacın verilmesi) için #49 2 Aralık 2026'da kapatıldı. Uygulanan kontrol ölçüsü risk yönetimi tarafından RCM olarak kaydedilmelidir.

## 4. Risk kontrol ölçüleri (RCM)

| RCM | Ölçü | Tür | Uygulandığı yer | Issue / PR | Doğrulama |
|---|---|---|---|---|---|
| RCM-001 | Kübik 20'lik çekmecede 4↔5 sütun çapraz kablolama düzeltmesi; serum avadanlık portu sıralı (1..n) | Tasarım | `cubic_wiring.dart`, `drawer_address.dart`, serum yerleşimi | #275, #281 | `cubic_addressing_test.dart`, `tray_lock_test.dart` |
| RCM-002 | Seri komut FIFO kuyruğu, kilit asla kırılmaz, komut başına süre sınırı, yanıt-komut eşleşme doğrulaması | Tasarım | `pharmed_hardware` seri servis | #340 / #359 | Birim test (seri servis) |
| RCM-003 | Ortak CacheStore: veri türüne göre politika, TTL, şema sürümü, bayat bilgisi; kabin dizaynında sürüm kontrolü | Tasarım | `pharmed_data` | #347 / #367 | Birim test |
| RCM-004 | Stok değiştiren her POST'ta `Idempotency-Key` (backend aynı anahtarı tekrar işlemez) | Tasarım (backend ile) | `pharmed_data` istek katmanı | #348 / #368, `docs/backend/idempotency.md` | Birim test + backend testi |
| RCM-005 | Log maskeleme: kişisel veri anahtarları, kişi nesnelerinin ad alanları ve metindeki TC no / e-posta maskelenir; oturumda yalnızca `userId` | Tasarım | Log altyapısı | #345 / #365 | Birim test |
| RCM-006 | Uygulama ve cihaz başına veri kökü; token'lar şifreli depoda | Tasarım | client, manager | #346 / #366 | Birim test, saha kontrolü |
| RCM-007 | İşlem akış kimliği (`flowId`), `X-Request-Id` / `X-Flow-Id` başlıkları, sabit olay kodları | Tasarım | Log altyapısı, kabin kuyrukları | #343 / #362, #363 | Birim test |
| RCM-008 | Seri/RFID trafik halka tamponu; donanım hatası kaydına son çerçeveler eklenir | Tasarım | `pharmed_hardware`, client | #344 / #364 | Birim test |
| RCM-009 | Hata kodu modeli (`code`, `category`, `retryable`, `params`); çeviri yalnızca UI'de | Tasarım | core, ui | #351 / #371 | Birim test |
| RCM-010 | `safety` etiketi; açık safety issue varken release alınmaz | Süreç | GitHub, release süreci | #341 / #360 | İnceleme |
| RCM-011 | PR kontrolleri: format, analyze, test, katman bağımlılığı, yasak kalıp taraması | Süreç | `tests.yml`, `tool/ci/` | #342 / #361 | CI |
| RCM-012 | Sahaya giden her build etiketli ve release notlu | Süreç | `release-notes.yml` | #349 / #369 | İnceleme |

Her RCM'nin hangi yazılım gereksinimiyle uygulandığı [cmn-gereksinimleri.md §11](cmn-gereksinimleri.md#11-rcm--gereksinim-izlenebilirliği)'dedir. Ekran dokümanlarındaki gereksinimler, uyguladıkları ölçüye `RCM-NNN` ile bağlanır. Örneğin `SCR-CLI-CABOP` dokümanındaki SWREQ-CLI-CABOP-033 akış logu gereksinimi RCM-007'yi uygular.
