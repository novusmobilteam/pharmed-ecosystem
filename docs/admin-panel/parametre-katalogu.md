# Kurum Parametre Kataloğu (taslak)

- **Durum:** Taslak (#485). Parti 2–4'te ekran dokümanlarının §10 bölümleri yazıldıkça genişletilir ve düzeltilir. Uygulama aşamasında makine okunur `katalog.yaml`'a taşınır.
- **Konsept:** [`konsept.md`](konsept.md)
- **Kolonlar:**
  - **Katman:** K1 kurum kapsamı (yalnızca biz) / K2 kurum politikası.
  - **Kurum değiştirebilir:** K2 parametresini kurum yöneticisi manager'dan değiştirebilir mi?
  - **Risk:** `Y` yüksek (güvenlik kontrolünü kapatabilir, çift onay gerekir), `O` orta, `D` düşük.
  - **Bugün:** Değerin bugün nereden geldiği. `sabit` = kodda sabit.

> Anahtar biçimi: `feature.<alan>.<ad>` (açık/kapalı modül), `param.<alan>.<ad>` (değer). `<ad>` camelCase. Anahtar yayınlandıktan sonra **yeniden adlandırılmaz**. Kaldırılan anahtar katalogda "kaldırıldı" olarak kalır.

---

## 1. Modüller — K1 (`feature.*`)

### 1.1 Kabin ve donanım

| Anahtar | Açıklama | Varsayılan | Bağımlılık | Risk | Bugün | Etkilenen ekranlar |
|---|---|---|---|---|---|---|
| `feature.cabin.master` | İlaç Bazlı (master) kabin desteği | açık | — | D | Kabin kartının cevabı | Tüm `*-MST`, `SCR-CLI-CABDES`, `SCR-MGR-ASSIGN` |
| `feature.cabin.mobile` | Hasta Bazlı (mobil) kabin desteği, RFID | kapalı | — | D | Kabin kartının cevabı | Tüm `*-MOB`, `SCR-CLI-EXCESS-MOB` |
| `feature.cabin.serum` | Serum kabini / serum bölmesi | kapalı | `feature.cabin.master` | D | Kabin kartının cevabı | Master kabin işlemleri, kabin dizaynı |
| `feature.cabin.serum.openShelf` | Açık Raf (avadanlıksız, çok ilaçlı raf) | kapalı | `feature.cabin.serum` | D | Raf tanımı | Kabin dizaynı, atama, dolum, sayım, boşaltma |
| `feature.cabin.serum.trayLock` | Avadanlık elektromıknatıs kilidi | kapalı | `feature.cabin.serum` | O | Raf tanımı (K3) | Master kabin işlemleri, kabin dizaynı, hw-test |
| `feature.cabin.serum.takeGive` | Al-Ver (+/- tuşlu sayaç) doğrulaması | kapalı | `feature.cabin.serum.trayLock` | O | Raf + ilaç ayarı (K3/K6) | Alım, iade (master) |
| `feature.cabin.returnDrawer` | İade çekmecesi (kübik son sütun) ve İade Kutusu/Çekmecesi Boşaltma ekranı | açık | `feature.cabin.master` | D | Kabin dizaynı | `SCR-CLI-RBOX-MST`, iade (çekmeceye iade) |
| `feature.camera.recording` | Kabin işlemlerinin kamera kaydı + manager'da izleme | kapalı | — | D | Kabin dizaynında kamera tanımı | Tüm donanımlı kabin işlemleri, `SCR-CLI-CABDES`, `SCR-MGR-CAM` |
| `feature.auth.fingerprint` | Parmak izi ile giriş ve kayıt | kapalı | — | O | Okuyucu varlığı | `SCR-CLI-AUTH`, `SCR-CLI-FP` |
| `feature.printer.receipt` | Termal yazıcı ve işlem fişi | kapalı | — | D | Yazıcı ayarı (cihaz) | Alım, iade, fire/imha, kabin stok, `SCR-CLI-PRN` |
| `feature.patient.barcode` | Hasta barkodu (manager'da basım, client'ta okutma) | kapalı | — | D | — | Hasta seçimi, `SCR-MGR-HOSP` |
| `feature.sensor.telemetry` | Kabin ısı/nem/akü izleme ve ısı raporları | açık | — | D | Sensör varlığı | `SCR-CLI-DASH`, `SCR-MGR-TEMP`, `SCR-MGR-RPT-TEMP` |

### 1.2 Kabin işlemleri

| Anahtar | Açıklama | Varsayılan | Bağımlılık | Risk | Bugün | Etkilenen ekranlar |
|---|---|---|---|---|---|---|
| `feature.refill.list` | Manager'da hazırlanan dolum listeleri ve client'ta listeden dolum | kapalı | `feature.cabin.master` | D | Menü yetkisi | `SCR-CLI-RFLIST-MST`, `SCR-MGR-RFLIST` |
| `feature.destruction.cabinStock` | Kabin stoğundan imha | açık | `feature.cabin.master` | O | Menü yetkisi | `SCR-CLI-DESTR-MST` |
| `feature.waste` | Alınmış ilaç için fire/imha | açık | — | O | Menü yetkisi | `SCR-CLI-WASTE-*` |
| `feature.mobile.excessStockResolve` | Mobil kabinde fazla stok tutarsızlığını client'tan çözme | açık | `feature.cabin.mobile` | D | — | `SCR-CLI-EXCESS-MOB`, dashboard uyarısı |

### 1.3 Alım (intake)

| Anahtar | Açıklama | Varsayılan | Bağımlılık | Risk | Bugün | Etkilenen ekranlar |
|---|---|---|---|---|---|---|
| `feature.intake.orderless` | Order'sız alım (istasyon/kullanıcı izniyle) | kapalı | — | Y | İstasyon `drugStatus` (K3) + kullanıcı `isNotOrdered` (K5) | `SCR-CLI-INTAKE-*` |
| `feature.intake.free` | Serbest İlaç | kapalı | — | Y | Acil hasta yetkisi | `SCR-CLI-INTAKE-MST` |
| `feature.intake.urgentPatient` | Acil hasta oluşturma ve Acil Hasta Sonlandır ekranı | kapalı | — | O | İstasyon + kullanıcı `canCreateEmergencyPatient` | `SCR-CLI-INTAKE-MST`, `SCR-CLI-URGENT` |
| `feature.intake.equivalent` | Stoksuz kalemde muadil önerisi | açık | — | O | sabit | `SCR-CLI-INTAKE-MST` |
| `feature.intake.redirect` | Başka istasyona yönlendirme ve yönlendirilmiş order'lar | kapalı | — | O | sabit | `SCR-CLI-INTAKE-MST`, `SCR-CLI-REDIR`, `SCR-MGR-REDIR` |
| `feature.intake.overdue` | Zamanı geçmiş ilacı alma yetkisi + gerekçe dialogu | kapalı | — | O | Kullanıcı `canCollectOverdueMedication` (K5) | `SCR-CLI-INTAKE-MST`, `SCR-MGR-USER` |
| `feature.intake.qrMandatory` | Karekodlu ilaçta alımda karekod okutma | açık | — | Y | İlaç `isQrCode` (K6) | `SCR-CLI-INTAKE-MST`, `SCR-CLI-QR`, `SCR-MGR-QR` |
| `feature.refund.qrMandatory` | Alımda okutulan karekodun iadede zorunlu okutulması | açık | `feature.intake.qrMandatory` | Y | sabit | `SCR-CLI-REFUND-MST` |
| `feature.witness` | Şahit gerektiren ilaçlarda şahit girişi | açık | — | **Y** | İlaç bayrağı + istasyon kuralı | Alım, fire/imha |

### 1.4 Manager modülleri

| Anahtar | Açıklama | Varsayılan | Bağımlılık | Risk | Etkilenen ekranlar |
|---|---|---|---|---|---|
| `feature.hbys.integration` | Hasta, yatış ve reçete HBYS'den gelir. Kapalıysa manager'da elle kayıt yapılır | açık | — | O | `SCR-MGR-HOSP`, `SCR-MGR-RX` |
| `feature.manager.kit` | Kit tanımları ve kit alımı | kapalı | — | D | `SCR-MGR-KIT`, kullanıcı `kitPurchase` |
| `feature.manager.mailPreference` | Mail bildirim tercihleri | açık | — | D | `SCR-MGR-MAIL` |
| `feature.manager.inconsistency` | Tutarsızlık yönetimi | açık | — | O | `SCR-MGR-INCONS` |
| `feature.report.<kod>` | Her rapor ayrı anahtar (`expired`, `stTrans`, `patInv` …) | açık | — | D | `SCR-MGR-RPT-*` |

## 2. Parametreler — K2 (`param.*`)

| Anahtar | Açıklama | Tip / aralık | Varsayılan | Kurum değiştirebilir | Risk | Bugün |
|---|---|---|---|---|---|---|
| `param.intake.collectOrderTimeHours` | Order detay listelemede ± saat aralığı | int 1–24 | backend değeri | ✔ | O | `SystemParameter.CollectOrderTime` |
| `param.waste.windowHours` | Alımdan sonra fire/imha yapılabilecek süre (± saat) | int 1–72 | backend değeri | ✔ | O | `SystemParameter.WasteDescrutionTime` |
| `param.waste.returnsToOrder` | Fire yapılan malzeme order'a tekrar düşsün mü | bool | backend değeri | ✔ | O | `SystemParameter.WasteOrderMayItFall` |
| `param.refill.perCellMiad` | Birim dozda göz başına SKT (kapalıysa tek SKT) | bool | açık | ✔ | O | `SystemParameter.MiadDate` |
| `param.auth.managerCardPassword` | Yönetici kartıyla girişte şifre istensin mi | bool | açık | — | **Y** | `SystemParameter.ManageCard` |
| `param.auth.clientIdleMinutes` | Client oturum zaman aşımı | int 2–30 | 10 | ✔ | Y | sabit (`AuthConfig`) |
| `param.auth.managerIdleMinutes` | Manager oturum zaman aşımı | int 5–120 | 60 | ✔ | O | sabit (`AuthConfig`; manager'da 10 ve 60 olmak üzere iki tanım var, Parti 4'te netleşecek) |
| `param.auth.idleWarningSeconds` | Zaman aşımı uyarısının süresi | int 15–120 | 60 | ✔ | D | sabit |
| `param.mobile.anomalyAutoCompleteSeconds` | Engelleyici RFID anomalisinde otomatik tamamlama süresi | int 5–60 | 10 | — | O | sabit (#467) |
| `param.rfid.powerDbm` | Mobil kabin RFID okuyucu gücü | int 20–33 | 30 | — | O | sabit |
| `param.rfid.rssiClassify` | Kapalı çekmece taramasında RSSI ile kabin içi/dışı ayrımı | bool | açık | — | O | `--dart-define RFID_RSSI_CLASSIFY` |
| `param.ui.expiringSoonDays` | SKT'si yaklaşan eşiği (gün) | int 7–180 | 30 / 14 | ✔ | O | sabit: liste rengi 30 gün (`CabinAssignmentListView`), dashboard uyarısı ve SKT Yaklaşanlar ekranı 14 gün (uç nokta yolunda) |
| `param.camera.retentionDays` | Yerel kamera kayıtlarının saklama süresi | int 1–30 | 7 | — | D | sabit (`RecordingConfig`) |
| `param.camera.uploadEnabled` | Kayıtların backend'e yüklenmesi | bool | açık | — | D | `--dart-define RECORDING_UPLOAD_ENABLED` |
| `param.log.uploadEnabled` | Logların backend'e gönderimi | bool | açık | — | O | `--dart-define LOG_UPLOAD_ENABLED` |
| `param.hospital.utcOffsetMinutes` | Hastane saat dilimi | int | 180 | — | O | `--dart-define HOSPITAL_UTC_OFFSET_MINUTES` |
| `param.l10n.languages` | Kullanılabilir diller | liste ⊆ {tr, en, fr} | [tr, en, fr] | — | D | sabit |
| `param.l10n.default` | Varsayılan dil | enum | tr | ✔ | D | Cihaz ayarı |

## 3. Katalogda yer alıp paket dışında kalanlar (K3–K6)

Bu ayarlar kurum verisidir ve manager'da kalır. Katalogda yalnızca **hangi K1 anahtarına bağlı olduklarını** göstermek için listelenir: K1 kapalıysa manager bu alanları gizler.

| Ayar | Katman | Yer | Bağlı K1 |
|---|---|---|---|
| İstasyon `drugStatus` / `medicalConsumableStatus` (order'lı/order'sız) | K3 | Manager → İstasyon | `feature.intake.orderless` |
| İstasyon `canCreateEmergencyPatient` | K3 | Manager → İstasyon | `feature.intake.urgentPatient` |
| Raf kilidi / Al-Ver / raf tipi | K3 | Client → Kabin Dizayn | `feature.cabin.serum.*` |
| Kamera tanımı | K3 | Client → Kabin Dizayn | `feature.camera.recording` |
| Kullanıcı `isNotOrdered` | K5 | Manager → Kullanıcı | `feature.intake.orderless` |
| Kullanıcı `canCollectOverdueMedication` | K5 | Manager → Kullanıcı | `feature.intake.overdue` |
| Kullanıcı `canCreateEmergencyPatient` | K5 | Manager → Kullanıcı | `feature.intake.urgentPatient` |
| Kullanıcı `kitPurchase` | K5 | Manager → Kullanıcı | `feature.manager.kit` |
| Kullanıcı `isWitnessedStationEntry` ("Şahitli istasyon girişi"; client'taki etkisi Parti 3'te doğrulanacak) | K5 | Manager → Kullanıcı | `feature.witness` (varsayım) |
| İlaç `isQrCode` | K6 | Manager → İlaç | `feature.intake.qrMandatory` |
| İlaç şahit bayrağı, sayım tipi (yok/normal/kör), doz düşürülebilirlik | K6 | Manager → İlaç | `feature.witness` / — |

## 4. Ekran dokümanlarından gelen adaylar

Ekran dokümanları yazılırken önerildi; kurum talebi olmadan kataloğa alınmaz.

| Aday anahtar | Açıklama | Kaynak doküman |
|---|---|---|
| `param.census.defaultMode` | Master sayımın varsayılan modu (bugün İlaç Bazlı) | `screens/client/census.md` |
| `param.refund.allowedTypes` | Kurumda kullanılan iade tipleri | `screens/client/refund.md` |
| `param.waste.allowedTypes` | Kurum yalnızca fire ya da yalnızca imha kullanıyorsa | `screens/client/waste.md` |
| `feature.returnBox` | İade kutusu (donanımsız) kullanımı | `screens/client/rbox-mst.md` |
| `param.dashboard.refreshSeconds` | Dashboard ikincil veri yenileme aralığı (bugün 300 sn; yorum 30 sn diyor) | `screens/client/dash.md` |
| `param.excess.resolveRole` | Fazla stok çözümünün belirli role bağlanması | `screens/client/excess-mob.md` |
| `feature.manager.qrTracking` | Okutulmayan karekod takibi (manager QR ekranı) | `screens/manager/stock.md` |

## 5. Açık noktalar

- `feature.cabin.master` / `feature.cabin.mobile` bugün kabin kartının cevabına göre belirleniyor (yazılım seçimi değil). Kurum paketi bu durumda bir **izin** olarak çalışır: kapalı tipte bir kabin taranırsa kurulum reddedilir.
- `feature.witness` ve `feature.intake.qrMandatory` gibi yüksek riskli anahtarların kapatılması, mevzuat (kontrollü ilaç, İTS) açısından kurum bazında incelenmelidir. Varsayılanları açık kalmalıdır.
- Parti 2–4'te her ekranın §10 bölümünde bulunan yeni adaylar bu tabloya eklenecektir.
