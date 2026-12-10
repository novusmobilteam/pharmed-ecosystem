# Hasta Bilgi Ekranları — İstem İnceleme, Uygulanmamış Reçeteler, Günlük İş Listesi, Hastalarım

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-CLI-RX` (İstem İnceleme, `patient-request-review`), `SCR-CLI-RX-UNAPPL` (Uygulanmamış Reçeteler, `unapplied-prescriptions`), `SCR-CLI-JOBS` (Günlük İş Listesi, `daily-job-list`), `SCR-CLI-PATIENT` (Hastalarım, `my-patients`) |
| **Uygulama** | pharmed-client |
| **Kod** | `features/prescription/`, `features/unapplied_prescription/`, `features/job_list/`, `features/my_patients/`, ortak `widgets/hospitalization_panel/` |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Hemşirenin hastaları hakkında salt okunur bilgi görmesi ve sorumlu olduğu hastaları tanımlaması:
- **İstem İnceleme:** seçili hastanın tüm reçete/istem kalemleri ve hareket durumları.
- **Uygulanmamış Reçeteler:** seçili hastanın henüz alınmamış (alım bekleyen) kalemleri.
- **Günlük İş Listesi:** seçili hastanın günlük işleri.
- **Hastalarım:** kullanıcının sorumlu olduğu hastaların listesi; ekleme ve çıkarma.

## 2. Kullanıcı ve yetki
Menü: rol → ilgili rota. Hasta listesi aktif servise göre filtrelenir ([`svc.md`](svc.md) SWREQ-CLI-SVC-004).

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Kabin tipi | Hasta paneli master'da servisteki yatışlardan, mobilde kabinin yatak atamalarından gelir |
| Aktif servis | Master hasta listesi |

## 4. Akış ve ekran durumları
**Ortak düzen (RX, RX-UNAPPL, JOBS):** sol hasta paneli (2/9), sağ içerik (7/9). Hasta seçilmeden sağda boş durum ("Soldaki listeden bir hasta seçtiğinizde…"). Aynı hastaya tekrar dokunmak seçimi kaldırır. Durumlar: yükleniyor · ağ hatası · kalem yok · liste.

**Hastalarım:** sol tarafta servis hastaları (mobilde kabin hastaları), sağda "Hastalarım" listesi, arama. Hasta ekle / çıkar. Boş durum: "Henüz tanımlı hastanız bulunmamaktadır."

## 5. Servisler
| Use case | Endpoint | Ekran |
|---|---|---|
| `GetHospitalizationsByServiceUseCase` | `GET /Patient/hospitalization/service/{serviceId}` | Hasta paneli (master) |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Hasta paneli (mobil) |
| `GetPatientPrescriptionHistoryUseCase` | `GET /Prescription/prescriptionByPatientId/{patientId}` | RX; RX-UNAPPL (istemcide `purchasePending` süzülür) |
| `GetDailyJobListUseCase` | `GET /MyPatient/dailyJobList` | JOBS |
| `GetMyPatientsUseCase` | `GET /MyPatient/currentUser` | PATIENT |
| `AddPatientUseCase` | `POST /MyPatient` | PATIENT ekle |
| `RemovePatientsUseCase` | `DELETE /MyPatient/bulk` | PATIENT çıkar |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Ağ hatası: boş durum (ağ). Hızlı hasta değişiminde önceki hastanın kalemleri temizlenir.

## 8. Gereksinimler
#### SWREQ-CLI-RX-001: İstem inceleme
- **İfade:** Sistem, seçili hastanın reçete kalemlerini hareket durumlarıyla salt okunur listelemelidir.
- **Varyant:** Ortak · **Doğrulama:** T · **Eski kimlik:** SWREQ-PRES-UI-001, SWREQ-UI-RX-*

#### SWREQ-CLI-RX-002: Uygulanmamış reçeteler
- **İfade:** Sistem, seçili hastanın yalnızca alım bekleyen (henüz alınmamış) kalemlerini listelemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A1 · **Doğrulama:** T

#### SWREQ-CLI-JOBS-001: Günlük iş listesi
- **İfade:** Sistem, seçili hastanın günlük iş listesini göstermelidir.
- **Varyant:** Ortak · **Doğrulama:** T

#### SWREQ-CLI-PATIENT-001: Hastalarım
- **İfade:** Sistem, kullanıcının sorumlu olduğu hastaları listelemeli, aktif servisin (mobilde kabinin) hastalarından eklemeye ve toplu çıkarmaya izin vermelidir.
- **Varyant:** Ortak · **Kaynak:** Madde 75 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-PATIENT-*

#### SWREQ-CLI-PATIENT-002: Hasta seçim davranışı
- **İfade:** Sistem, hasta panelinde seçili hastaya tekrar dokunulduğunda seçimi kaldırmalı ve sağ paneli boş duruma döndürmelidir; hasta değiştiğinde önceki hastanın verisini göstermemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A1 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-RX-U-001 | U | RX-002 | 3 kalem (1 alım bekliyor) → listede 1 |
| TC-CLI-PATIENT-U-001 | U | PATIENT-002 | Seçili hastaya tekrar dokun → seçim null, kalemler boş |
| TC-CLI-PATIENT-U-002 | U | PATIENT-001 | Mobil bağlam → hasta kaynağı yatak atamaları |
| TC-CLI-PATIENT-W-001 | W | PATIENT-001 | Boş liste → boş durum metni |
| TC-CLI-RX-I-001 | I | RX-001 | Hasta seç → istem listesi → başka hasta → liste değişir |

## 10. Parametrelenebilir özellikler
Aday: kurum bazında bu bilgi ekranlarının varlığı (`feature.report.*` gibi `feature.info.jobList` vb.). Bugün menü yetkisiyle yönetiliyor.

## 11. Tasarım notları (Claude Design)
- Dört ekran aynı iskelet: sol hasta paneli + sağ liste. Hasta kartı alım/iade ekranlarındaki kartla aynı olmalı.
- Durum rozetleri (hareket durumu) reçete ekranları arasında tutarlı.

## 12. Açık konular
- "Hastalarım"da servis filtresinin ters çalıştığı bildirilmişti (Madde 75); doğrulanmalı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
