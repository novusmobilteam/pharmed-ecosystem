# Ekran Dokümantasyonu

PharMed client ve manager uygulamalarındaki her ekranın tek kaynak dokümanı. Üç amaca hizmet eder:

1. **Mühendislik:** Ekran ne yapar, hangi parametreleri ve servisleri kullanır, hangi gereksinimleri uygular, nasıl test edilir.
2. **Uygunluk (IEC 62304, Class B):** gereksinim → kod → test izlenebilirliği, kurumlara karşı hesap verebilirlik.
3. **Tasarım:** Claude Design'a girdi olarak her ekranın akışı ve çizilmesi gereken durumları.

**İlgili dokümanlar**

| Doküman | İçerik |
|---|---|
| [`_sablon.md`](_sablon.md) | Ekran dokümanı şablonu (bölümler sabit) |
| [`../compliance/swreq-standardi.md`](../compliance/swreq-standardi.md) | SWREQ / SCR / TC kimlik şeması, kodda ve testte kullanım |
| [`../compliance/swreq-esleme.md`](../compliance/swreq-esleme.md) | Koddaki eski SWREQ öneklerinin yeni modüllere eşlemesi |
| [`../compliance/risk-kaydi.md`](../compliance/risk-kaydi.md) | HAZ / RCM kaydı (taslak) |
| [`../compliance/teknik-degerlendirme-2026-12.md`](../compliance/teknik-degerlendirme-2026-12.md) | 2 Aralık 2026 teknik değerlendirmesinin bulgu ve aksiyon izlemesi |
| [`../admin-panel/konsept.md`](../admin-panel/konsept.md) | Kurum yönetim paneli ve parametrik özellik konsepti |
| [`../admin-panel/parametre-katalogu.md`](../admin-panel/parametre-katalogu.md) | Kurum özellik/parametre anahtarları |

## Okuma kılavuzu

- Her dokümanın başında **ekran kimliği** (`SCR-…`) ve **menü rotası** vardır. Rota, backend menü ağacındaki `route` alanıdır. Ekranın kullanıcıya görünüp görünmemesi bu ağaçla (rol yetkisi) belirlenir.
- **§8 Gereksinimler** ekranın normatif kısmıdır. Kod değişikliği bir gereksinimi değiştiriyorsa doküman aynı PR'da güncellenir.
- **§10 Parametrelenebilir özellikler**, ekranın kurumdan kuruma değişebilecek kısımlarıdır. Anahtarlar parametre kataloğunda tanımlıdır.
- **§11 Tasarım notları** Claude Design içindir.
- Dokümanın doğrulandığı commit "Son doğrulama" satırında yazar. Bu commit'ten sonra ekran değiştiyse doküman eskimiş olabilir.

## Durum

