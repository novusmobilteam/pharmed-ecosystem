# Teknik Değerlendirme (2 Aralık 2026) — Bulgu ve Aksiyon İzleme

- **Kaynak:** "PharMed — Staff Engineer Teknik Değerlendirme" dokümanı (Claude Docs, 2 Aralık 2026). İnceleme `dev` @ 163bbf7 üzerinde yapıldı.
- **Bu dosya:** Değerlendirmedeki bulguların ve 21 maddelik yol haritasının durumunu repoda, kodla birlikte sürümlü tutar. Bulgular risk kaydına ([`risk-kaydi.md`](risk-kaydi.md)) tehlike (HAZ) ve risk kontrol ölçüsü (RCM) olarak işlendi; ekran dokümanları ([`../screens/README.md`](../screens/README.md)) bu ölçülere bağlanır.
- **Son güncelleme:** 10.12.2026, `dev` @ 0d93942 sonrası (#485).

## 1. Özet

| Durum | Madde sayısı |
|---|---|
| Tamamlandı | 13 |
| Kısmen tamamlandı | 3 |
| Başlanmadı | 1 |
| Kapsam dışı bırakıldı (kullanıcı kararı) | 4 (biri hâlâ açık risk, bkz. §3) |

## 2. Yol haritası maddelerinin durumu

| # | Öncelik | Madde | Issue | PR | Durum |
|---|---|---|---|---|---|
| 1 | P0 | Birim doz port yönünü `slot.isPortReversed`'a bağla, sabit `true`'yu kaldır | #489 | — | **Kapsam dışı bırakıldı, kod hâlâ sabit `true`** (§3) |
| 2 | P0 | Alım planlamada ön-arka göz sırası ve miadı geçmiş ilacı dışlama | #49 | — | Kapsam dışı bırakıldı; #49 2 Aralık'ta kapatıldı |
| 3 | P0 | Seri port: FIFO komut kuyruğu, kilit kırmayı kaldır, yanıt-komut doğrulaması | #340 | #359 | ✔ Tamamlandı. Ayrı isolate'e taşıma (#327 donma) **açık** |
| 4 | P0 | `safety` etiketi; açık safety issue varken release yok kuralı | #341 | #360 | ✔ |
| 5 | P1 | PR kontrolleri: format, analyze, test, bağımlılık kuralı, yasak kalıp taraması | #342 | #361 | ✔ (`tests.yml`, `tool/ci/`) |
| 6 | P1 | Log korelasyonu: X-Request-Id / X-Flow-Id, flowId, olay kodları | #343 | #362, #363 | ✔ |
| 7 | P1 | Seri/RFID trafik halka tamponu, hata kaydına ekleme | #344 | #364 | ✔ |
| 8 | P1 | Log maskeleme (allowlist), hasta verisi loga girmesin (KVKK) | #345 | #365 | ✔ |
| 9 | P1 | Uygulama ve cihaz başına veri kökü + şifreli token deposu | #346 | #366 | ✔ (#39 kapandı) |
| 10 | P1 | Ortak CacheStore: politika, TTL, şema sürümü, bayat bilgisi | #347 | #367 | ✔ |
| 11 | P1 | İşlem POST'larına Idempotency-Key | #348 | #368 | ✔ (`docs/backend/idempotency.md`) |
| 12 | P1 | Saha build'leri için etiket + release notu, dal modeli | #349 | #369 | ✔ (tek `dev` + etiket) |
| 13 | P1 | Mobil dolum RFID baseline düzeltmesi + state machine testleri | #321, #323 | — | Kapsam dışı bırakıldı; ikisi de 2 Aralık'ta kapatıldı. Akış 6 Aralık'ta kapalı çekmece taramasına geçti (#420) |
| 14 | P1 | Serum avadanlık portu sıralı (1..n) | #281 | — | Kapsam dışı bırakıldı; 2 Aralık'ta kapatıldı |
| 15 | P2 | `pharmed_logging` paketi, l10n alt katmanlardan çıksın, DTO'lar data'ya | #350 | #370 | ◐ Uygulama importları kalktı. Kalan: logging paketi, DTO taşıma, `contextlessL10n` |
| 16 | P2 | Hata kodu modeli (`code`, `category`, `retryable`, `params`) | #351 | #371 | ✔ |
| 17 | P2 | Manager'ı `pharmed_hardware`'e geçir, dosya log + gönderim | #352 | #372 | ◐ Kalan: mixin/flavor kopyaları, giriş öncesi log gönderimi (X-Device-Key, backend) |
| 18 | P2 | Client state yönetimi ADR'si ve kalan ekranların geçişi | #353 | #373 | ✔ ADR 0001. Kalan geçişler ekran dokümanlarının "Açık konular" bölümlerinde |
| 19 | P2 | Büyük notifier'lardan saf hesaplama sınıflarını ayır ve test et | #354 | — | ✖ Başlanmadı |
| 20 | P2 | SOUP listesi, hive → hive_ce, SWREQ → test izlenebilirlik raporu | #355 | #374 | ◐ SOUP + CI kontrolü + izlenebilirlik raporu tamam. Kalan: risk kontrol noktalarına HAZ referansları → #485 ile [`risk-kaydi.md`](risk-kaydi.md)'de başladı |
| 21 | P2 | Ölü ve kalıntı kod temizliği | #356 | #375 | ✔ |

Kapsam dışı madde ve issue'lar 2 Aralık'taki çalışmada kullanıcı kararıyla ayrıldı: #281, #321, #323 ve P0 1–2.

## 3. Hâlâ açık risk: birim doz port yönü

`packages/pharmed_core/lib/src/features/cabin/domain/entity/drawer_address.dart` satır 84:

```dart
isReversed: true, // slot?.isPortReversed ?? false,
```

Kodun kendi yorumu bu satırın yalnızca test ortamında kullanılması, "bu haliyle production'a alınmaması" gerektiğini söylüyor. Saha build'leri `dev`'den etiketle çıkıyor. Normal kablolu (ters bağlı olmayan) birim doz çekmecesi olan bir kabinde **yanlış göz açılır** (HAZ-010).

- #489 (`safety`, `priority:p0`) ile izleniyor. Şimdilik çözülmeyecek, unutulmaması için bilinçli olarak açık tutuluyor. #341'deki kurala göre her release'te durumu değerlendirilmelidir.
- CI'daki yasak kalıp taraması (`GEÇİCİ`) yalnızca PR'ın **eklediği** satırlara baktığı için bu satırı yakalamıyor.
- Sahadaki kabinlerin hepsinin ters bağlı olduğu biliniyorsa bu bilgi risk kaydına gerekçe olarak yazılmalıdır.

## 4. Açık kalan diğer maddeler

| Issue | Konu | İlgili ekran dokümanları |
|---|---|---|
| #327 (P0) | Yanlış COM portta dashboard donması: seri I/O'nun ayrı isolate'e taşınması | `SCR-CLI-DASH` (Parti 3), `SCR-CLI-CABOP` |
| #137 | Açılışta donanım/bağımlılık kontrolü | `SCR-CLI-SETUP`, `SCR-CLI-DASH` (Parti 3) |
| #350, #352 | Katman bağımlılıkları, manager log gönderimi | Ortak altyapı (CMN) dokümanları |
| #354 | Büyük sınıflardan saf hesaplama sınıflarını ayırma | Ekran dokümanlarındaki birim testlerin (U) çoğu bu ayrıştırmaya bağlı: `master_intake_selection_notifier`, `cabin_design_notifier`, `qr_scan_dialog` |
| #355 | HAZ referansları | Bu dosya + [`risk-kaydi.md`](risk-kaydi.md) |

## 5. Ekran dokümantasyonuna yansıması (#485)

- **Gereksinimler:** Değerlendirmenin getirdiği ortak davranışlar (log korelasyonu, idempotency, cache politikası, seri komut kuyruğu, maskeleme, şifreli token) `CMN-*` modüllerinde gereksinim olarak yazılacak. Bunun için #485'e ayrı bir parti eklendi (ortak altyapı). Kabin ekranları bu gereksinimlere atıf yapar (ör. `SCR-CLI-CABOP` §5 idempotency, SWREQ-CLI-CABOP-033 akış logu).
- **Risk:** Bulgular `HAZ-010…HAZ-017` ve `RCM-001…RCM-012` olarak taslak risk kaydına işlendi.
- **Test:** Değerlendirmede "test öncelikleri" olarak sayılan saf mantıklar (adres hesabı, alım planlama, ölçü birimi, RFID uzlaştırma, seri kuyruk, mapper, cache) ekran dokümanlarının §9 birim test senaryolarıyla örtüşür. Testler yazılırken bu liste ve #354 birlikte ele alınmalıdır.
