# SCR-CLI-INTAKE-MST — İlaç Alım (Master)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-INTAKE-MST` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-intake` |
| **Varyant** | Master (mobil: [`intake-mob.md`](intake-mob.md)) |
| **Kod** | `features/intake/master_intake/` (selection/execution notifier, `patient_selection_view`, `overdue_description_dialog`, widgets), `widgets/cabin_shell_widgets/selection/patient_selection/`, `widgets/witness_login_view.dart` |
| **Durum yönetimi** | ChangeNotifier: `MasterIntakeSelectionNotifier`, `MasterIntakeExecutionNotifier`, `PatientSelectionNotifier`, `OverdueDescriptionDialogNotifier` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md). Bu doküman yalnızca alıma özgü davranışı tanımlar.

## 1. Amaç
Hemşirenin bir hasta için order'lı (reçeteli), order'sız, serbest ya da acil hasta kapsamında ilaçları kabinden almasını sağlar. Hasta seçimi, şahit, muadil/yönlendirme, zamanı geçmiş ilaç gerekçesi, sunucu kontrolü, otomatik çekmece açılışı, karekod okutma ve fiş basımını tek akışta toplar.

## 2. Kullanıcı ve yetki
| Kural | Kaynak |
|---|---|
| Menü görünürlüğü | Rol → `drug-intake` |
| Order'lı/Order'sız geçişinin görünmesi | İstasyon `drugStatus` order'lı **ve** kullanıcı order'sız yetkili (`isNotOrdered`) |
| Acil hasta oluşturma / Serbest İlaç | İstasyon **ve** kullanıcı `canCreateEmergencyPatient` |
| Zamanı geçmiş ilaç alma | Kullanıcı `canCollectOverdueMedication`. Yoksa "Order Saati Gelenler" dışındaki filtrelerde kalemler listelenir ama seçilemez |
| Şahit | İlaç şahit bayrağı + istasyon kuralı. Aktif kullanıcı kendine şahit olamaz |
| Karekod | İlaç `isQrCode` |
| Hasta listesi | Seçili aktif servis (`ActiveServiceNotifier`) |

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| `StationCabinsContext` | Dashboard | Kabinler, kabin sırası, serum kilit adresleri |
| Aktif servis | Servis seçimi | Hasta listesi filtresi |
| `IntakeType` | Ekran içi | `ordered` / `orderless` / `free` / `urgent`: check ve complete uçlarını belirler |
| `PatientFilterType` | Hasta paneli | Tümü, Order Saati Gelenler, Zamanı Gelmemiş, Zamanı Geçmiş |
| `param.intake.collectOrderTimeHours` | `SystemParameter.CollectOrderTime` | Order saati penceresi (sunucuda uygulanır) |
| İlaç sayım tipi | İlaç tanımı | Yürütmede sayım alanı yok / normal (dolu) / kör (boş, zorunlu) |

## 4. Akış ve ekran durumları

**Seçim ekranı**
- Sol: hasta paneli (kalıcı). Arama, hasta barkodu, filtreler, sekmeler (Reçeteler / Yönlendirilmiş Siparişler), Acil segmenti ve acil hasta sheet'i.
- Sağ: hasta bilgi kartı (acilde farklı kart), Order'lı/Order'sız ve Serbest İlaç geçişleri, kalem listesi, "Alıma başla" (şahit eksikse "Şahit girişi gerekli", pasif).

**Kalem kartı durumları:** normal · seçili + doz stepper · şahit bekliyor · şahit atandı · yetersiz stok · stoksuz · "Muadil Kontrol Et" → muadil listesi → muadil seçildi · muadil yok → "Diğer kabinlerde aranıyor…" → istasyon listesi + "Yönlendir" · yönlendirildi (kalıcı kilit) · "X istasyonundan yönlendirildi" · hiçbir yerde yok · zamanı geçmiş kilitli · kontrol ediliyor · kontrol başarısız · rozetler (İlk Doz Acil, Gerektiğinde, Doktora Sor).