| Parti | Kapsam | Durum |
|---|---|---|
| 1 | Standart, şablon, envanter, admin panel konsepti | ✔ (#485) |
| 2 | Client kabin işlem ekranları (master + mobil) | ✔ (#485) |
| 3 | Client'ın diğer ekranları | ✔ (#485) |
| 4 | Manager ekranları ve raporlar | ✔ (#485) |
| 5 | Ortak altyapı (`CMN-*`): ağ/idempotency, log korelasyonu ve maskeleme, cache, oturum/token, seri port ve RFID, şahit, ölçü birimi. Teknik değerlendirmenin kontrol ölçüleri (RCM) buradaki gereksinimlerle bağlanır | ✔ (#485) — [cmn-gereksinimleri.md](../compliance/cmn-gereksinimleri.md) |

---

## Envanter — pharmed-client

Rota: `features/dashboard/presentation/view/dashboard_route_content.dart`. Master/mobil ayrımı `StationCabinsContext.deviceMode` ile yapılır.

### Kabin işlemleri (Parti 2)

| Ekran kimliği | Ekran | Rota | Master | Mobil | Kod | Doküman |
|---|---|---|---|---|---|---|
| `SCR-CLI-CABOP` | Ortak kabin işlem iskeleti (seçim düzeni, kuyruk, yürütme ekranı, durum katmanı, mobil işlem dialogu) | — | ✔ | ✔ | `widgets/cabin_shell_widgets`, `widgets/cabin_operation_execution`, `widgets/cabin_operation_dialog`, `core/mixins` | [cabop.md](client/cabop.md) |
| `SCR-CLI-ASSIGN-MST` / `-MOB` | İlaç Atama / Yatak Atama | `drug-assignment` | ✔ | ✔ | `features/assignment` | [assign.md](client/assign.md) |
| `SCR-CLI-REFILL-MST` / `-MOB` | İlaç Dolum | `drug-refill` | ✔ | ✔ | `features/refill` | [refill.md](client/refill.md) |
| `SCR-CLI-RFLIST-MST` | Dolum Listesi | `drug-refill-list` | ✔ | — | `features/refill_list` | [rflist-mst.md](client/rflist-mst.md) |
| `SCR-CLI-CENSUS-MST` / `-MOB` | İlaç Sayım | `drug-census` | ✔ | ✔ | `features/census` | [census.md](client/census.md) |
| `SCR-CLI-UNLOAD-MST` / `-MOB` | İlaç Boşaltma | `drug-unload` | ✔ | ✔ | `features/unload` | [unload.md](client/unload.md) |
| `SCR-CLI-INTAKE-MST` / `-MOB` | İlaç Alım | `drug-intake` | ✔ | ✔ | `features/intake` | [intake-mst.md](client/intake-mst.md) · [mobil](client/intake-mob.md) |
| `SCR-CLI-REFUND-MST` / `-MOB` | İlaç İade | `drug-return` | ✔ | ✔ | `features/refund` | [refund.md](client/refund.md) |
| `SCR-CLI-WASTE-MST` / `-MOB` | Fire / İmha (alınmış ilaç) | `drug-waste` | ✔ | ✔ | `features/waste` | [waste.md](client/waste.md) |
| `SCR-CLI-DESTR-MST` | İlaç İmha (kabin stoğu) | `drug-destruction` | ✔ | — | `features/destruction` | [destr-mst.md](client/destr-mst.md) |
| `SCR-CLI-RBOX-MST` | İade Kutusu / Çekmecesi Boşaltma | `return-box-unload` | ✔ | — | `features/unload_drawer` | [rbox-mst.md](client/rbox-mst.md) |
| `SCR-CLI-FAULT-MST` / `-MOB` | Çekmece Arıza | `drawer-malfunction` | ✔ | ✔ | `features/fault` | [fault.md](client/fault.md) |
| `SCR-CLI-STOCK-MST` / `-MOB` | Kabin Stok | `cabin-stock` | ✔ | ✔ | `features/cabin_stock` | [stock.md](client/stock.md) |
| `SCR-CLI-EXCESS-MOB` | Kabin Tutarsızlıkları (dialog) | Dashboard uyarısı | — | ✔ | `features/excess_stock` | [excess-mob.md](client/excess-mob.md) |

### Diğer ekranlar (Parti 3)

| Ekran kimliği | Ekran | Rota / giriş | Kod | Doküman |
|---|---|---|---|---|
| `SCR-CLI-AUTH` | Giriş, oturum zaman aşımı | Uygulama açılışı | `features/auth` | [auth.md](client/auth.md) |
| `SCR-CLI-AUTH-PWD` | Şifre değiştir | Kullanıcı menüsü | `features/change_password` | [auth.md](client/auth.md) |
| `SCR-CLI-FP` | Parmak izi ile giriş / parmak izi kaydı | Giriş ekranı / kullanıcı menüsü | `features/fingerprint_login`, `features/fingerprint_enrollment` | [auth.md](client/auth.md) |
| `SCR-CLI-FP-TEST` | Parmak izi okuyucu testi | Geliştirici | `features/fingerprint_test` | [auth.md](client/auth.md) |
| `SCR-CLI-SETUP` | Kurulum sihirbazı (istasyon seçimi, kabin tarama, geri yükleme) | İlk açılış | `features/setup_wizard` | [setup.md](client/setup.md) |
| `SCR-CLI-SVC` | Servis seçimi | Girişten sonra (çok servisli istasyon) | `features/service_selection` | [svc.md](client/svc.md) |
| `SCR-CLI-DASH` | Ana ekran (kabin durumu, telemetri, uyarılar, aktif servis) | `dashboard` | `features/dashboard` | [dash.md](client/dash.md) |
| `SCR-CLI-SETTINGS` | Ayarlar | Kullanıcı menüsü | `features/settings` | [settings.md](client/settings.md) |
| `SCR-CLI-PRN` | Yazıcı ayarları | Ayarlar | `features/printer_settings` | [settings.md](client/settings.md) |
| `SCR-CLI-CABDES` | Kabin Dizayn (+ kamera kurulumu) | `cabin-design` | `features/cabin_design` | [cabdes.md](client/cabdes.md) |
| `SCR-CLI-RX` | İstem İnceleme | `patient-request-review` | `features/prescription` | [patient.md](client/patient.md) |
| `SCR-CLI-RX-UNAPPL` | Uygulanmamış Reçeteler | `unapplied-prescriptions` | `features/unapplied_prescription` | [patient.md](client/patient.md) |
| `SCR-CLI-PATIENT` | Hastalarım | `my-patients` | `features/my_patients` | [patient.md](client/patient.md) |
| `SCR-CLI-URGENT` | Acil Hasta Sonlandır | `emergency-patient-end` | `features/urgent_patient` | [urgent.md](client/urgent.md) |
| `SCR-CLI-REDIR` | Yönlendirilmiş Order'lar | `directed-orders` | `features/redirected_orders` | [redir.md](client/redir.md) |
| `SCR-CLI-JOBS` | Günlük İş Listesi | `daily-job-list` | `features/job_list` | [patient.md](client/patient.md) |
| `SCR-CLI-EXPIRY` | Miadı Yaklaşan Malzemeler | `expiring-materials` | `features/expiring_items` | [info.md](client/info.md) |
| `SCR-CLI-QR` | Okutulmayan Karekodlar | `unscanned-barcodes` | `features/unscanned_barcodes` | [info.md](client/info.md) |
| `SCR-CLI-INV` | İstasyon Envanteri | `station-inventory` | `features/inventory` | [info.md](client/info.md) |
| `SCR-CLI-ACTIVITY` | İlaç Hareketleri | `drug-activity` | `features/drug_activity` | [info.md](client/info.md) |
| `SCR-CLI-MOVE` | Stok Hareketleri | `stock-movements` | `features/stock_movement` | [info.md](client/info.md) |

---

## Envanter — pharmed-manager

Rota: `features/home/view/home_screen.dart` (`_HomeContent._buildContent`).

### Ana ekranlar (Parti 4)

| Ekran kimliği | Ekran | Rota | Kod | Doküman |
|---|---|---|---|---|
| `SCR-MGR-AUTH` | Giriş (modal), oturum süresi doldu, şifre değiştir | — | `features/auth`, `features/change_password` | [auth-settings.md](manager/auth-settings.md) |
| `SCR-MGR-DASH` | Ana ekran | `dashboard` | `features/dashboard` | [dash.md](manager/dash.md) |
| `SCR-MGR-SETTINGS` | Genel / görünüm ayarları, sistem parametreleri | Üst çubuk | `features/settings` | [auth-settings.md](manager/auth-settings.md) |
| `SCR-MGR-STATION` | İstasyon kurulumu (şube, servis, depo, istasyon) | `station` | `features/station_setup` | [station.md](manager/station.md) |
| `SCR-MGR-FIRM` | Firmalar | `firm` | `features/firm` | [med.md](manager/med.md) |
| `SCR-MGR-MED` | İlaç / tıbbi sarf (+ etken madde, form, sınıf, tip, birim, malzeme tipi dialogları) | `drug` | `features/medicine` (+ `active_ingredient`, `dosage_form`, `drug_class`, `drug_type`, `unit`, `material_type`) | [med.md](manager/med.md) |
| `SCR-MGR-WARN` | Uyarılar | `warning` | `features/warning` | [med.md](manager/med.md) |
| `SCR-MGR-HOSP` | Hasta Kayıt / Yatış | `patientRegistration` | `features/hospitalization` | [hosp-rx.md](manager/hosp-rx.md) |
| `SCR-MGR-RX` | Reçete | `prescription` | `features/prescription` | [hosp-rx.md](manager/hosp-rx.md) |
| `SCR-MGR-UNAPPL` | Uygulanmamış Reçeteler | `unappliedPrescriptions` | `features/unapplied_prescriptions` | [hosp-rx.md](manager/hosp-rx.md) |
| `SCR-MGR-REFUND` | Eczane İadesi | `refund` | `features/refund` | [stock.md](manager/stock.md) |
| `SCR-MGR-REFUND-DRAWER` | Çekmece İadesi | `refundDrawer` | `features/refund` | [stock.md](manager/stock.md) |
| `SCR-MGR-ROLE` | Roller | `role` | `features/role` | [users.md](manager/users.md) |
| `SCR-MGR-AUTHZ` | Yetkilendirme | `authorization` | `features/authorization` | [users.md](manager/users.md) |
| `SCR-MGR-USER` | Kullanıcılar | `user` | `features/user` | [users.md](manager/users.md) |
| `SCR-MGR-INCONS` | Tutarsızlıklar | `inconsistency` | `features/inconsistency` | [stock.md](manager/stock.md) |
| `SCR-MGR-ASSIGN` | Kabin Atama | `tray` | `features/assignment` | [stock.md](manager/stock.md) |
| `SCR-MGR-TEMP` | Isı Kontrol | `heatControl` | `features/cabin_temperature` | [stock.md](manager/stock.md) |
| `SCR-MGR-STSTOCK` | İstasyon Stok Listesi | `stationStock` | `features/station_stock_list` | [stock.md](manager/stock.md) |
| `SCR-MGR-STSTOCK-DATA` | İstasyon Stok Verisi | `station-stock-data` | `features/station_stock_data` | [stock.md](manager/stock.md) |
| `SCR-MGR-RFLIST` | Dolum Listesi | `refill` | `features/refill_list` | [stock.md](manager/stock.md) |
| `SCR-MGR-QR` | Okutulmayan Karekodlar | `unReadQrCode` | `features/unscanned_barcodes` | [stock.md](manager/stock.md) |
| `SCR-MGR-MAIL` | Mail Tercihleri | `mailPreference` | `features/mail_preference` | [auth-settings.md](manager/auth-settings.md) |
| `SCR-MGR-KIT` | Kit / Kit İçeriği | **Rota yok** (doğrulandı, 10.12.2026) | `features/kit`, `features/kit_content` | [med.md](manager/med.md) |
| `SCR-MGR-REDIR` | Yönlendirilmiş Order'lar | **Rota yok** (doğrulandı, 10.12.2026) | `features/directed_orders` | [stock.md](manager/stock.md) |

### Raporlar (Parti 4)

| Ekran kimliği | Rapor | Rota | Kod (`features/reports/…`) | Doküman |
|---|---|---|---|---|
| `SCR-MGR-RPT-EXPIRED` | Miadı Dolmuş Malzemeler | `expiring-materials-report` | `expired_items` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-EXPDATE` | SKT'li Malzeme Listesi | `expiry-date-material-list` | `expiry_date_materials` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-STTRANS` | İstasyon Hareketleri | `cabin-transaction-report` | `station_transaction` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-UNORDLOAD` | Order'sız Yüklenen Malzemeler | `unordered-loaded-materials` | `unordered_loaded_materials` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-ORDNOTLOAD` | Order'lı Yüklenmeyen Malzemeler | `ordered-unloaded-materials` | `ordered_not_loaded_materials` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-ORDLOAD` | Order'lı Yüklenen Malzemeler | `ordered-loaded-materials` | `ordered_loaded_materials` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-EMPTYCELL` | İstasyon Boş Gözler | `station-empty-compartments` | `station_empty_compartments` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-INERT` | Hareketsiz Malzemeler | `inert-material` | `inert_materials` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-HOSPSTOCK` | Hastane Malzeme Listesi | `hospital-material-list` | `hospital_stocks` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-PATINV` | Hasta Envanteri | `patient-inventory-list` | `patient_inventory` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-USAGE` | Malzeme Kullanımı | `material-usage-list` | `material_usage` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-AUTHSUM` | Yetki Listesi | `authorization-list` | `auth_summary` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-AUTHDEL` | Devredilmiş Yetkiler | `list-of-delegated-authorities` | `authorization_breakdown` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-REFUND` | İade Raporu | `return-reports` | `refund_report` | [reports.md](manager/reports.md) |
| `SCR-MGR-RPT-TEMP` | İstasyon Sıcaklık Listesi | `station-temperature-list` | `cabin_temperature` | [reports.md](manager/reports.md) |

> Ekran adları menüdeki etiketlerden değil koddan alındı. Parti 4'te menü etiketleriyle eşitlenecek.

## Kapsam dışı (şimdilik)

`pharmed-hw-test` (saha donanım testi, ticari ürün olacak), `pharmed-log-panel`, `pharmed-hbys-sim` (test aracı). Aynı şablonla sonradan eklenebilir. hw-test için `HWT` uygulama kodu ayrıldı.
