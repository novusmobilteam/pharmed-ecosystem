# SCR-CLI-INTAKE-MOB — İlaç Alım (Mobil)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-INTAKE-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-intake` |
| **Varyant** | Mobil (master: [`intake-mst.md`](intake-mst.md)) |
| **Kod** | `features/intake/mobile_intake/` (`MobileIntakeNotifier`, `mobile_intake_dialog`, `mobile_intake_panel`) |
| **Durum yönetimi** | Riverpod Notifier (ADR 0001'e göre taşınacak) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak mobil akış: [`cabop.md`](cabop.md) §4.4.

## 1. Amaç
Hemşirenin hastaya atanmış gözden, o hastanın order'lı ilaçlarını almasını sağlar. Alınan ilaçlar kapanış taramasında RFID ile doğrulanır.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-intake`. Sunucu kontrolü (check) alım yetkisini ve order durumunu doğrular. Mobil alımda şahit, karekod ve muadil yoktur.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| `CabinVisualizerData` (istasyonun ilk kabini) | Mobil kabin yerleşimi |
| Tarih ön ayarı, hareket durumu filtresi | Reçete kalemleri |

## 4. Akış ve ekran durumları
1. Hasta listesi ya da çekmece → göz seçimi. Gözde hasta yoksa "hasta atanmamış" durumu.
2. Reçete kalemleri: ilaç, doz, etiket sayısı / "RFID yok". Seçim → "Alıma başla".
3. **Sunucu kontrolü** (`checkCollectMobile`). Başarısızsa çekmece açılmaz, hata gösterilir.
4. İşlem dialogu: açılış öncesi tarama → çekmece açık → kapanış taraması.
5. Beklenen: seçili RFID'li ilaçların etiketleri **kabinden çıkmış**. Kalem durumları: Alındı / Kabinde. Sayaçlar: Alınan, Kabinde Okunan, İzinsiz Alım.
6. Anomali:
   - **Alınmayan ilaç** (seçili ama alınmadı): engellemez, kayda girmez, eksik stok bildirimi **gönderilmez**.
   - **İzinsiz alım** (seçilmemiş herhangi bir ilaç alındı, aynı hastanınki dahil): **engeller**.
   - Kabine ilaç konması: **engeller**.
7. Kayıt (`collectMobile`), ardından bildirimler. Manuel **"Eksik Stok Bildir"** butonu.
8. Başarı: "Alım işlemi başarıyla tamamlandı."

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | — |
| `GetPatientPrescriptionHistoryUseCase` | `GET /Prescription/prescriptionByPatientId/{patientId}` | Göz/hasta seçimi, filtre | — |
| `CheckMobileIntakeUseCase` | `POST /Prescription/detail/checkCollectMobile` | "Alıma başla" (çekmece açılmadan) | — |
| `GetCabinExpectedEpcsUseCase` | `GET /CabinDrawrStockRfidTag/{cabinId}` | İşlem başı | — |
| `GetPrescriptionItemByRfidTagUseCase` | `GET /Prescription/detail/byRfidTag/{epc}` | Yabancı/izinsiz etiket çözümü | — |
| `CompleteMobileIntakeUseCase` | `POST /Prescription/detail/collectMobile` | Kapanış taraması sonrası | ✔ |
| `ReportMissingStockUseCase` / `ReportExcessStockUseCase` | bkz. [`cabop.md`](cabop.md) §5 | Kayıttan sonra / manuel | ✔ |

## 6. Donanım etkileşimi
Mobil çekmece + RFID okuyucu.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Check başarısız | Çekmece açılmaz, hata mesajı; seçim korunur |
| Kayıt hatası | Dialog açık kalır, hata + "Tekrar Dene"; "Tekrar deneyebilir ya da yerleştirdiğiniz ilaçları alarak işleminizi sonlandırabilirsiniz." |
| Engelleyen anomali, kullanıcı uzaklaştı | 10 sn sonra otomatik tamamlama + tutarsızlık bildirimi |

## 8. Gereksinimler
#### SWREQ-CLI-INTAKE-050: Mobil alım öncesi kontrol
- **İfade:** Sistem, mobil alımda çekmeceyi açmadan önce seçili kalemleri sunucuda kontrol etmeli; kontrol başarısızsa çekmeceyi açmamalıdır.
- **Varyant:** Mobil · **Risk:** HAZ-A1 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-INTAKE-*

#### SWREQ-CLI-INTAKE-051: Alındı doğrulaması
- **İfade:** Sistem, kapanış taramasında açılış öncesi taramada bulunup artık okunmayan seçili etiketleri "alındı" saymalı ve kayda yalnızca bunları dahil etmelidir.
- **Varyant:** Mobil · **Risk:** HAZ-A2, HAZ-A4 · **Doğrulama:** T, S

#### SWREQ-CLI-INTAKE-052: İzinsiz alım
- **İfade:** Sistem, seçilmemiş bir ilacın (aynı hastanınki dahil) kabinden alınmasını engelleyen anomali olarak ele almalı, başka hastanın ilacıysa bunu ilaç ve hasta adıyla göstermelidir.
- **Varyant:** Mobil · **Kaynak:** #467 · **Risk:** HAZ-A1 · **Doğrulama:** T, S

#### SWREQ-CLI-INTAKE-053: Alınmayan ilaç
- **İfade:** Sistem, seçili olup alınmayan ilacı engellemeyen anomali olarak göstermeli, kayda dahil etmemeli ve bunun için eksik stok bildirimi göndermemelidir.
- **Varyant:** Mobil · **Kaynak:** 6 Aralık 2026 kararı · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-054: Manuel eksik stok
- **İfade:** Sistem, kullanıcının mobil alım sırasında bulamadığı ilaç için elle eksik stok bildirmesine izin vermelidir.
- **Varyant:** Mobil · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-INTAKE-U-050 | U | 050 | Check hata → `startIntake` → çekmece açma çağrılmaz, Error state |
| TC-CLI-INTAKE-U-051 | U | 051 | 2 seçili etiketten 1'i okunmuyor → kayıtta 1 kalem |
| TC-CLI-INTAKE-U-052 | U | 052 | Seçilmemiş aynı hasta etiketi okunmuyor → `unplannedRemoval`, `blocksCompletion=true` |
| TC-CLI-INTAKE-U-053 | U | 053 | Seçili etiket hâlâ okunuyor → `notRemoved`, bildirim yok |
| TC-CLI-INTAKE-W-050 | W | 052 | Engelleyen anomali → "Çekmeceyi Açıp Düzelt" + geri sayım, "Bu Haliyle Tamamla" yok |
| TC-CLI-INTAKE-W-051 | W | 051 | RFID'siz kalem → "RFID yok" rozeti, sayaçlara katılmaz |
| TC-CLI-INTAKE-I-050 | I | 050–053 | Seç → check → al → bir izinsiz alım → düzelt → tamamla |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.cabin.mobile` | Ekranın varlığı |
| `param.mobile.anomalyAutoCompleteSeconds` | Geri sayım süresi |

## 11. Tasarım notları (Claude Design)
- Master alımdaki hasta paneli ile mobil hasta listesi aynı kart görünümünü kullanmalı.
- Dialogda "Alınan 2/3" ana bilgi; izinsiz alım bandı kırmızı ve ilaç + hasta adıyla.

## 12. Açık konular
- Aynı hastanın seçilmemiş ilacının alınması şimdilik engelleniyor; saha deneyimine göre gözden geçirilecek (#467).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
