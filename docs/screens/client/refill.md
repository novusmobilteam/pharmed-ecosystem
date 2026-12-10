# SCR-CLI-REFILL-MST / SCR-CLI-REFILL-MOB — İlaç Dolum

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-REFILL-MST`, `SCR-CLI-REFILL-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-refill` |
| **Kod** | `features/refill/master_refill/` (selection + execution notifier), `features/refill/mobile_refill/` (Riverpod Notifier + dialog) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md).

## 1. Amaç
- **Master:** Eczaneden gelen ilaçların, ilaç atanmış gözlere konması. Her gözde mevcut sayım, konulan miktar ve SKT kaydedilir.
- **Mobil:** Bir hastanın eczaneden hazırlanmış (RFID etiketli) ilaçlarının, hastaya atanmış göze konması. Konduğu RFID ile doğrulanır.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-refill`. Ek kullanıcı/istasyon bayrağı yok.

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| `StationCabinsContext` (master) / `CabinVisualizerData` (mobil) | Dashboard | Kabinler / mobil kabin yerleşimi |
| `param.refill.perCellMiad` | `SystemParameter.MiadDate` | Birim dozda göz başına ↔ tek SKT; ekran açılışında sunucudan yenilenir, kuyruk başında okunur |
| Mobil: tarih ön ayarı, hareket durumu filtresi | Ekran | Reçete kalemi listesi |

## 4. Akış ve ekran durumları

### Master
1. Seçim ([`cabop.md`](cabop.md) §4.1). Başlangıçta seçim **boş**. Liste: ilaç, konum, stok, min/kritik/maks, stok seviyesi, SKT.
2. "Doluma Başla" → kuyruk → yürütme.
3. Giriş: sayım + dolum + SKT. Dolum girilmese de sayım veya SKT değiştiyse kaydedilir.
4. Bitiş: liste yenilenir, seçim temizlenir.

Durumlar: yükleniyor · ağ hatası · kabin yok · liste boş ("Bu kabine atanmış ilaç yok") · seçim var · yürütme durumları.

### Mobil
1. Sol: çekmeceler. Orta: göz ızgarası (yatak/hasta). Sağ: hasta listesi → reçete kalemleri (tarih ön ayarı, durum filtresi; kalem başına etiket sayısı ya da "RFID yok").
2. Kalemler seçilir → "Doluma başla" → işlem dialogu ([`cabop.md`](cabop.md) §4.4).
3. Beklenen: seçili RFID'li ilaçların etiketleri kapanış taramasında **kabine girmiş**.
4. Anomali: konmayan ilaç (engellemez, kayda alınmaz) · başka hastanın ilacı / kayıtsız etiket konması (**engeller**) · mevcut stoktan izinsiz çıkarma (**engeller**).
5. Kayıt: kabine konduğu kesinleşen RFID'li hedefler + seçili RFID'siz kalemler. Ardından eksik ve fazla stok bildirimleri gönderilir.

Durumlar: veri yok · hasta listesi · gözde hasta yok · reçete yükleniyor · kalem listesi · dialog adımları · başarı snackbar'ı ("Dolum işlemi başarıyla tamamlandı.").

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant | Idempotent |
|---|---|---|---|---|
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Açılış, kuyruk sonu | M | — |
| `RefillMasterCabinUseCase` | `POST /CabinDrawrStock` | Hedef kaydı (değişiklik varsa) | M | ✔ |
| Sistem parametreleri | Ayarlar (`refreshSystemParameters`) | Ekran açılışı | M | — |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | B | — |
| `GetPatientPrescriptionHistoryUseCase` | `GET /Prescription/prescriptionByPatientId/{patientId}` | Hasta/göz seçimi, filtre | B | — |
| `GetCabinExpectedEpcsUseCase` | `GET /CabinDrawrStockRfidTag/{cabinId}` | İşlem başı | B | — |
| `GetPrescriptionItemByRfidTagUseCase` | `GET /Prescription/detail/byRfidTag/{epc}` | Yabancı etiket çözümü | B | — |
| `RefillMobileCabinUseCase` | `POST /CabinDrawrStock/mobileCabin` | Kapanış taraması sonrası kayıt | B | ✔ |
| `ReportMissingStockUseCase` / `ReportExcessStockUseCase` | `POST /CabinDrawrStock/mobileStockShortageReported/{id}` / `POST /CabinDrawrStock/mobileExcessStockReported` | Kayıttan sonra | B | ✔ |

## 6. Donanım etkileşimi
Master çekmece oturumu (birim doz, kübik, serum), kamera. Mobil çekmece + RFID.

## 7. Hata ve kenar durumları
Ortak ([`cabop.md`](cabop.md) §7). Ek: master'da manager'dan değişmiş SKT modu ekrana her girişte yeniden çekilir.

## 8. Gereksinimler
#### SWREQ-CLI-REFILL-001: Dolum girişi
- **İfade:** Sistem, master dolumda her göz için sayım, dolum miktarı ve SKT girişine izin vermeli; dolum girilen gözde SKT'yi zorunlu tutmalı (tek SKT modunda tek alan yeterli) ve dolum girilmese bile sayım ya da SKT değişmişse hedefi kaydetmelidir.
- **Varyant:** Master · **Risk:** HAZ-A3, HAZ-A4 · **Parametre:** `param.refill.perCellMiad` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MREFILL-001/002, SWREQ-CLI-REFILL-*