**Başlatma**
1. Zamanı geçmiş kalem varsa ve kullanıcı yetkiliyse → **gerekçe dialogu** (her kalem için ayrı ya da tek ortak gerekçe; hazır şablonlar + yeni gerekçe ekleme).
2. **Kontrol**: normal kalemler toplu, muadil ve yönlendirilmiş kalemler tek tek.
3. Hatalı kalem varsa **kontrol dialogu** ("Alıma devam et" yalnızca başarılı kalemlerle / İptal).
4. Plan → hedef. Aynı ilacın aynı gözden alınacak kalemleri tek hedefte birleşir. Stok kaydını aşan kalem (order saati sonraki olan) kuyruğa alınmaz.
5. Kuyruk → yürütme ([`cabop.md`](cabop.md) §4.3).

**Yürütme (alıma özgü)**
- Giriş gövdesi: göz başına **Alınacak** (salt okunur) + sayım (sayım tipine göre).
- Hedef "Tamamla" **ya da** fiziksel kapanışla tamamlanır (kübikte kapak, birim dozda çekmece).
- Karekodlu ilaçta hedef tamamlanınca kuyruk askıya alınır → **karekod dialogu** → gönder / iptal → devam.
- Al-Ver'li avadanlıkta tam miktar doğrulaması.
- Kuyruk bitince fiş arka planda basılır.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetHospitalizationsByServiceUseCase` | `GET /Patient/hospitalization/service/{serviceId}` | Hasta listesi | — |
| `GetOtherServiceHospitalizationsUseCase` | `GET /Patient/hospitalization/inpatientService/{serviceId}` | Diğer servis hastaları | — |
| `GetActiveHospitalizationsUseCase` | `GET /Patient/hospitalization/currentAll` | Filtresiz hasta listesi | — |
| `GetMyPatientsUseCase` | `GET /MyPatient/currentUser` | "Hastalarım" filtresi | — |
| `CreateUrgentPatientUseCase` | `POST /Patient/hospitalization/urgent` | Acil Hasta Oluştur / Serbest İlaç | — |
| `DeleteUrgentPatientUseCase` | `DELETE /Patient/urgent/{patientId}` | Acil onay kartında "Sil" | — |
| `GetIntakeItemsUseCase` | Order'lı: `GET /Prescription/detail/getCollect/{hospitalizationId}`. Order'sız: `GET /CabinDrawrQuantity/cabinInMaterialsOrderless`. Serbest: `GET /CabinDrawrQuantity/cabinInMaterialsIndependent`. Diğer: `GET /CabinDrawrQuantity/cabinInMaterials`, `GET /Material/{id}` | Hasta seçimi, filtre ve mod değişimi | — |
| `GetRedirectedIntakeOrdersUseCase` | `GET /Prescription/referral/pending/{hospitalizationId}` | Order'lı alımda, kalemlerle paralel (#307) | — |
| `GetPrescriptionDetailUseCase` | `GET /Prescription/detail/{prescriptionId}` | Kalem detayı | — |
| `GetEquivalentIntakesUseCase` | `GET /Prescription/detail/equivalentCheck/{prescriptionDetailId}`, `GET /Material/equivalentMaterials/{medicineId}` | "Muadil Kontrol Et" | — |
| `GetOtherStationMedicinesUseCase` | `GET /Prescription/referral/options/{prescriptionDetailId}` | Muadil yoksa otomatik | — |
| `RedirectIntakeUseCase` | `POST /Prescription/referral/create` | "Yönlendir" | — |
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Muadilin hedef gözünü çözmek | — |
| `GetOverdueDescriptionsUseCase` / `CreateOverdueDescriptionUseCase` | `GET` / `POST /OverdueAdministrationTemplate` | Gerekçe dialogu | — |
| `WitnessUserLoginUseCase` | `POST /User/otherLogin` | Şahit girişi (şahit seçilir, kendi şifresiyle doğrulanır) | — |
| `CheckIntakeUseCase` | Order'lı: `POST /Prescription/detail/checkCollect`. Order'sız: `POST /Prescription/detail/OrderlessCollectCheck`. Acil: `POST /Prescription/detail/UrgentOrderlessCollectCheck`. Serbest: `POST /PatientIndependentMaterial/check` | Başlat | — |
| `CheckEquivalentIntakeUseCase` | `POST /Prescription/detail/equivalent/checkCollect` | Başlat (muadil) | — |
| `CheckRedirectedIntakeUseCase` | `POST /Prescription/referral/check/{referralId}` | Başlat (yönlendirilmiş) | — |
| `CompleteIntakeUseCase` | Order'lı: `POST /Prescription/detail/collect`. Order'sız: `POST /Prescription/detail/OrderlessCollect`. Acil: `POST /Prescription/detail/UrgentOrderlessCollect`. Serbest: `POST /PatientIndependentMaterial` | Hedef kaydı (kalem bazında) | ✔ |
| `CompleteEquivalentIntakeUseCase` | `POST /Prescription/detail/equivalent/collect` | Muadil kalem kaydı | ✔ |
| `CompleteRedirectedIntakeUseCase` | `POST /Prescription/referral/collect/{referralId}` | Yönlendirilmiş kalem kaydı | ✔ |
| `SubmitIntakeQrCodesUseCase` | `POST /Prescription/detail/collectQrCodes` | Karekod dialogu gönder | — |

Kayıt uçları sunucu işlem kimliğini (`operationId`) döner; kamera kaydı bu kimliklerle ilişkilendirilir.

## 6. Donanım etkileşimi
Master çekmece oturumu, kübik kapak, serum avadanlık kilidi + Al-Ver ([`cabop.md`](cabop.md) §6), 2D barkod okuyucu (hasta barkodu, karekod), termal yazıcı (fiş), kamera.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Hasta değişti / seçim kaldırıldı | Kalemler, seçimler, muadil ve yönlendirme sonuçları tamamen temizlenir |
| Yönlendirme servisi hata verdi | Reçete kalemleri yine gösterilir |
| Kontrolde bazı kalemler hatalı | Kontrol dialogu; hiç başarılı kalem yoksa devam edilemez |
| Plan stok kaydını aşıyor | Aşan kalem kuyruğa alınmaz, hata ile işaretlenir |
| Göz çözülemeyen plan | Kuyruğa alınmaz |
| Birleşik hedefin kaydı yarıda hata | Kaydı başarıyla gitmiş kalem tekrar gönderilmez |
| Karekod gönderimi hata | Dialog açık kalır; iptal edilirse kodlar "Okutulmayan Karekodlar"a düşer |
| Yazıcı hatası | Alımı etkilemez, bildirilir |

## 8. Gereksinimler

### Hasta ve kalemler
#### SWREQ-CLI-INTAKE-001: Kalıcı hasta paneli
- **İfade:** Sistem, alım seçim ekranında hasta seçimini dialog yerine sol tarafta kalıcı bir panelde sunmalı; hasta listesini aktif servise göre filtrelemelidir.
- **Varyant:** Master · **Kaynak:** Madde 72/75 · **Risk:** HAZ-A1 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-PATIENT-*

#### SWREQ-CLI-INTAKE-002: Hasta değişiminde temizlik
- **İfade:** Sistem, seçili hasta değiştiğinde veya kaldırıldığında önceki hastaya ait kalem, seçim, doz, şahit, muadil ve yönlendirme bilgilerinin tamamını temizlemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A1 · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-003: Order'lı alımda yönlendirilmiş order'lar
- **İfade:** Sistem, order'lı alımda reçete kalemlerini ve bu istasyona yönlendirilmiş bekleyen order'ları paralel çekip birleştirmelidir. Bu istasyona yönlendirilmiş kalem, reçetedeki "yönlendirildi" kaydının yerine alınabilir kalem olarak gösterilmeli; başka istasyona gitmiş kalem kilitli kalmalıdır. Yönlendirme servisi hata verirse reçete kalemleri yine gösterilmelidir.
- **Varyant:** Master · **Kaynak:** #307 · **Parametre:** `feature.intake.redirect` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MINTAKE-REDIRECT-001

#### SWREQ-CLI-INTAKE-004: Alım tipleri
- **İfade:** Sistem, alım tipini (order'lı, order'sız, serbest, acil) kullanıcının seçimine ve yetkisine göre belirlemeli; Order'lı/Order'sız geçişini yalnızca istasyon order'lı ve kullanıcı order'sız yetkili iken göstermeli, Serbest İlaç kapanınca önceki moda dönmelidir.
- **Varyant:** Master · **Risk:** HAZ-A1 · **Parametre:** `feature.intake.orderless`, `feature.intake.free` · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-005: Acil hasta
- **İfade:** Sistem, istasyon ve kullanıcı yetkiliyse acil hasta oluşturmaya izin vermeli, oluşturulan acil hastayı seçili hasta yapmalı ve onay kartından silinmesine izin vermelidir.
- **Varyant:** Master · **Parametre:** `feature.intake.urgentPatient` · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-006: Doz sınırları
- **İfade:** Sistem, alım dozunu reçete dozu, doz düşürülebilirliği, günlük maksimum ve gözün kalan stoğu ile sınırlamalı; aynı gözü paylaşan diğer seçili kalemlerin ayırdığı stoğu düşerek hesaplamalıdır. Ölçü birimli ilaçta sınırlar ölçü birimi adedi cinsinden olmalıdır.
- **Varyant:** Master · **Kaynak:** #301 · **Risk:** HAZ-A2 · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-007: Muadil
- **İfade:** Sistem, stoksuz veya stoğu orderı karşılamayan kalem için muadil sorgulatmalı; muadil seçildiğinde dozu muadilin satın alma miktarına, şahit bağlamını muadilin kendisine göre güncellemeli ve kalemi seçmelidir. Muadil kabin stoğu alınacak miktarı karşılamıyorsa seçilememelidir.
- **Varyant:** Master · **Risk:** HAZ-A2 · **Parametre:** `feature.intake.equivalent` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MINTAKE-004

#### SWREQ-CLI-INTAKE-008: Başka istasyona yönlendirme
- **İfade:** Sistem, muadili de bulunamayan kalem için diğer istasyonlardaki stoğu otomatik sorgulamalı; kullanıcı yönlendirdiğinde kalemi seçimden çıkarmalı ve sunucudan gerçek hareket durumunu çekerek kalıcı kilide geçirmelidir.
- **Varyant:** Master · **Parametre:** `feature.intake.redirect` · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-009: Zamanı geçmiş ilaç
- **İfade:** Sistem, kullanıcının zamanı geçmiş ilaç yetkisi yoksa "Order Saati Gelenler" dışındaki filtrelerde kalemleri seçilemez göstermelidir. Yetkili kullanıcı zamanı geçmiş kalem alıyorsa, alım başlamadan her kalem için (ya da ortak) bir gerekçe istemeli ve gerekçeleri alım servisine iletmelidir.
- **Varyant:** Master · **Risk:** HAZ-A1 · **Parametre:** `feature.intake.overdue` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-INTAKE-OVERDUE-*

#### SWREQ-CLI-INTAKE-010: Şahit
- **İfade:** Sistem, şahit gerektiren kalemde şahit girilmeden alımı başlatmamalıdır. Şahit, yetkili şahit listesinden seçilip kendi şifresiyle doğrulanmalı; aktif kullanıcı şahit olamamalı; oturumda girilen şahit uygun diğer kalemlere otomatik atanmalı ve bu kullanıcıya bildirilmelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A7 · **Parametre:** `feature.witness` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-WITNESS-001, SWREQ-CORE-WITNESS-001

### Başlatma ve kontrol
#### SWREQ-CLI-INTAKE-020: Sunucu kontrolü
- **İfade:** Sistem, çekmece açmadan önce seçili tüm kalemleri alım tipine uygun kontrol ucuyla doğrulamalı (normal kalemler toplu, muadil ve yönlendirilmiş kalemler tek tek), her kalemin kontrol durumunu kartında göstermelidir.
- **Varyant:** Master · **Risk:** HAZ-A1, HAZ-A2 · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-INTAKE-002 (mevcut test: `check_intake_plan_test.dart`)

#### SWREQ-CLI-INTAKE-021: Kısmi başarı
- **İfade:** Sistem, kontrolde hatalı kalem varsa hatalı kalemleri ve nedenlerini listeleyen bir dialog göstermeli; kullanıcı yalnızca başarılı kalemlerle devam edebilmeli, hiç başarılı kalem yoksa devam seçeneği pasif olmalıdır.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-022: Stok aşımı savunması
- **İfade:** Sistem, kontrol sonrası planları stok kaydı bazında toplamalı; stok kaydının miktarını aşan kalemi (order saati sonraki olan) kuyruğa almamalı ve hata ile işaretlemelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MINTAKE-005

#### SWREQ-CLI-INTAKE-023: Aynı gözden birleşik hedef
- **İfade:** Sistem, aynı ilacın aynı gözden alınacak farklı order saatlerindeki kalemlerini tek hedefte birleştirmeli; kaydı yine kalem bazında yapmalı ve kaydı başarıyla gitmiş kalemi tekrar göndermemelidir.
- **Varyant:** Master · **Risk:** HAZ-014 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MINTAKE-003

#### SWREQ-CLI-INTAKE-024: Gözü çözülemeyen plan
- **İfade:** Sistem, gözü çözülemeyen bir planı kuyruğa almamalıdır (çekmecenin tamamen açılmasını ve alınmayan stoğun kayda gitmesini önlemek için).
- **Varyant:** Master · **Risk:** HAZ-A2, HAZ-A4 · **Doğrulama:** T

### Yürütme
#### SWREQ-CLI-INTAKE-030: Alınacak miktar salt okunur
- **İfade:** Sistem, yürütmede alınacak miktarı plandan salt okunur göstermeli; sayım alanını ilacın sayım tipine göre gizlemeli, kayıtla dolu getirmeli ya da (kör sayım) boş getirip zorunlu tutmalıdır.
- **Varyant:** Master · **Risk:** HAZ-A2 · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-031: Fiziksel kapanışla tamamlama
- **İfade:** Sistem, alım hedefini "Tamamla" ile ya da kullanıcı butona basmadan kapak (kübik) veya çekmece (birim doz) kapandığında kaydetmelidir.
- **Varyant:** Master · **Kaynak:** #17 · **Risk:** HAZ-A4 · **Doğrulama:** T, S

#### SWREQ-CLI-INTAKE-032: Karekod okutma
- **İfade:** Sistem, karekod zorunlu ilacın hedefi tamamlandığında sıradaki hedefe geçmeden kuyruğu askıya almalı ve kutu başına bir alan içeren karekod dialogunu açmalıdır. Gönderim hatasında dialog açık kalmalı; iptalde kutular okutulmadı sayılmalı ve kuyruk devam etmelidir. Ölçü birimli ilacın parça alımında ve Al-Ver ile 0 onaylanan kalemde karekod istenmemelidir.
- **Varyant:** Master · **Kaynak:** #17, #465 · **Risk:** HAZ-A9 · **Parametre:** `feature.intake.qrMandatory` · **Doğrulama:** T, S

#### SWREQ-CLI-INTAKE-033: Kayıt yolları
- **İfade:** Sistem, her kalemi kaynağına göre doğru uçla kaydetmelidir: yönlendirilmiş → referral collect, muadil → equivalent collect, diğerleri → alım tipine göre collect. Kullanıcının sayımı kayıt anında ilgili gözün detaylarına yazılmalıdır.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-INTAKE-034: Fiş
- **İfade:** Sistem, kuyruk bitince hasta, işlemi yapan kullanıcı, alınan ilaçlar, konumları ve barkodlarıyla bir fişi arka planda basmalı; yazıcı hatası alımı etkilememeli, kullanıcıya bildirilmelidir.
- **Varyant:** Master · **Parametre:** `feature.printer.receipt` · **Doğrulama:** T (mevcut: `operation_receipt_test.dart`) · **Eski kimlik:** SWREQ-PRN-092/093

## 9. Doğrulama

### 9.1 Birim (U)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-INTAKE-U-001 | INTAKE-002 | Hasta A, 2 kalem seçili, muadil sonucu var | `onPatientSelected(null)` | Tüm hasta bağlı state boş |
| TC-CLI-INTAKE-U-002 | INTAKE-003 | getCollect: kalem X durum 14; pending: X | Kalemler çekilir | X alınabilir yönlendirilmiş kalem olarak tek satır |
| TC-CLI-INTAKE-U-003 | INTAKE-003 | pending servisi hata | Kalemler çekilir | Reçete kalemleri listede, hata loglu |
| TC-CLI-INTAKE-U-004 | INTAKE-004 | İstasyon order'sız | `isStatusToggleVisible` | false |
| TC-CLI-INTAKE-U-005 | INTAKE-006 | Gözde 5 adet, aynı gözden başka seçili kalem 3 | Doz sınırı | max = 2 |
| TC-CLI-INTAKE-U-006 | INTAKE-006 | Ölçü birimli: 3,6 Adet × 100 ml, ölçü 20 ml | Stok → reçete adedi | 18 |
| TC-CLI-INTAKE-U-007 | INTAKE-009 | Yetkisiz kullanıcı, filtre Zamanı Geçmiş | `isOverdueSelectionLocked` / `selectItem` | true / seçim olmaz |
| TC-CLI-INTAKE-U-008 | INTAKE-010 | Şahit gerektiren 2 kalem | Birine şahit eklenir | Diğerine otomatik atanır; aktif kullanıcı şahit eklenemez |
| TC-CLI-INTAKE-U-009 | INTAKE-020/021 | 3 kalem, 1'i kontrolde hata | `startIntake` | Dialog açık, `hasSuccessfulItemsToStart=true`, kuyrukta 2 kalem |
| TC-CLI-INTAKE-U-010 | INTAKE-022 | Stok kaydında 2, iki kalem 1+2 | Plan kontrolü | Sonraki order saatli kalem reddedilir |
| TC-CLI-INTAKE-U-011 | INTAKE-023 | Aynı ilaç aynı göz, 2 order saati | Hedef kurulur | Tek hedef, toplam doz; kayıt 2 çağrı |
| TC-CLI-INTAKE-U-012 | INTAKE-023 | Birleşik hedefte 2. kalem kaydı hata | Tekrar dene | 1. kalem yeniden gönderilmez |
| TC-CLI-INTAKE-U-013 | INTAKE-031 | Birim doz hedef, Tamamla'ya basılmadı | Çekmece kapanır | `saveTargetOnPhysicalClose` kayıt yapar |
| TC-CLI-INTAKE-U-014 | INTAKE-032 | Karekodlu ilaç hedefi | Hedef tamamlanır | `qrCodeTarget` dolu, kuyruk ilerlemez; `finishQrCodes` sonrası ilerler |
| TC-CLI-INTAKE-U-015 | INTAKE-033 | Muadil plan | Kayıt | `CompleteEquivalentIntakeUseCase` çağrılır |
| TC-CLI-INTAKE-U-016 | INTAKE-004 [feature.intake.free=false] | — | Seçim ekranı | Serbest İlaç geçişi yok (parametre katmanı geldiğinde) |

### 9.2 Arayüz (W)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-INTAKE-W-001 | INTAKE-010 | Seçili kalem şahitsiz | Seçim ekranı | Buton "Şahit girişi gerekli", pasif |
| TC-CLI-INTAKE-W-002 | INTAKE-007/008 | Stoksuz kalem | "Muadil Kontrol Et" → boş sonuç | "Diğer kabinlerde aranıyor…" → istasyon listesi + Yönlendir |
| TC-CLI-INTAKE-W-003 | INTAKE-009 | Yetkili kullanıcı, zamanı geçmiş kalem | Alıma başla | Gerekçe dialogu açılır, iptal edilirse alım başlamaz |
| TC-CLI-INTAKE-W-004 | INTAKE-021 | Kontrol: 1 hatalı | — | Kontrol dialogu kalemi ve nedeni gösterir |
| TC-CLI-INTAKE-W-005 | INTAKE-030 | Kör sayım ilacı | Yürütme gövdesi | Sayım boş; boşken Tamamla pasif |
| TC-CLI-INTAKE-W-006 | INTAKE-032 | `qrCodeTarget` dolu | Notify | Karekod dialogu kutu sayısı kadar alanla açılır |

### 9.3 Entegrasyon (I)
| TC | Doğrular | Senaryo | Ortam |
|---|---|---|---|
| TC-CLI-INTAKE-I-001 | 001, 020, 030, 031, 033, 034 | Order'lı hasta: 3 kalem (birim doz + kübik), biri kapanışla tamamlanır, fiş basılır | mock donanım, mock API, `PRINTER_MOCK=true` |
| TC-CLI-INTAKE-I-002 | 007, 033 | Stoksuz kalem → muadil seç → al | mock |
| TC-CLI-INTAKE-I-003 | 008, 003 | A istasyonunda yönlendir, B istasyonunda yönlendirilmiş order'ı al | mock API (iki istasyon) |
| TC-CLI-INTAKE-I-004 | 032 | Karekodlu ilaç: okut → gönder; ikinci kutu iptal | mock barkod girişi |
| TC-CLI-INTAKE-I-005 | 005 | Acil hasta oluştur → serbest ilaç al → sil | mock |

### 9.4 Saha (S)
Gerçek kabinde: kübik kapak kapanınca otomatik tamamlama, Al-Ver yanlış değer döngüsü, sahadaki 2D okuyucu ile hasta barkodu ve karekod, EM5820 fiş çıktısı.

## 10. Parametrelenebilir özellikler
| Anahtar | Tip | Kapsam | Varsayılan | Ekrandaki etkisi | Bağımlılık |
|---|---|---|---|---|---|
| `feature.intake.orderless` | bool | Kurum | kapalı | Order'lı/Order'sız geçişi, order'sız kontrol ve kayıt uçları | İstasyon `drugStatus`, kullanıcı `isNotOrdered` |
| `feature.intake.free` | bool | Kurum | kapalı | Serbest İlaç geçişi ve butonu | — |
| `feature.intake.urgentPatient` | bool | Kurum | kapalı | Acil segmenti, Acil Hasta Oluştur | İstasyon + kullanıcı `canCreateEmergencyPatient` |
| `feature.intake.equivalent` | bool | Kurum | açık | Muadil Kontrol Et ve muadil listesi | — |
| `feature.intake.redirect` | bool | Kurum | kapalı | Diğer istasyon listesi, Yönlendir, Yönlendirilmiş Siparişler sekmesi | — |
| `feature.intake.overdue` | bool | Kurum | kapalı | Zamanı geçmiş kalem seçimi ve gerekçe dialogu | Kullanıcı `canCollectOverdueMedication` |
| `feature.intake.qrMandatory` | bool | Kurum | açık | Hedef sonrası karekod dialogu | İlaç `isQrCode` |
| `feature.witness` | bool | Kurum (yüksek risk) | açık | Şahit alanları ve başlatma engeli | İlaç bayrağı |
| `feature.patient.barcode` | bool | Kurum | kapalı | Hasta panelinde barkod okutma | — |
| `feature.printer.receipt` | bool | Kurum | kapalı | Kuyruk sonu fiş | Yazıcı ayarı |
| `feature.cabin.serum.takeGive` | bool | Kurum | kapalı | Al-Ver şeridi | Raf ve ilaç ayarı |
| `param.intake.collectOrderTimeHours` | int | Kurum | backend | Order saati penceresi | — |

## 11. Tasarım notları (Claude Design)
- En kalabalık ekran. Kalem kartı varyantlarının hepsi ayrı çizilmeli (§4). Kartta en önemli bilgi sırası: ilaç adı → doz/miktar → order saati → stok durumu → eylem.
- Hasta paneli alım, iade ve fire/imha'da ortak; filtre ve sekmeler config'e göre gizlenir.
- Başlatma adımları (gerekçe dialogu → kontrol → kontrol dialogu) kullanıcıya tek akış gibi hissettirilmeli; her adımda iptal yolu açık olmalı.
- Karekod dialogu kutu sayısı kadar satır; okunan satır yeşil, tekrar okutulan kod uyarı.
- Acil hasta bilgi kartı normal hasta kartından görsel olarak ayrışmalı.

## 12. Açık konular
- Order'sız/serbest/acil kalemlerin kartı (`intake_orderless_item_card`) order'lı kart kadar ayrıntılı değil; UI güncellemesinde hizalanabilir.
- Aynı hastanın bile commit dışı ilacının alınması mobilde engelli; master'da Al-Ver dışında fiziksel doğrulama yok (donanım sınırı).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
