# SCR-CLI-CABOP — Ortak Kabin İşlem İskeleti

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-CABOP` (tek başına bir ekran değil; kabin işlem ekranlarının paylaştığı iskelet) |
| **Uygulama** | pharmed-client |
| **Menü rotası** | — (ekranlar kendi rotalarıyla açılır) |
| **Varyant** | Master + Mobil |
| **Kod** | Master: `widgets/cabin_shell_widgets/`, `widgets/cabin_operation_execution/`, `core/mixins/{master_drawer_execution,cabin_drawer_queue,cabin_operation_entry,cabin_operation_recording}_mixin.dart`, `core/hardware/cabin/master_drawer/`. Mobil: `widgets/cabin_operation_dialog/`, `core/hardware/cabin/mobile_drawer/`, RFID tarama (`core/hardware/rfid`) |
| **Durum yönetimi** | Master: ChangeNotifier (selection + execution notifier ikilisi). Mobil: Riverpod Notifier (ADR 0001'e göre taşınacak) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Bu doküman, işlem ekranlarının (dolum, sayım, boşaltma, imha, alım, iade, dolum listesi) **ortak** davranışını bir kez tanımlar. İşlem dokümanları yalnızca kendilerine özgü olanı yazar ve buradaki gereksinimlere atıf yapar.

## 1. Amaç
Kullanıcının **çekmece değil ilaç/hedef seçtiği**, çekmecelerin otomatik ve doğru sırayla açıldığı, her fiziksel adımın (çek, kapağı kapat, avadanlığı it) ekranda yönlendirildiği tek tip bir kabin işlem deneyimi sağlamak. Mobil kabinde aynı amaç, RFID ile doğrulanan tek çekmeceli işlem dialogu ile karşılanır.

## 2. Kullanıcı ve yetki
- Ekrana giriş menü ağacıyla (rol yetkisi) belirlenir. İskelet kendi başına yetki kontrolü yapmaz.
- Kuyruk yürütülürken **ana navigasyon kilitlenir** (`NavigationLockNotifier`).

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Tip | Etkisi |
|---|---|---|---|
| `StationCabinsContext` | Dashboard | `Map<cabinId, CabinVisualizerData>` + menü | İstasyondaki tüm kabinler; seçim ekranında kabin şeridi, yürütmede aktif kabin |
| `CabinOperationMode` | İşlem ekranı | enum | Giriş alanları (sayım / ikincil miktar / SKT / salt okunur), vurgu rengi |
| `param.refill.perCellMiad` | `SystemParameter.MiadDate` | bool | Birim dozda göz başına ya da tek SKT. **Kuyruk başlarken** okunur, kuyruk boyunca sabit |
| Kamera tanımı | Kabin dizaynı | — | Kuyruk başında kayıt başlar, bitince durur |
| Raf Al-Ver ayarı + ilaç ayarı | Kabin dizaynı / ilaç tanımı | bool | Al-Ver doğrulaması (alım, iade) |

## 4. Akış ve ekran durumları

### 4.1 Master — seçim fazı
Sol: kabin şeridi (kabin başına seçili kalem rozeti) + görüntülenen kabinin iç yerleşimi. Sağ: menü başlığı, kabin filtresi, arama, atama listesi, başlat butonu (yalnızca seçim varken). Ayrıntı: `docs/screens/README.md` ve işlem dokümanları.

### 4.2 Master — kuyruk kurulumu
Seçimler `CabinOperationQueueBuilder` ile **fiziksel çekmece** bazında gruplanır. Sıralama: kabin sırası → çekmece `orderNumber` → göz `orderNo`/`compartmentNo`. Fiziksel çekmece kimliği çözülemeyen seçim kuyruğa alınmaz ve log'a yazılır.

### 4.3 Master — yürütme fazı
3 bölgeli ekran: konum (kabin şeridi + yerleşim, çekmece durumları), çekmece detayı, işlem paneli (başlık, Al-Ver şeridi, giriş gövdesi, durum katmanı, alt bilgi: `Çekmece n/N`, Durdur, Tamamla).

Çekmece tipine göre:
- **Birim doz:** her hedef ayrı aç-kapa döngüsü. Çekmece hedefin derinliğine (`explicitTargetStep`) kadar açılır.
- **Kübik:** çekmece bir kez açılır, kapaklar tek tek. Kapak hatasında *Tekrar Dene / Bu Gözü Atla / Kapağı Kapattım*.
- **Serum:** kapak bir kez açılır. Kilitli rafta avadanlık kilidi açılır; avadanlık **yerine itildikten** sonra sıradakine geçilir.

Durum katmanı aşamaları (`MasterDrawerStage`): Hazırlanıyor → Kilit Açılıyor → Çekmeceyi Çekiniz → (kübik) Göz Kapağı Açılıyor / (serum) Avadanlık Kilidi Açılıyor → **Açık** → Kapağı kapatın / Avadanlığı yerine itin / Çekmeceyi Kapatınız → Kapandı → (son çekmece) İşleminiz Tamamlanıyor. Hata: Bir Sorun Oluştu + neden.

Bitiş: ayrı başarı ekranı yok; liste yeniden çekilir, seçim ekranına dönülür.

### 4.4 Mobil — işlem dialogu
1. Açılış öncesi tarama (çekmece kapalı, RFID açık) → baseline + çevre etiketleri.
2. Çekmece açılıyor → açık (RFID **kapalı**).
3. Kullanıcı çekmeceyi kapatır → kapanış taraması.
4. Uzlaştırma: anomali yok → kayıt → başarı. Anomali var → anomali ekranı (engelleyen / engellemeyen) → *Bu Haliyle Tamamla* / *Çekmeceyi Açıp Düzelt*. Engelleyen anomalide 10 sn geri sayım, sonra otomatik tamamlama ve tutarsızlık kaydı.
5. Kayıt önce, bildirimler (eksik/fazla stok) sonra.

## 5. Servisler
İskeletin kendi servisleri:

| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetCabinVisualizerDataUseCase` | `GET /CabinDesign/cabin/{cabinId}`, `GET /CabinDesign/cabinDrawr/{slotId}`, `GET /CabinDesign/drawCabinMobile/{cabinId}`, `GET /CabinDrawr/serum/details` | Dashboard / ekran açılışı (kabin görsel verisi) | — |
| `GetCabinExpectedEpcsUseCase` | `GET /CabinDrawrStockRfidTag/{cabinId}` | Mobil: kabinde olması gereken etiketler (EXPECTED_MAP) | — |
| `GetPrescriptionItemByRfidTagUseCase` | `GET /Prescription/detail/byRfidTag/{epc}` | Mobil: yabancı etiketin ilaca/hastaya çözümü (#467) | — |
| `ReportMissingStockUseCase` | `POST /CabinDrawrStock/mobileStockShortageReported/{prescriptionItemId}` | Mobil: kayıttan sonra eksik stok bildirimi | ✔ |
| `ReportExcessStockUseCase` | `POST /CabinDrawrStock/mobileExcessStockReported` | Mobil: kayıttan sonra fazla stok bildirimi (`rfidCardTag` dahil) | ✔ |
| Kamera kaydı (`/OperationRecording`) | `POST /OperationRecording`, video parçaları `…/{operationId}/videos/{cameraId}` | Kuyruk bitince, arka planda | — |

Stok değiştiren tüm uçlar `Idempotency-Key` taşır (`docs/backend/idempotency.md`).

## 6. Donanım etkileşimi
| Donanım | Kullanım |
|---|---|
| Master çekmece oturumu (`MasterDrawerSession`, RS485) | `open` → `openCubicLid` → `confirmClose` → `stop`. Sensörle kapanış izleme |
| Avadanlık kilidi + Al-Ver kartı | Serum avadanlığının kilidi, Al-Ver sayaç okuma, yanlış değerde yeniden açma (#475) |
| Mobil çekmece oturumu | Port → çekmece eşlemesi (port N → çekmece N+1 kayması, Aralık 2026) |
| RFID okuyucu (UHFEx10, TCP) | Yalnızca çekmece kapalıyken tarama, güç 30 dBm |
| IP kamera | Kuyruk başında kayıt başlat, sonunda durdur |

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Kayıt hatası (çekmece kapandıktan sonra) | Dialog "İşlem kaydedilemedi": *Sonraki Çekmeceye Geç* (job başarısız işaretlenir) / *İşlemi Sonlandır* (tamamlananlar korunur) |
| Kuyruk dışı hata | Snackbar, önceki duruma dönüş |
| Donanım hatası (`MasterDrawerFailed`) | Durum katmanında hata + neden metni |
| Kübik kapak hatası (`MasterDrawerLidFailed`) | Nedene göre buton seti (§4.3) |
| Çekmece beklenmedik kapandı | Kübikte onaysız kapanış hata; birim dozda tamamlamaya eşdeğer (yalnızca `completesOnPhysicalClose` işlemlerde) |
| Mobil çekmece açılamadı / RFID hatası | Dialogda hata + *Tekrar Dene*; kritik hata snackbar |
| Ekran durdurma sırasında kapanırsa | Akış (`MedLogger` flow) kapanır, kamera kaydı durur |

## 8. Gereksinimler

### Seçim ve kuyruk
#### SWREQ-CLI-CABOP-001: İstasyon geneli seçim
- **İfade:** Sistem, kabin işlem ekranlarında kabin seçim ön adımı göstermeden istasyondaki tüm işlem yapılabilir kabinleri tek seçim ekranında sunmalı, her kabinde seçili kalem sayısını göstermelidir.
- **Varyant:** Master · **Kaynak:** Kasım 2026 gereksinimi · **Risk:** — · **Parametre:** — · **Doğrulama:** T, I · **Eski kimlik:** SWREQ-CLI-STATIONSCOPE-001, SWREQ-UI-STATIONSCOPE-001

#### SWREQ-CLI-CABOP-002: Fiziksel çekmece bazlı kuyruk
- **İfade:** Sistem, seçilen hedefleri fiziksel çekmece bazında gruplamalı; aynı fiziksel çekmecedeki tüm hedefleri tek açılışta işlemeli ve kuyruğu kabin sırası, çekmece sırası (üstten alta), göz sırası ile dizmelidir.
- **Varyant:** Master · **Risk:** HAZ-A6 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-CABINOP-*, SWREQ-CORE-DRAWERQUEUE-001

#### SWREQ-CLI-CABOP-003: Çözülemeyen hedef
- **İfade:** Sistem, fiziksel çekmece kimliği çözülemeyen bir seçimi kuyruğa almamalı ve bunu uyarı düzeyinde loglamalıdır. Geçerli hedef kalmazsa kuyruğu başlatmamalı ve "geçerli hedef yok" doğrulama hatası göstermelidir.
- **Varyant:** Master · **Risk:** HAZ-004 · **Doğrulama:** T

### Yürütme
#### SWREQ-CLI-CABOP-010: Navigasyon kilidi
- **İfade:** Sistem, bir kabin kuyruğu yürütülürken ana navigasyonu kilitlemeli, kuyruk bittiğinde veya durdurulduğunda kilidi kaldırmalıdır.
- **Varyant:** Ortak · **Risk:** HAZ-006 · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-NAV-001

#### SWREQ-CLI-CABOP-011: Donanım aşamalarının gösterimi
- **İfade:** Sistem, çekmece açık değilken işlem panelinin giriş alanlarını bir durum katmanıyla kapatmalı; her donanım aşamasını (hazırlanıyor, kilit açılıyor, çekin, kapak açılıyor, kapatın, itin, tamamlanıyor, hata) bekleme / kullanıcı eylemi / hata türünde ayrı başlık ve açıklamayla göstermelidir.
- **Varyant:** Master · **Risk:** HAZ-A6 · **Doğrulama:** T (W)

#### SWREQ-CLI-CABOP-012: Tamamla butonunun etkinliği
- **İfade:** Sistem, "Tamamla"yı yalnızca çekmece (serumda avadanlık) açıkken, kayıt ve durdurma sürmüyorken, aktif hedefin girişi geçerliyken ve (varsa) Al-Ver doğrulaması sağlanmışken etkin göstermelidir.
- **Varyant:** Master · **Risk:** HAZ-A2, HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-013: Birim doz döngüsü
- **İfade:** Sistem, birim doz çekmecede her hedefi ayrı bir aç-kapa döngüsünde işlemeli ve çekmeceyi hedefin derinliğine kadar açmalıdır.
- **Varyant:** Master · **Doğrulama:** T, S

#### SWREQ-CLI-CABOP-014: Kübik kapak sırası
- **İfade:** Sistem, kübik çekmeceyi bir kez açmalı ve kapakları kuyruk sırasıyla tek tek açmalıdır. `completesOnPhysicalClose` işlemlerde sıradaki kapak, önceki kapak fiziksel olarak kapanmadan açılmamalıdır.
- **Varyant:** Master · **Kaynak:** #17 ön koşulu · **Risk:** HAZ-A2 · **Doğrulama:** T, S

#### SWREQ-CLI-CABOP-015: Kübik kapak hata kurtarma
- **İfade:** Sistem, kapak açılamadığında nedene göre *Tekrar Dene*, *Bu Gözü Atla* veya (sensör okunamıyorsa) *Kapağı Kapattım* eylemlerini sunmalıdır. Atlanan göz kaydedilmemelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-016: Boş göz optimizasyonu
- **İfade:** Sistem, kübik çekmecede hiç değişiklik girilmemiş bir hedef için kayıt isteği göndermeden sıradaki kapağa geçmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-CABOP-017: Serum avadanlık sırası
- **İfade:** Sistem, serum kapağını bir kez açmalı; kilitli raftaki avadanlıkta sıradaki avadanlığa ancak aktif avadanlık yerine itildikten sonra geçmeli, kilitsiz rafta "Tamamla" ile doğrudan ilerlemelidir.
- **Varyant:** Master · **Parametre:** `feature.cabin.serum.trayLock` · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-HW-TRAY-*, SWREQ-CLI-CABIN-SERUM-OPEN-001

#### SWREQ-CLI-CABOP-018: Giriş alanları işleme göre
- **İfade:** Sistem, giriş alanlarını `CabinOperationMode`'a göre çizmelidir: sayım alanı, ikincil miktar alanı (düzenlenebilir ya da salt okunur), SKT alanı yalnızca ekleyen işlemlerde. SKT girilen gözde zorunlu olmalı, geçmiş tarih kabul edilmemelidir.
- **Varyant:** Master · **Risk:** HAZ-A3 · **Parametre:** `param.refill.perCellMiad` · **Doğrulama:** T

#### SWREQ-CLI-CABOP-019: SKT modunun sabitliği
- **İfade:** Sistem, göz başına / tek SKT modunu kuyruk başlarken okumalı ve kuyruk boyunca değiştirmemelidir. Ayar ekran her açıldığında sunucudan yenilenmelidir.
- **Varyant:** Master · **Parametre:** `param.refill.perCellMiad` · **Doğrulama:** T

#### SWREQ-CLI-CABOP-020: Stoktan çıkaran işlemlerde sınır
- **İfade:** Sistem, stoktan çıkaran işlemlerde (boşaltma, imha) girilen miktarın gözdeki kayıtlı miktarı aşmasına izin vermemelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-021: Açık şişe onayı
- **İfade:** Sistem, ölçü birimli ilacın boşaltma/imha işleminde açık şişe işleme dahil oluyorsa, kaydetmeden önce açık şişedeki miktarı gösteren bir onay istemelidir.
- **Varyant:** Master · **Kaynak:** #301 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-MED-UNIT-001 (kısmen)

### Durdurma, hata, bitiş
#### SWREQ-CLI-CABOP-030: Durdurma
- **İfade:** Sistem, "Durdur" için onay istemeli; onaylanırsa açık çekmecenin kapanmasını beklemeli ("Açık Çekmeceyi Kapatınız"), sonra kuyruğu sonlandırmalıdır. Kaydedilen çekmeceler korunmalıdır.
- **Varyant:** Master · **Risk:** HAZ-A6 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-031: Kuyruk kayıt hatası
- **İfade:** Sistem, çekmece kapandıktan sonra kayıt başarısız olursa kullanıcıya *Sonraki Çekmeceye Geç* / *İşlemi Sonlandır* seçeneklerini sunmalı; hatalı job'u başarısız işaretlemeli ve sonraki job'a geçmeden çekmece oturumunu durdurmalıdır.
- **Varyant:** Master · **Risk:** HAZ-004, HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-032: Bitişte yenileme
- **İfade:** Sistem, kuyruk bittiğinde veya durdurulduğunda listeyi sunucudan yeniden çekmeli ve seçimi temizlemelidir.
- **Varyant:** Master · **Risk:** HAZ-007 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-033: İşlem akışı ve log
- **İfade:** Sistem, her kuyruk için bir log akışı başlatmalı; akış içindeki her log, ağ isteği ve kamera kaydı aynı akış kimliğini taşımalı, kullanıcıya gösterilen her hata dil bağımsız bir olay koduyla loglanmalıdır.
- **Varyant:** Ortak · **Kaynak:** #343 · **Risk:** HAZ-017 / RCM-007 · **Doğrulama:** T

#### SWREQ-CLI-CABOP-034: İşlem kaydı ↔ video
- **İfade:** Sistem, kuyruk sırasında sunucunun döndürdüğü her işlem kimliğini toplamalı ve kamera kaydını bu kimliklerle ilişkilendirerek yüklemelidir.
- **Varyant:** Ortak · **Parametre:** `feature.camera.recording` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CAM-024

### Al-Ver
#### SWREQ-CMN-TRAY-001: Al-Ver tam miktar
- **İfade:** Sistem, Al-Ver doğrulaması gereken hedefi yalnızca Al-Ver değeri planlanan adetle eşleştiğinde ve kullanıcı bu açılışta tuşlara dokunduğunda tamamlamalıdır. Farklı miktarla tamamlamaya izin vermemelidir.
- **Varyant:** Master · **Kaynak:** #473 · **Risk:** HAZ-A2 · **Parametre:** `feature.cabin.serum.takeGive` · **Doğrulama:** T, S

#### SWREQ-CMN-TRAY-002: Yanlış değerle itilen avadanlık
- **İfade:** Sistem, avadanlık yanlış Al-Ver değeriyle itilirse kayıt yapmamalı, aynı avadanlığı yeniden açmalı ve itildiğindeki değeri kullanıcıya göstermelidir. 0 ile itilmişse "Devam Et" seçeneğiyle hedefi kayıtsız geçmeye izin vermelidir.
- **Varyant:** Master · **Kaynak:** #475 · **Risk:** HAZ-A2 · **Parametre:** `feature.cabin.serum.takeGive` · **Doğrulama:** T, S

#### SWREQ-CMN-TRAY-003: Girişsiz çekili avadanlık uyarısı
- **İfade:** Sistem, Al-Ver doğrulaması gereken avadanlık çekili ve bu açılışta tuşlara dokunulmamışken belirli bir süre sonra dikkat uyarısı göstermelidir.
- **Varyant:** Master · **Kaynak:** #448 · **Doğrulama:** T (mevcut: `cabin_take_give_verification_bar_test.dart`)

### Mobil RFID akışı
#### SWREQ-CMN-RFID-001: Kapalı çekmece taraması
- **İfade:** Sistem, mobil kabin işlemlerinde RFID'yi yalnızca çekmece kapalıyken okumalıdır: açılıştan önce bir tarama (baseline), kapanıştan sonra bir tarama. Çekmece açıkken okuyucu kapalı olmalıdır.
- **Varyant:** Mobil · **Kaynak:** #420 (6 Aralık 2026 kararı) · **Risk:** HAZ-A4 · **Doğrulama:** T (mevcut: `rfid_closed_scan_test.dart`), S · **Eski kimlik:** SWREQ-CLI-RFID-SCAN-*

#### SWREQ-CMN-RFID-002: Çevre etiketleri
- **İfade:** Sistem, açılış öncesi taramada okunan ama kabine ait olmayan etiketleri çevre etiketi olarak ayırmalı ve kapanış taramasında yeniden okunsalar da "konuldu" saymamalıdır. RSSI sınıflandırması açıksa kabin içi/dışı ayrımında RSSI'yı kullanmalıdır.
- **Varyant:** Mobil · **Kaynak:** #420, #428 · **Parametre:** `param.rfid.rssiClassify` · **Doğrulama:** T, S

#### SWREQ-CMN-RFID-003: Engelleyen anomali
- **İfade:** Sistem, işlem dışı çıkarma veya kabine başka hastanın ilacının ya da kayıtsız bir etiketin konması durumunda "Bu Haliyle Tamamla" seçeneğini sunmamalı, yalnızca "Çekmeceyi Açıp Düzelt"i sunmalıdır. Kullanıcı 10 sn içinde düzeltmeye başlamazsa işlemi mevcut haliyle kaydetmeli ve tutarsızlık bildirimini göndermelidir.
- **Varyant:** Mobil · **Kaynak:** #467 · **Risk:** HAZ-A1, HAZ-A4 · **Parametre:** `param.mobile.anomalyAutoCompleteSeconds` · **Doğrulama:** T, S

#### SWREQ-CMN-RFID-004: Kayıt önce, bildirim sonra
- **İfade:** Sistem, mobil işlemde önce işlem kaydını yapmalı, ardından eksik/fazla stok bildirimlerini göndermelidir. Bildirim hataları kullanıcıyı durdurmamalı, loglanmalıdır.
- **Varyant:** Mobil · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CMN-RFID-005: Düzeltme için yeniden açma
- **İfade:** Sistem, "Çekmeceyi Açıp Düzelt"te çekmeceyi yeniden açmalı (RFID kapalı), kapanınca yeniden taramalı ve açılış öncesi taramayı (baseline) değiştirmemelidir.
- **Varyant:** Mobil · **Doğrulama:** T

## 9. Doğrulama

### 9.1 Birim (U)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-CABOP-U-001 | CABOP-002 | 2 kabin, aynı fiziksel çekmecede 3 ilaç, başka çekmecede 1 | Kuyruk kurulur | 2 job; ilk job 3 hedefli; sıralama kabin → çekmece → göz |
| TC-CLI-CABOP-U-002 | CABOP-003 | `drawerSlot.id` ve `drawerSlotId` null bir atama | Kuyruk kurulur | Atama `skipped` listesinde, uyarı logu |
| TC-CLI-CABOP-U-003 | CABOP-012 | Opened, geçersiz SKT | `canConfirm` | false |
| TC-CLI-CABOP-U-004 | CABOP-014 | Alım, kübik 2 hedef | 1. hedef kaydedildi, kapak kapanmadı | 2. kapak açılmaz; LidClosed sonrası açılır |
| TC-CLI-CABOP-U-005 | CABOP-016 | Dolum, kübik hedefte giriş yok | `confirmCurrent` | Use case çağrılmaz, sıradaki kapak |
| TC-CLI-CABOP-U-006 | CABOP-019 | Ayar kuyruk başında açık | Kuyruk sürerken ayar kapanır | Kayıt parametreleri göz başına SKT kullanmaya devam eder |
| TC-CLI-CABOP-U-007 | CABOP-031 | Kayıt use case hata döner | Çekmece kapanır | `isQueueError=true`; `continueAfterError` → job failed + sonraki job |
| TC-CLI-CABOP-U-008 | CABOP-030 | Kuyruk açık çekmecede | `requestStop` onaylanır | `isStopping`; kapanış sonrası kuyruk biter, tamamlanan job'lar korunur |
| TC-CLI-CABOP-U-009 | CMN-TRAY-001/002 | Beklenen 3, okunan 2, avadanlık itildi | LidClosed | Kayıt yok, yeniden açma komutu, `takeGiveRetryEntered=2` |
| TC-CLI-CABOP-U-010 | CMN-TRAY-002 | 0 ile itildi | `continueWithoutTakeGive` | Hedef kayıtsız tamamlanır, `confirmedTakeGiveQuantity=0` |
| TC-CLI-CABOP-U-011 | CMN-RFID-001/002 | Baseline'da çevre etiketi | Kapanış taramasında aynı etiket | `placed` sayılmaz |
| TC-CLI-CABOP-U-012 | CMN-RFID-003 | Kapanışta başka hastanın ilacı | Uzlaştırma | `isBlocking=true`, `autoCompleteAt=now+10s` |
| TC-CLI-CABOP-U-013 | CMN-RFID-004 | Kayıt başarılı, bildirim hata | Tamamla | Durum başarı; hata yalnızca logda |

### 9.2 Arayüz (W)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-CABOP-W-001 | CABOP-011 | Stage = WaitingForPull | Panel çizilir | "Çekmeceyi Çekiniz" katmanı, giriş alanları gizli |
| TC-CLI-CABOP-W-002 | CABOP-015 | LidFailed(lidSensorLost) | Panel çizilir | Yalnızca "Kapağı Kapattım", kırmızı |
| TC-CLI-CABOP-W-003 | CABOP-018 | Mod sayım, birim doz, göz başına SKT | Gövde çizilir | Tabloda sayım + SKT sütunu, ikincil sütun yok |
| TC-CLI-CABOP-W-004 | CABOP-021 | Ölçü birimli ilaç, açık şişe 60 ml | Tamamla | Onay dialogu metni miktarı içerir |
| TC-CLI-CABOP-W-005 | CABOP-031 | `failure` + `isQueueError` | Notify | "İşlem kaydedilemedi" dialogu, iki buton |
| TC-CLI-CABOP-W-006 | CABOP-010 | Kuyruk yürütülüyor | App bar menüsüne dokunulur | Navigasyon olmaz |
| TC-CLI-CABOP-W-007 | CMN-TRAY-003 | Avadanlık çekili, giriş yok | Uyarı süresi geçer | Dikkat uyarısı görünür (mevcut test) |
| TC-CLI-CABOP-W-008 | CMN-RFID-003 | Mobil anomali, engelleyen | Dialog çizilir | Yalnızca "Çekmeceyi Açıp Düzelt" + geri sayım bandı |

### 9.3 Entegrasyon (I)
| TC | Doğrular | Senaryo | Ortam |
|---|---|---|---|
| TC-CLI-CABOP-I-001 | CABOP-002, 011, 013, 014, 032 | 2 kabin; birim doz + kübik karışık dolum kuyruğu baştan sona | `HARDWARE=mock`, mock API |
| TC-CLI-CABOP-I-002 | CABOP-030, 031 | Kuyruk ortasında kayıt hatası → Sonraki Çekmeceye Geç → Durdur | mock donanım, hata enjekte eden mock API |
| TC-CLI-CABOP-I-003 | CABOP-017, CMN-TRAY-001/002 | Kilitli serum rafında alım, yanlış Al-Ver → yeniden açma → doğru değer | mock tray-lock kartı |
| TC-CLI-CABOP-I-004 | CMN-RFID-001..005 | Mobil dolum: yabancı ilaç konur → düzelt → tamamla | `RFID_REAL=false`, mock okuyucu senaryosu |

### 9.4 Saha (S)
- Birim doz derinlik açma (port ters bağlı çekmece dahil), 20 kapaklı kübikte 4/5. sütun çapraz bağlantısı, Al-Ver kartının yeniden açmada sayacı koruması, RFID 30 dBm'de çevre etiketleri.

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `param.refill.perCellMiad` | Birim doz tablosunda SKT sütunu ↔ tablo üstünde tek SKT |
| `feature.cabin.serum*` | Serum avadanlık yürütmesi, kilit ve Al-Ver şeridi |
| `feature.camera.recording` | Kuyruk başında kamera kaydı |
| `param.mobile.anomalyAutoCompleteSeconds` | Mobil engelleyen anomalide geri sayım süresi |
| `param.rfid.rssiClassify`, `param.rfid.powerDbm` | Mobil tarama doğruluğu |

## 11. Tasarım notları (Claude Design)
- Master yürütme: 3 bölge yan yana; sol ve orta yalnızca bilgi, tüm eylemler sağ panelin alt bilgisinde.
- Durum katmanı üç görsel tipte: bekleme (gösterge döner), eylem (kullanıcı bir şey yapmalı, belirgin), hata (kırmızı + buton seti). Aynı tip, mobil işlem dialogunda da kullanılmalı.
- Kübik göz kartı: büyük rozet (B2) + "Göz 3/16"; serumda "Raf 2 · A-3" ve "Göz 1/2".
- Birim doz tablosu: satır başına − değer + stepper (44 px), SKT hücresi tarih seçici.
- Al-Ver şeridi: talimat / okunuyor / eşleşti (yeşil) / yanlış (kırmızı) / yeniden açıldı / 0 ile itildi + Devam Et.
- Mobil anomali ekranı: bantlar alt alta, engelleyen olanlar üstte; geri sayım bandı belirgin.

## 12. Açık konular
- Mobil notifier'lar ADR 0001'e göre ChangeNotifier'a taşınacak; taşınınca bu doküman güncellenir.
- `TC-*` kimliklerinin `trace_report.py` tarafından sayılması (backlog).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