#### SWREQ-CLI-REFILL-002: Değişiklik yoksa kayıt yok
- **İfade:** Sistem, değişiklik içermeyen dolum hedefi için kayıt isteği göndermemelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-REFILL-003: Başlangıç seçimi
- **İfade:** Sistem, master dolum seçim ekranını boş seçimle açmalı; çekmeceye dokunmak o çekmecedeki tüm atanmış gözleri, Açık Raf'ta ilaç seçimi ise yalnızca o atamayı seçmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-REFILL-010: Mobil beklenen etiketler
- **İfade:** Sistem, mobil dolumda seçili RFID'li kalemlerin etiketlerini beklenen etiket kümesi olarak türetmeli ve dolum hedeflerini açılış öncesi taramanın baseline'ına katmamalıdır.
- **Varyant:** Mobil · **Kaynak:** Aralık 2026 okuma alanı kararı · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-REFILL-011: Mobil engelleyen durumlar
- **İfade:** Sistem, mobil dolumda kabine başka hastanın ilacı ya da kayıtsız bir etiket konduğunda veya mevcut stoktan izinsiz çıkarma olduğunda tamamlamayı engellemelidir ([`cabop.md`](cabop.md) SWREQ-CMN-RFID-003). Seçili ilacın konmaması engellememeli, kayda alınmamalıdır.
- **Varyant:** Mobil · **Kaynak:** #467 · **Risk:** HAZ-A1, HAZ-A4 · **Doğrulama:** T, S

#### SWREQ-CLI-REFILL-012: Mobil kayıt içeriği
- **İfade:** Sistem, mobil dolum kaydına yalnızca kabine konduğu kesinleşen RFID'li hedefleri ve seçili RFID'siz kalemleri dahil etmelidir.
- **Varyant:** Mobil · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-REFILL-013: Mobil bildirimler
- **İfade:** Sistem, mobil dolum kaydından sonra izinsiz çıkarılan mevcut stok için eksik stok, kabine konan yabancı etiketler için fazla stok bildirimi göndermelidir. Konmayan dolum hedefi için bildirim göndermemelidir.
- **Varyant:** Mobil · **Risk:** HAZ-A4 · **Doğrulama:** T

## 9. Doğrulama
### 9.1 Birim (U)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-REFILL-U-001 | 001 | Tek SKT modu, 3 gözde dolum, tek SKT girili | `isValid` | true; parametrelerde her göze aynı SKT |
| TC-CLI-REFILL-U-002 | 001 | Göz başına SKT, bir gözde dolum var SKT yok | `isValid` | false |
| TC-CLI-REFILL-U-003 | 002 | Hedefte hiçbir değişiklik yok | `confirmCurrent` | `RefillMasterCabinUseCase` çağrılmaz |
| TC-CLI-REFILL-U-004 | 003 | Çekmecede 4 atama | `toggleDrawer` | 4'ü seçili; tekrar → hiçbiri |
| TC-CLI-REFILL-U-005 | 010 | 2 seçili RFID'li kalem | Baseline kurulur | Hedef etiketler baseline'da değil, beklenen kümede |
| TC-CLI-REFILL-U-006 | 011 | Kapanışta başka hastanın etiketi | Uzlaştırma | Engelleyen anomali, Bu Haliyle Tamamla yok |
| TC-CLI-REFILL-U-007 | 011/012 | 2 hedeften 1'i konmadı | Bu Haliyle Tamamla | Kayıtta 1 hedef; eksik stok bildirimi yok |
| TC-CLI-REFILL-U-008 | 013 | Baseline etiketi kapanışta yok | Kayıt | Eksik stok bildirimi gönderilir |

### 9.2 Arayüz (W)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-REFILL-W-001 | 003 | Seçim yok | Seçim ekranı | "Doluma Başla" görünmez |
| TC-CLI-REFILL-W-002 | 001 | `perCellMiad=false`, birim doz | Yürütme gövdesi | Tablonun üstünde tek SKT alanı |
| TC-CLI-REFILL-W-003 | 010 | RFID'siz kalem | Mobil kalem listesi | "RFID yok" rozeti |

### 9.3 Entegrasyon (I)
| TC | Doğrular | Senaryo | Ortam |
|---|---|---|---|
| TC-CLI-REFILL-I-001 | 001–003 + CABOP | 2 kabin, birim doz + kübik + serum avadanlık dolumu | mock |
| TC-CLI-REFILL-I-002 | 010–013 | Mobil: 3 ilaç seç, 2'sini koy, 1 yabancı ilaç koy → düzelt → tamamla | mock RFID senaryosu |

### 9.4 Saha (S)
Mobilde açık çekmecenin uzak ucundaki ilacın kapanış taramasında okunması; kabin yanındaki arabadaki etiketlerin konmuş sayılmaması.

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `param.refill.perCellMiad` | SKT alanının yeri ve sayısı |
| `feature.cabin.mobile` | Mobil varyantın varlığı |
| `feature.cabin.serum*` | Serum avadanlık/Açık Raf seçimi ve yürütmesi |
| `param.ui.expiringSoonDays` | Listede SKT renk eşiği (30 gün) |

## 11. Tasarım notları (Claude Design)
- Master seçim listesinde SKT ve stok seviyesi rengi dolum kararını verdirir; öne çıkmalı.
- Mobilde "Yerleştirilen 2/3" sayacı ve kalem bazlı durum (Bekleniyor → Yerleştirildi / Bulunamadı) dialogun ana bilgisi.

## 12. Açık konular
- Mobil notifier'ın ChangeNotifier'a taşınması (ADR 0001).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
