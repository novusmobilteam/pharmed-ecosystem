# SCR-CLI-CENSUS-MST / SCR-CLI-CENSUS-MOB — İlaç Sayım

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-CENSUS-MST`, `SCR-CLI-CENSUS-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-census` |
| **Kod** | `features/census/master_census/`, `features/census/mobile_census/` (+ `report_extra_stock_dialog`, `extra_stock_summary_card`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md).

## 1. Amaç
Kabindeki fiziksel stoğun sayılıp kayıtla eşitlenmesi. Master'da her göz için sayım ve SKT girilir. Mobilde hastanın gözündeki ilaçların kabinde olup olmadığı RFID ile doğrulanır; fazla stok elle bildirilebilir.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-census`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Sayım modu (master): Tüm Kabin / Çekmece Bazlı / İlaç Bazlı | Seçim davranışı |
| SKT | Sayımda **her zaman göz başına** (tek SKT modu yok) |

## 4. Akış ve ekran durumları
### Master
- Mod seçici:
  - **Tüm Kabin:** görüntülenen kabinin tüm atamaları seçilir (kilitli seçim). Başka kabine geçilince o kabinin tamamı da eklenir; diğer kabinlerdeki seçim korunur.
  - **Çekmece Bazlı:** seçim sıfırlanır; sol tarafta üç durumlu (hiçbiri/kısmi/tümü) çekmece listesi.
  - **İlaç Bazlı:** göz/ilaç tek tek seçilir.
- Geçiş kuralları: Çekmece Bazlı → İlaç Bazlı seçimi korur; Tüm Kabin → İlaç Bazlı seçimi sıfırlar.
- "Sayımı Başlat" → yürütme (sayım + SKT). Bitince liste yenilenir ve İlaç Bazlı moda dönülür.

