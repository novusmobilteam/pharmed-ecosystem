# SCR-CLI-UNLOAD-MST / SCR-CLI-UNLOAD-MOB — İlaç Boşaltma

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-UNLOAD-MST`, `SCR-CLI-UNLOAD-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-unload` |
| **Kod** | `features/unload/master_unload/`, `features/unload/mobile_unload/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md).

## 1. Amaç
- **Master:** Gözdeki ilacın kabinden çıkarılması (eczaneye iade, atama değişikliği vb.). Seçim ekranından atama kaldırma ve ilaç değiştirme de yapılır.
- **Mobil:** Hastanın gözündeki ilaçların çıkarılması (taburcu, order iptali vb.). Çıkarıldığı RFID ile doğrulanır.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-unload`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Ölçü birimli ilaç, açık şişe | Boşaltma adet olarak girilir, ilk düşülen açık şişedir; açık şişe varsa onay istenir (#301) |

## 4. Akış ve ekran durumları
### Master
1. Seçim: yalnızca **stoğu olan** gözler seçilebilir. Seçili göz stok sıfıra düşse bile kaldırılabilir.
2. Seçim ekranında ek eylemler: **atamayı kaldır** (serumda Açık Raf'ta atama kimliğiyle, diğerlerinde göz/avadanlık kimliğiyle), **ilacı değiştir** ("Muadil İlaç Seç" / "Tüm İlaç Listesi"). İstek sürerken ilgili satır kilitli.
3. "Boşaltmayı Başlat" → yürütme: sayım + boşaltma miktarı (kayıtlı miktarı aşamaz). Açık şişe onayı.
4. Bitiş: liste yenilenir.

### Mobil
1. Hasta → reçete kalemleri → seçim → "Boşaltmayı Başlat" (kontrol yok).
2. Beklenen: seçili RFID'li ilaçlar kapanış taramasında **kabinden çıkmış**. Kalem durumları: Boşaltıldı / Kabinde; "Boşaltılan n/N".
3. İşlem dışı çıkarma veya koyma **engeller**.
4. Kayıt: yalnızca reçete kalemi kimlikleri gönderilir.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant | Idempotent |
|---|---|---|---|---|
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Açılış, sonrası | M | — |
| `DeleteMedicineAssignmentUseCase` | `DELETE /CabinDrawrQuantity/{assignmentId}`, `/cabinDrawr/{id}`, `/cabinDrawrDetail/{cabinDrawerDetailId}` | Atamayı kaldır | M | — |
| `GetEquivalentMedicinesUseCase` / `GetMedicinesUseCase` | `GET /Material/equivalentMaterials/{medicineId}` / `GET /Material/all` | İlacı değiştir | M | — |
| `UpdateMedicineAssignmentUseCase` | `PUT /CabinDrawrQuantity/{id}` | İlacı değiştir kaydı | M | — |
| `CompleteMasterUnloadUseCase` | `POST /CabinDrawrStock/emptying` | Hedef kaydı | M | ✔ |
| Mobil seçim/uzlaştırma uçları | bkz. [`refill.md`](refill.md) §5 | — | B | — |
| `CompleteMobileUnloadUseCase` | `POST /CabinDrawrStock/emptyingMobile` | Kayıt | B | ✔ |
| Eksik/fazla stok bildirimleri | bkz. [`cabop.md`](cabop.md) §5 | Kayıttan sonra | B | ✔ |

## 6. Donanım etkileşimi
Master çekmece; mobil çekmece + RFID.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Açık Raf'ta atama silme diğer atamaları da sildi | Silme sonrası diğer atamaların durduğu doğrulanır, hata loglanır (#207/#215) |
| Stoğu 0 olan göz | Seçilemez |
| Ölçü birimli ilaç açık şişe | Onay dialogu |

## 8. Gereksinimler
#### SWREQ-CLI-UNLOAD-001: Seçilebilir gözler
- **İfade:** Sistem, master boşaltmada yalnızca stoğu olan gözlerin seçime eklenmesine izin vermeli; seçili bir gözün kaldırılmasına her zaman izin vermelidir.
- **Varyant:** Master · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MUNLOAD-001

#### SWREQ-CLI-UNLOAD-002: Atama kaldırma
- **İfade:** Sistem, seçim ekranından bir atamanın kaldırılmasına izin vermeli; Açık Raf'ta aynı avadanlıktaki diğer ilaçları etkilememek için atamayı kendi kimliğiyle silmeli ve sonrasında listeyi yeniden çekmelidir.
- **Varyant:** Master · **Kaynak:** #207, #215 · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-UNLOAD-003: İlaç değiştirme
- **İfade:** Sistem, bir atamanın ilacının muadil listesinden ya da tüm ilaç listesinden değiştirilmesine izin vermelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-UNLOAD-004: Boşaltma miktarı
- **İfade:** Sistem, boşaltma miktarını adet olarak almalı, gözdeki kayıtlı miktarı aşmasına izin vermemeli ve ölçü birimli ilaçta açık şişeyi ilk düşerek onay istemelidir ([`cabop.md`](cabop.md) SWREQ-CLI-CABOP-020/021).
- **Varyant:** Master · **Kaynak:** #301 · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-UNLOAD-010: Mobil boşaltma doğrulaması
- **İfade:** Sistem, mobil boşaltmada seçili RFID'li ilaçların kapanış taramasında kabinden çıkmış olduğunu doğrulamalı; işlem dışı çıkarma ya da koyma durumunda tamamlamayı engellemelidir.
- **Varyant:** Mobil · **Kaynak:** #467 · **Risk:** HAZ-A4 · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-CLI-UNLOAD-*

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-UNLOAD-U-001 | U | 001 | Stok 0 göz → `toggleUnit` → seçilmez |
| TC-CLI-UNLOAD-U-002 | U | 002 | Açık Raf'ta 2 atama → birini sil → `DELETE /CabinDrawrQuantity/{id}`; diğeri listede |
| TC-CLI-UNLOAD-U-003 | U | 004 | Kayıtlı 5, girilen 6 → `isValid=false` |
| TC-CLI-UNLOAD-U-004 | U | 004 | 360 ml (3,6 Adet), boşalt 3 → açık şişe 60 ml raporlanır |
| TC-CLI-UNLOAD-U-005 | U | 010 | Seçili etiket kapanışta hâlâ var → "Kabinde"; tamamla mümkün (engellemez) |
| TC-CLI-UNLOAD-W-001 | W | 002/003 | Atama satırında sil/değiştir eylemleri; istek sürerken satır kilitli |
| TC-CLI-UNLOAD-W-002 | W | 004 | Açık şişe onay dialogu |
| TC-CLI-UNLOAD-I-001 | I | 001–004 | Master boşaltma + atama kaldırma |
| TC-CLI-UNLOAD-I-002 | I | 010 | Mobil boşaltma, bir ilaç alınmadı |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.cabin.mobile` | Mobil varyant |
| `feature.cabin.serum.openShelf` | Açık Raf atama silme yolu |

## 11. Tasarım notları (Claude Design)
- Master seçim listesinde atama eylemleri (kaldır, değiştir) satır içi ikincil eylem; başlat butonuyla karışmamalı.
- Silme yıkıcı eylem: onay dialogu ve kırmızı vurgu.

## 12. Açık konular
- Mobil kalem "hâlâ kabinde" durumunun tamamlamayı engelleyip engellemeyeceği sahaya göre gözden geçirilecek (şu an engellemiyor).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
