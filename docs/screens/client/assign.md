# SCR-CLI-ASSIGN-MST / SCR-CLI-ASSIGN-MOB — İlaç Atama / Yatak Atama

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-ASSIGN-MST` (İlaç Atama), `SCR-CLI-ASSIGN-MOB` (Yatak Atama) |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-assignment` |
| **Kod** | `features/assignment/drug_assignment/`, `features/assignment/bed_assignment/` |
| **Durum yönetimi** | Riverpod Notifier |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
- **Master:** Gözlere (kübik, birim doz, serum avadanlığı/gözü, Açık Raf) ilaç atanması ve min / kritik / maks stok seviyelerinin tanımlanması. Diğer tüm master işlemleri bu atamalar üzerinden çalışır.
- **Mobil:** Mobil kabin gözlerine servis → oda → yatak ataması. Mobil işlemler hastayı bu atamadan çözer.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-assignment`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| `StationCabinsContext` (master) | İstasyon geneli, kabin şeridi + kabin filtresi |
| `CabinVisualizerData` (mobil) | Çekmece/göz ızgarası |
| Miktar kuralı | 0 < min ≤ kritik ≤ maks |

## 4. Akış ve ekran durumları
### Master
1. Göz seçili değil: sağda **MEVCUT ATAMALAR** tablosu (kabin filtresi, arama, "Düzenle").
2. Göze / serum avadanlığına dokunma (boş ya da dolu) → düzenleme paneli. Aynı göze tekrar dokunma → tabloya dönüş. Kabin değişince düzenleme iptal.
3. İlaç seçimi iki sekmeli: **Muadil** / **Tüm İlaçlar** (sayfalı arama, ileri/geri). Kabinde başka gözde zaten atanmış ilaçta "KABİNDE VAR" rozeti.
4. Min / kritik / maks girişi; geçersizse neden gösterilir. "Kaydet" / "Vazgeç".
5. Açık Raf: aynı rafta birden çok ilaç; mevcut atama düzenlenir ya da rafa yeni ilaç eklenir.

### Mobil
1. Çekmece → göz seçimi.
2. Servis → oda → yatak seçimi → "Kaydet". Atanmış gözde "Atamayı kaldır".
3. Başarı mesajı kaydetme ya da kaldırmaya göre değişir.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant |
|---|---|---|---|
| `GetMedicineAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabin/{cabinId}` (kabin başına, paralel) | Açılış | M |
| `GetDrugsUseCase` / `GetMedicinesUseCase` | `GET /Material` (sayfalı) / `GET /Material/all` | Tüm İlaçlar sekmesi | M |
| `GetEquivalentMedicinesUseCase` | `GET /Material/equivalentMaterials/{medicineId}` | Muadil sekmesi | M |
| `CreateMedicineAssignmentUseCase` | `POST /CabinDrawrQuantity` | Yeni atama | M |
| `UpdateMedicineAssignmentUseCase` | `PUT /CabinDrawrQuantity/{id}` | Atama güncelleme | M |
| `DeleteMedicineAssignmentUseCase` | `DELETE /CabinDrawrQuantity/{assignmentId}`, `…/cabinDrawr/{id}`, `…/cabinDrawrDetail/{id}` | Atama silme | M |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | B |
| `GetStationUseCase` / `GetServiceUseCase` / `GetCabinUseCase` | `GET /Station/{id}`, `GET /Service/{id}`, `GET /Cabin/{id}` | Servis/oda/yatak listeleri | B |
| `CreateBedAssignmentUseCase` / `UpdateBedAssignmentUseCase` / `DeleteBedAssignmentUseCase` | `POST /CabinMobileDrawrQuantity`, `PUT /CabinMobileDrawrQuantity/{id}`, `DELETE /CabinMobileDrawrQuantity/{id}` | Kaydet / kaldır | B |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Miktar kuralı ihlali | Kaydet pasif, neden gösterilir |
| Serum tek gözlü avadanlıkta göz kaydı yok | Avadanlığın kendi kimliğine yapılmış atama hedeflenir (yeni atama gibi açılmaz) |

## 8. Gereksinimler
#### SWREQ-CLI-ASSIGN-001: Miktar kuralı
- **İfade:** Sistem, ilaç atamasında 0 < min ≤ kritik ≤ maks kuralını sağlamayan girişin kaydedilmesine izin vermemeli ve ihlalin nedenini göstermelidir. Ölçü birimli ilaçta miktarlar adet olarak girilmeli, "n Adet × doz" olarak gösterilmelidir.
- **Varyant:** Master · **Kaynak:** #301 · **Risk:** HAZ-A4 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-ASSIGNMENT-UC-*, SWREQ-DATA-ASSIGNMENT-*

#### SWREQ-CLI-ASSIGN-002: Serum hedefleri
- **İfade:** Sistem, serum rafında atamayı avadanlığın gözüne yapmalı; Açık Raf'ta aynı rafa birden çok ilaç atanmasına ve mevcut atamanın ayrı düzenlenmesine izin vermelidir.
- **Varyant:** Master · **Kaynak:** #309 · **Parametre:** `feature.cabin.serum`, `feature.cabin.serum.openShelf` · **Doğrulama:** T (mevcut: `multi_medicine_tray_test.dart`, `open_shelf_test.dart`, `tray_compartments_test.dart`)

#### SWREQ-CLI-ASSIGN-003: Kabinde var uyarısı
- **İfade:** Sistem, seçilen ilaç aynı kabinde başka bir göze zaten atanmışsa bunu belirtmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-ASSIGN-004: Kabin değişiminde düzenleme iptali
- **İfade:** Sistem, düzenleme sürerken görüntülenen kabin değişirse düzenlemeyi kaydetmeden iptal etmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-ASSIGN-010: Yatak ataması
- **İfade:** Sistem, mobil kabin gözüne servis, oda ve yatak seçilerek atama yapılmasına ve mevcut atamanın kaldırılmasına izin vermelidir.
- **Varyant:** Mobil · **Risk:** HAZ-A1 · **Doğrulama:** T (mevcut: `cabin_bed_assignments_test.dart`) · **Eski kimlik:** SWREQ-UI-CAB-006

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-ASSIGN-U-001 | U | 001 | min 5, kritik 3, maks 10 → `canSave=false`, hata kritik<min |
| TC-CLI-ASSIGN-U-002 | U | 002 | Açık Raf, var olan 2 atama → `onSerumTrayTap(existing: null)` → yeni atama hedefi |
| TC-CLI-ASSIGN-U-003 | U | 004 | Düzenleme açık → `viewCabin(B)` → Idle |
| TC-CLI-ASSIGN-U-004 | U | 010 | Göz seç, yatak seç → kaydet → `POST /CabinMobileDrawrQuantity` |
| TC-CLI-ASSIGN-W-001 | W | 003 | Kabinde atanmış ilaç → "KABİNDE VAR" rozeti |
| TC-CLI-ASSIGN-W-002 | W | 001 | Geçersiz miktar → Kaydet pasif, hata metni |
| TC-CLI-ASSIGN-I-001 | I | 001–003 | Kübik göze ata → dolum ekranında görünür |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.cabin.serum`, `feature.cabin.serum.openShelf` | Serum avadanlık ve Açık Raf atama yolları |
| `feature.cabin.mobile` | Yatak atama varyantı |

## 11. Tasarım notları (Claude Design)
- Master: sol yerleşim + sağda tablo ↔ düzenleme paneli geçişi. Düzenleme panelinde ilaç seçimi sekmeli, sayfalı (sabit sayfa numarası, sonsuz kaydırma değil).
- Mobil: üç adımlı seçim (servis → oda → yatak) tek panelde.

## 12. Açık konular
- Mobilde servis/oda/yatak verisinin kaynağı (istasyon servisleri) aktif servis seçimiyle tutarlı olmalı (Madde 72/75).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