### Mobil
- Seçim mobil ortak akışla (hasta → reçete kalemleri). Kontrol çağrısı yok; doğrudan işlem dialogu.
- Beklenen: seçili RFID'li ilaçlar kapanış taramasında **kabinde okunmalı**. Bulunamayan → eksik stok.
- Kalem durumları: Sayıldı / Bulunamadı / Fazla.
- "Fazla Stok Bildir" dialogu (ilaç + adet). Bildirilenler özet kartında: "İşlem sonunda fazla stoklar bildirilecektir."
- İşlem dışı çıkarma veya koyma **engeller** (#467).

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant | Idempotent |
|---|---|---|---|---|
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Açılış, kuyruk sonu | M | — |
| `CompleteMasterCensusUseCase` | `PUT /CabinDrawrStock/censusQuantity` | Hedef kaydı | M | ✔ |
| `GetBedAssignmentsUseCase`, `GetPatientPrescriptionHistoryUseCase`, `GetCabinExpectedEpcsUseCase`, `GetPrescriptionItemByRfidTagUseCase` | bkz. [`refill.md`](refill.md) §5 | Mobil seçim ve uzlaştırma | B | — |
| `GetMedicinesUseCase` | `GET /Material/all` | Fazla Stok Bildir dialogunda ilaç seçimi | B | — |
| `CompleteMobileCensusUseCase` | `POST /CabinDrawrStock/censusQuantityMobile` | Kayıt | B | ✔ |
| `ReportMissingStockUseCase` / `ReportExcessStockUseCase` | bkz. [`cabop.md`](cabop.md) §5 | Kayıttan sonra | B | ✔ |

## 6. Donanım etkileşimi
Master çekmece; mobil çekmece + RFID.

## 7. Hata ve kenar durumları
Ortak. Ek: sayım girilmemiş kübik gözde kayıt atılmaz ([`cabop.md`](cabop.md) SWREQ-CLI-CABOP-016).

## 8. Gereksinimler
#### SWREQ-CLI-CENSUS-001: Sayım modları
- **İfade:** Sistem, master sayımda Tüm Kabin, Çekmece Bazlı ve İlaç Bazlı modlarını sunmalı ve modlar arası geçişte seçimi §4'teki kurallara göre korumalı veya sıfırlamalıdır.
- **Varyant:** Master · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MCENSUS-001/002

#### SWREQ-CLI-CENSUS-002: Tüm Kabin kilitli seçim
- **İfade:** Sistem, Tüm Kabin modunda görüntülenen kabinin tüm atamalarını seçmeli, bu seçimin tek tek kaldırılmasına izin vermemeli ve yeni görüntülenen kabinin atamalarını da seçime eklemelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-CENSUS-003: Sayım girişi ve SKT
- **İfade:** Sistem, master sayımda her göz için sayım ve SKT istemeli, sayım girilen gözde SKT'yi zorunlu tutmalı ve tek SKT modunu sayımda uygulamamalıdır.
- **Varyant:** Master · **Risk:** HAZ-A3, HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CENSUS-004: Bitişte mod
- **İfade:** Sistem, sayım kuyruğu bittiğinde veya durdurulduğunda listeyi yenilemeli ve İlaç Bazlı moda dönmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-CENSUS-010: Mobil sayım doğrulaması
- **İfade:** Sistem, mobil sayımda seçili RFID'li ilaçların kapanış taramasında kabinde okunup okunmadığını göstermeli; okunmayanları eksik stok olarak bildirmelidir.
- **Varyant:** Mobil · **Risk:** HAZ-A4 · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-CLI-CENSUS-*

#### SWREQ-CLI-CENSUS-011: Fazla stok bildirimi
- **İfade:** Sistem, mobil sayımda kullanıcının fazla stok olarak ilaç ve adet bildirmesine izin vermeli, bildirilenleri işlem süresince özetlemeli ve kayıttan sonra göndermelidir.
- **Varyant:** Mobil · **Doğrulama:** T

#### SWREQ-CLI-CENSUS-012: Engelleyen hareketler
- **İfade:** Sistem, mobil sayımda işlem dışı çıkarma veya kabine işlem dışı ilaç konmasını engelleyen anomali olarak ele almalıdır ([`cabop.md`](cabop.md) SWREQ-CMN-RFID-003).
- **Varyant:** Mobil · **Kaynak:** #467 · **Risk:** HAZ-A4 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-CENSUS-U-001 | U | 001 | Çekmece Bazlı'da 2 çekmece seçili → İlaç Bazlı'ya geç → seçim korunur |
| TC-CLI-CENSUS-U-002 | U | 001 | Tüm Kabin → İlaç Bazlı → seçim boş |
| TC-CLI-CENSUS-U-003 | U | 002 | Tüm Kabin, kabin B görüntülenir → A + B seçili; A'dan bir göz kaldırılamaz |
| TC-CLI-CENSUS-U-004 | U | 003 | Sayım girili, SKT yok → `isValid=false` (tek SKT ayarı açık olsa bile) |
| TC-CLI-CENSUS-U-005 | U | 004 | Kuyruk biter → mod İlaç Bazlı, liste yenilenir |
| TC-CLI-CENSUS-U-006 | U | 010 | 3 seçili etiketten 1'i okunmadı → kayıt + 1 eksik stok bildirimi |
| TC-CLI-CENSUS-U-007 | U | 011 | 2 fazla stok bildirildi → kayıttan sonra 2 bildirim, kayıt hatasında 0 |
| TC-CLI-CENSUS-W-001 | W | 001 | Çekmece Bazlı → üç durumlu çekmece listesi görünür |
| TC-CLI-CENSUS-W-002 | W | 011 | Fazla stok eklendi → özet kartı görünür |
| TC-CLI-CENSUS-I-001 | I | 001–004 | Tüm Kabin sayımı, 2 kabin, kübik + birim doz |
| TC-CLI-CENSUS-I-002 | I | 010–012 | Mobil: 1 ilaç eksik, 1 fazla bildirimi, tamamla |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.cabin.mobile` | Mobil varyant |
| `feature.cabin.serum*` | Serum gözlerinin sayıma girmesi |

Aday: `param.census.defaultMode` (master varsayılan sayım modu; bugün İlaç Bazlı). Kurum isteği olursa kataloğa eklenir.

## 11. Tasarım notları (Claude Design)
- Mod seçici segment olarak listenin üstünde; Çekmece Bazlı'da sol yerleşimin yanında çekmece listesi belirir.
- Mobil "Fazla Stok Bildir" dialogu: ilaç arama + adet + Ekle; özet kartı işlem paneli içinde.

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
