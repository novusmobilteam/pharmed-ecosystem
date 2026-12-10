# SCR-CLI-REFUND-MST / SCR-CLI-REFUND-MOB — İlaç İade

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-REFUND-MST`, `SCR-CLI-REFUND-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-return` |
| **Kod** | `features/refund/master_refund/` (selection + execution notifier, `refundable_item_card`, `hospitalization_info_card`), `features/refund/mobile_refund/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md).

## 1. Amaç
Hastaya alınıp uygulanmayan ilacın iade tipine göre geri verilmesi: kendi gözüne (Yerine İade), iade çekmecesine, iade kutusuna veya eczaneye. Mobilde iade yalnızca eczaneye ve donanımsızdır.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-return`. İade tipi ilaç/reçete kaleminden gelir (`ReturnType`).

| ReturnType | Etiket | Donanım |
|---|---|---|
| `toOrigin` | Yerine İade | ✔ ilacın kendi gözü |
| `toDrawer` | Çekmeceye İade | ✔ iade çekmecesi (kübik çekmecenin son sütunu) |
| `toReturnBox` | İade Kutusuna İade | — |
| `toPharmacy` | Eczaneye İade | — |
| `nonRefundable` | İade Edilemez | — (seçilemez) |

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Hasta filtresi: İade Yapılabilir Durumdakiler | Hasta listesi |
| Kalem `dosePiece` (uygulanan doz) | İade miktarının üst sınırı |
| Alımda okutulan karekodlar | İadede karekod zorunluluğu |

## 4. Akış ve ekran durumları
### Master
1. Sol: hasta paneli. Sağ: yatış bilgi kartı + iade edilebilir kalem kartları (ilaç, uygulanan doz, iade tipi rozeti, miktar stepper).
2. **Donanımsız tipler**: kart üzerindeki **"İade Et"** → kontrol + kayıt → "İade başarılı — Lütfen iade edilen ilacı eczacıya teslim ediniz."
3. **Donanımlı tipler**: onay kutusuyla seçilir → **"İadeyi Başlat"**:
   1. Seçili tüm kalemler kontrol edilir. **Biri bile hatalıysa liste hiç başlatılmaz**, hatalı kalem işaretlenir.
   2. Fiziksel çekmece ve karekod gereksinimleri dialog açılmadan önce çözülür.
   3. Alımda karekodu okutulmuş kalemler için **sırayla karekod dialogları**. Okutulan kodun bu kalemin alımında okutulmuş olması doğrulanır. İptal edilirse hiçbir çekmece açılmaz, seçim korunur.
   4. Kuyruk → yürütme. İade miktarı salt okunur. Fiziksel kapanışla da tamamlanır. Al-Ver olabilir.
4. Bitiş: liste yenilenir, miktarlar ve kalem durumları sıfırlanır.

### Mobil
1. Hasta listesi (yatak atamalarından) → kalem → miktar (uygulanan dozla sınırlı) → **"İade Et"**.
2. Kontrol ediliyor → iade ediliyor → başarı ya da hata.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant | Idempotent |
|---|---|---|---|---|
| Hasta listesi uçları | bkz. [`intake-mst.md`](intake-mst.md) §5 | — | M | — |
| `GetMasterRefundablesUseCase` | `GET /Prescription/detail/getReturn/{hospitalizationId}` | Hasta seçimi | M | — |
| `CheckMasterRefundStatusUseCase` | `POST /Prescription/detail/{id}/refundControl` | Her kalem, başlatmadan önce | M | — |
| `CompleteRefundUseCase` | `toOrigin`: `POST /Prescription/detail/{id}/refundInstead`. `toDrawer`: `…/refundDrawr`. `toReturnBox`: `…/refundReturnBox`. `toPharmacy`: `…/refundPharmacy` | Kalem kaydı (kalem başına ayrı) | M | ✔ |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | B | — |
| `GetMobileRefundablesUseCase` | `GET /Prescription/detail/getReturnMobileCabin/{hospitalizationId}` | Hasta seçimi | B | — |
| `CheckMobileRefundStatusUseCase` | `POST /Prescription/detail/{id}/refundControlMobile` | İade Et | B | — |
| `CompleteMobileRefundUseCase` | `POST /Prescription/detail/{id}/refundMobilePharmacy` | İade Et | B | ✔ |

Not: İadede okutulan karekodlar şimdilik backend'e gönderilmiyor, yalnızca doğrulanıp loglanıyor.

## 6. Donanım etkileşimi
Master: çekmece (kendi göz / iade çekmecesi), avadanlık + Al-Ver, barkod okuyucu, fiş, kamera. Mobil: yok.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Liste içinde bir kalem kontrolde hatalı | Hiçbir kalem başlamaz, diğerlerinin "başarılı" durumu düşer |
| Çekmecesi çözülemeyen kalem | Kuyruk başlatılmaz, kalemler döner |
| Bir hedefte kısmi başarı sonrası tekrar | Kaydı başarılı kalem ikinci kez iade edilmez |
| Çok kabinde iade kutusu | İade kutusu olan **ilk** kabin seçiliyor (TODO) |

## 8. Gereksinimler
#### SWREQ-CLI-REFUND-001: İade miktarı sınırı
- **İfade:** Sistem, iade miktarını kalemin uygulanmış dozuyla sınırlamalıdır.
- **Varyant:** Ortak · **Risk:** HAZ-A4 · **Doğrulama:** T · **Eski kimlik:** SWREQ-REFUND-*, SWREQ-CORE-MREFUND-*

#### SWREQ-CLI-REFUND-002: Donanımsız iade
- **İfade:** Sistem, eczaneye ve iade kutusuna iade tiplerini çekmece açmadan, kalem kartındaki eylemle kontrol + kayıt olarak tek adımda yürütmeli ve başarıda ilacın eczacıya teslim edilmesi talimatını göstermelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-REFUND-003: Bütün liste kontrolü
- **İfade:** Sistem, donanımlı iadede seçili tüm kalemleri kontrol etmeli; herhangi bir kalem hatalıysa listeyi hiç başlatmamalı ve hatalı kalemi işaretlemelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-REFUND-004: İadede karekod
- **İfade:** Sistem, alımda karekodu okutulmuş bir kalemin donanımlı iadesinde, çekmece açmadan önce karekod okutulmasını zorunlu tutmalı ve okutulan her kodun o kalemin alımında okutulmuş olduğunu doğrulamalıdır. İptal edilirse hiçbir çekmece açılmamalı, seçim korunmalıdır.
- **Varyant:** Master · **Kaynak:** Eylül 2026 gereksinimi · **Risk:** HAZ-A9 · **Parametre:** `feature.refund.qrMandatory` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MREFUND-QR-*

#### SWREQ-CLI-REFUND-005: İade tipine göre hedef
- **İfade:** Sistem, Yerine İade'de ilacın kendi gözünü, Çekmeceye İade'de iade çekmecesini (kübik çekmecenin son sütunu) açmalı; iade çekmecesinin normal gözlerini iade için asla seçmemelidir.
- **Varyant:** Master · **Parametre:** `feature.cabin.returnDrawer` · **Doğrulama:** T

#### SWREQ-CLI-REFUND-006: Kalem bazında kayıt
- **İfade:** Sistem, bir hedefteki her iade kalemini kendi miktarıyla ayrı kaydetmeli, kaydı başarılı kalemi ikinci kez göndermemeli ve iadeyi fiziksel kapanışla da tamamlamalıdır.
- **Varyant:** Master · **Risk:** HAZ-014 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MREFUND-EXEC-001

#### SWREQ-CLI-REFUND-010: Mobil iade
- **İfade:** Sistem, mobil iadeyi donanımsız olarak kontrol + eczaneye iade kaydı şeklinde yürütmelidir.
- **Varyant:** Mobil · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-REFUND-U-001 | U | 001 | Uygulanan 2, girilen 3 → 2'ye kırpılır |
| TC-CLI-REFUND-U-002 | U | 003 | 3 kalemden 1'i check hata → execution başlamaz |
| TC-CLI-REFUND-U-003 | U | 004 | Alımda okutulmamış kod → `submitRefundQrCodes` hata, dialog açık |
| TC-CLI-REFUND-U-004 | U | 004 | Karekod dialogu iptal → `cancelRefundStart`, çekmece açılmaz, seçim korunur |
| TC-CLI-REFUND-U-005 | U | 005 | `toDrawer` kalemi → hedef atama iade sütunundaki göz |
| TC-CLI-REFUND-U-006 | U | 006 | Hedefte 2 kalem, 2. kayıt hata → tekrar → yalnızca 2. gönderilir |
| TC-CLI-REFUND-U-007 | U | 010 | Mobil check hata → Error, kayıt çağrılmaz |
| TC-CLI-REFUND-W-001 | W | 002 | `toPharmacy` kartı → "İade Et" butonu, checkbox yok |
| TC-CLI-REFUND-W-002 | W | — | `nonRefundable` → kart pasif, rozet "İade Edilemez" |
| TC-CLI-REFUND-I-001 | I | 002–006 | Karışık tipler: 1 eczane (direkt), 2 donanımlı (biri karekodlu) |
| TC-CLI-REFUND-I-002 | I | 010 | Mobil iade |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.refund.qrMandatory` | Başlatmadan önce karekod dialogları |
| `feature.cabin.returnDrawer` | Çekmeceye İade tipinin donanımlı yürütmesi |
| `feature.cabin.serum.takeGive` | Avadanlıktaki iadede Al-Ver |
| `feature.printer.receipt` | Fiş |

Aday: kurumun hangi iade tiplerini kullandığı (`param.refund.allowedTypes`). Bugün tip, ilaç tanımından geliyor.

## 11. Tasarım notları (Claude Design)
- Kalem kartında iade tipi rozeti renkli ve belirgin; tip, kartın eylemini (İade Et vs onay kutusu) belirler.
- Donanımsız ve donanımlı kalemler aynı listede; kullanıcı farkı ilk bakışta anlamalı (ör. bölümlere ayırma).
- Karekod dialogları sırayla açılıyor; "n/N kalem" ilerlemesi gösterilmeli.

## 12. Açık konular
- Çok kabinli istasyonda iade kutusu kabini seçimi kuralı netleşmedi.
- İade karekodlarının backend'e gönderimi.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
