# SCR-CLI-FAULT-MST / SCR-CLI-FAULT-MOB — Çekmece Arıza / Bakım

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-FAULT-MST`, `SCR-CLI-FAULT-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drawer-malfunction` |
| **Kod** | `features/fault/master_fault/`, `features/fault/mobile_fault/`, `features/fault/fault_panel.dart` |
| **Durum yönetimi** | Riverpod Notifier |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Bir gözün (master) veya çekmecenin (mobil) arızalı ya da bakımda olarak işaretlenmesi ve kaydın kapatılması. Arızalı/bakımdaki birimde hiçbir kabin işlemi yapılamaz.

## 2. Kullanıcı ve yetki
Menü: rol → `drawer-malfunction`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| `StationCabinsContext` (master) / `CabinVisualizerData` (mobil) | Kabin yerleşimi |
| Kayıt tipi: ARIZA / BAKIM | Hangi uç çağrılır |

## 4. Akış ve ekran durumları
### Master
1. Sol: kabin şeridi + iç yerleşim (göz seçimi). Sağ: göz seçili değilse "Arıza bildirmek için orta panelden bir göz seçin" + **ARIZALI / BAKIMDAKİ GÖZLER** listesi (listedeki kayda dokununca göz seçilir).
2. Göz seçili: ATANMIŞ İLAÇ (min/kritik/maks/stok; atama yoksa "Bu göze ilaç atanmamış"), KAYIT TİPİ (ARIZA/BAKIM), AÇIKLAMA, GEÇMİŞ (Aktif / Arıza / Bakım / Tamamlandı).
3. Aktif kayıt yoksa "Kayıt Oluştur"; aktif kayıt varsa uyarı bandı ("Bu gözde aktif bir … kaydı bulunmaktadır. Onayladığınızda bu kayıt sonlandırılacaktır.") + "Kaydı Sonlandır".
4. Başarı: "Arıza kaydı oluşturuldu." / "Arıza kaydı kapatıldı."

### Mobil
Çekmece seçimi → durum (Arıza/Bakım/Normal) → açıklama → gönder.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant |
|---|---|---|---|
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Atanmış ilaç bilgisi | M |
| `GetMasterCabinFaultRecordsUseCase` | `GET /DrawrMaintenanceMalfunction/cabin/{cabinId}` | Açılış, kayıt sonrası | M |
| `CreateMasterCabinFaultRecordUseCase` | `PUT /DrawrMaintenanceMalfunction/faulty/{cellId}` / `…/maintenance/{cellId}` | Kayıt Oluştur | M |
| `ClearMasterCabinFaultRecordUseCase` | `PUT /DrawrMaintenanceMalfunction/notFaulty/{cellId}` / `…/notMaintenance/{cellId}` | Kaydı Sonlandır | M |
| `GetMobileCabinFaultRecordsUseCase` | `GET /MobileDrawrMaintenanceMalfunction/cabin/{cabinId}` | Açılış | B |
| `CreateMobileCabinFaultRecordUseCase` / `ClearMobileCabinFaultRecordUseCase` | `PUT /MobileDrawrMaintenanceMalfunction/{faulty|maintenance|notFaulty|notMaintenance}/{slotId}` | Gönder | B |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Servis hatası: snackbar, form korunur.

## 8. Gereksinimler
#### SWREQ-CLI-FAULT-001: Arıza/bakım kaydı
- **İfade:** Sistem, seçili göz (master) veya çekmece (mobil) için açıklamalı arıza ya da bakım kaydı oluşturulmasına ve aktif kaydın sonlandırılmasına izin vermelidir.
- **Varyant:** Ortak · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-FAULT-001

#### SWREQ-CLI-FAULT-002: Aktif kayıt uyarısı
- **İfade:** Sistem, aktif kaydı olan bir göz seçildiğinde, onaylandığında kaydın sonlandırılacağını açıkça belirtmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-FAULT-003: Arızalı birimde işlem yasağı
- **İfade:** Sistem, arızalı veya bakımdaki göz/çekmecede hiçbir kabin işlemine (seçim ve kuyruk dahil) izin vermemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A6 · **Doğrulama:** T, I

#### SWREQ-CLI-FAULT-004: Arızalı gözler listesi ve geçmiş
- **İfade:** Sistem, kabindeki arızalı/bakımdaki gözlerin listesini ve seçili gözün kayıt geçmişini göstermelidir.
- **Varyant:** Master · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-FAULT-U-001 | U | 001 | Göz seçili, tip BAKIM → submit → `…/maintenance/{cellId}` |
| TC-CLI-FAULT-U-002 | U | 001 | Aktif arıza kaydı → submit → `…/notFaulty/{cellId}` |
| TC-CLI-FAULT-U-003 | U | 003 | Arızalı göz → dolum seçimine eklenemez |
| TC-CLI-FAULT-W-001 | W | 002 | Aktif kayıtlı göz → uyarı bandı + "Kaydı Sonlandır" |
| TC-CLI-FAULT-W-002 | W | 004 | Göz seçili değil → arızalı gözler listesi |
| TC-CLI-FAULT-I-001 | I | 001, 003 | Göz arızaya al → dolum ekranında seçilemediğini doğrula → kaydı kapat |

## 10. Parametrelenebilir özellikler
Yok (temel güvenlik işlevi, her kurumda açık).

## 11. Tasarım notları (Claude Design)
- Arızalı göz tüm kabin görsellerinde aynı görsel dille (kırmızı/çizgili) gösterilmeli; işlem ekranlarında da.
- Geçmiş zaman çizelgesi biçiminde.

## 12. Açık konular
- SWREQ-CLI-FAULT-003'ün tüm işlem ekranlarında uygulandığı kod incelemesiyle doğrulanmalı (`CabinWorkingStatus.faulty`).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
