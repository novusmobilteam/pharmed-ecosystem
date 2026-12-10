# Manager stok ve eczane operasyon ekranları

ASSIGN · TEMP · STSTOCK · STSTOCK-DATA · RFLIST · INCONS · QR · REFUND · REFUND-DRAWER · REDIR

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-MGR-ASSIGN` (Kabin Atama), `SCR-MGR-TEMP` (Kabin Sıcaklık), `SCR-MGR-STSTOCK` (İstasyon Stok Listesi), `SCR-MGR-STSTOCK-DATA` (Kabin İçi Malzemeler), `SCR-MGR-RFLIST` (Dolum Listesi), `SCR-MGR-INCONS` (Tutarsızlıklar), `SCR-MGR-QR` (Okutulmayan Karekodlar), `SCR-MGR-REFUND` (Eczane İade), `SCR-MGR-REFUND-DRAWER` (Çekmece / İade Kutusu iadeleri), `SCR-MGR-REDIR` (Yönlendirilen Order'lar, rota yok) |
| **Uygulama** | pharmed-manager |
| **Kod** | `features/{assignment,cabin_temperature,station_stock_list,station_stock_data,refill_list,inconsistency,unscanned_barcodes,refund,directed_orders}/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Eczanenin kabinleri uzaktan yönettiği ekranlar: kabine ilaç atama ve eşikler, sıcaklık/nem limitleri, istasyon stoğu, dolum listesi hazırlama, RFID/sayım tutarsızlıklarının çözümü, okutulmayan karekodların takibi, kabinden eczaneye iadelerin onayı.

## 2. Kullanıcı ve yetki
Eczane rolleri; menü yetkisiyle.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| İstasyon / kabin seçimi | Tüm ekranlarda kapsam |
| Atamada min / kritik / maks | Client dashboard uyarıları, RFLIST önerilen miktar |
| Sıcaklık/nem limitleri (iç/dış) | Client sensör alarmları |
| RFLIST aday tipi (min/kritik/maks) | Önerilen miktar = eşik − stok |

## 4. Akış ve ekran durumları
- **ASSIGN:** istasyon → kabin → görselleştirici; göz seç → ilaç + min/kritik/maks ata/düzenle/sil. Master (`CabinDrawrQuantity`) ve mobil (`CabinMobileDrawrQuantity`) ayrı.
- **TEMP:** istasyondaki kabinler × limit formu.
- **STSTOCK:** istasyon stoğu (master ve mobil), yazdır. **STSTOCK-DATA:** tek kabinin içindeki malzemeler.
- **RFLIST:** sekmeler Bekleyen / Tamamlanan / İptal Edilen. Form: istasyon → azalan malzemeler (tip filtresi) → miktar düzelt → oluştur/düzenle; durum değiştir, iptal, yazdır. Client'ta "Dolum Listesi" ile açılır.
- **INCONS:** tüm tutarsızlıklar; detay dialogu fotoğraflı; "Çözüldü".
- **QR:** istasyona göre Okutulan / Silinen / Okutulmayan; okutulmayanı sil, uyarıyı aç/kapat, toplu karekod topla.
- **REFUND:** onay bekleyen ve onaylanmış eczane iadeleri; onayla ya da gerekçeyle sil; "Eczane İade Raporu" PDF. **REFUND-DRAWER:** çekmeceye ve iade kutusuna yapılan iadeler.
- **REDIR:** kod var, menüde rota yok.

## 5. Servisler
| Ekran | Endpoint |
|---|---|
| ASSIGN | `GET /Station`, `GET /Cabin/station/{id}`, `CabinDrawrQuantity` CRUD, `CabinMobileDrawrQuantity` CRUD |
| TEMP | `GET /CabinTemperatureControl/stationCabinList/{stationId}`, `POST /CabinTemperatureControl` |
| STSTOCK | `GET /CabinDrawrStock/stock/{stationId}`, `GET /CabinDrawrStock/mobileStock/{stationId}` |
| STSTOCK-DATA | `GET /CabinDrawrQuantity/cabinInMaterials/{cabinId}`, `GET /CabinMobileDrawrQuantity/cabin/{cabinId}` |
| RFLIST | `GET /FiilingList/master/{stationId}`, `GET …/detail/{id}`, `GET …/decreasingQuantityMaterial`, `POST …/detail/create/{stationId}`, `PUT …/{id}/detail/edit/{stationId}`, `PUT …/status/{id}`, `POST …/cancel/{id}` |
| INCONS | `GET /CabinDrawrStock/allInconsistency`, `PUT /CabinDrawrStock/inconsistencySolve` (idempotent) |
| QR | `GET /Prescription/detail/unReadQrCodeByStation/{id}`, `…/readQrCode`, `…/QrCodeDelete`, `DELETE …/unreadqrcode/{id}`, `PUT …/unReadQrCodeWarning/{id}`, `POST …/collectQrCodes` |
| REFUND | `GET /RefundWasteDescrutionTransaction/refundApprovelPharmacy/{stationId}`, `…/refundApprovedPharmacy/{stationId}`, `POST …/approve/{id}` (idempotent), `POST …/delete` |
| REFUND-DRAWER | `GET …/refundDrawr`, `GET …/refundReturnBox` |

> Not: `FiilingList`, `Drawr`, `Descrution`, `Approvel` yazımları backend sözleşmesidir; düzeltilmemelidir.

## 6. Donanım etkileşimi
Yok (uzaktan). Yazıcı: STSTOCK ve RFLIST yazdırma.

## 7. Hata ve kenar durumları
- Atamada aynı göze ikinci ilaç: sunucu reddeder.
- RFLIST: tamamlanan liste düzenlenemez; iptal geri alınamaz.

## 8. Gereksinimler
#### SWREQ-MGR-ASSIGN-001: Kabin atama ve eşikler
- **İfade:** Sistem, master ve mobil kabin gözlerine ilaç atanmasına, atamanın kaldırılmasına ve göz bazında minimum, kritik ve maksimum miktarların tanımlanmasına izin vermelidir.
- **Risk:** HAZ-A1 · **Parametre:** `feature.cabin.mobile` · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-ASSIGN-*, SWREQ-DATA-CABINASSIGNMENT-*

#### SWREQ-MGR-TEMP-001: Sıcaklık/nem limitleri
- **İfade:** Sistem, istasyondaki her kabin için iç/dış sıcaklık ve nem alt/üst limitlerinin tanımlanmasına izin vermelidir.
- **Risk:** HAZ-A3 · **Parametre:** `feature.sensor.telemetry` · **Doğrulama:** T

#### SWREQ-MGR-STSTOCK-001: İstasyon stoğu
- **İfade:** Sistem, istasyon ve kabin bazında master ve mobil stoku listelemeli ve yazdırmalıdır.
- **Doğrulama:** T

#### SWREQ-MGR-RFLIST-001: Dolum listesi
- **İfade:** Sistem, istasyonun eşiğin altına düşen malzemelerinden seçilen eşik tipine göre önerilen miktarla (eşik − stok) dolum listesi oluşturulmasına, düzenlenmesine, durumunun değiştirilmesine, iptaline ve yazdırılmasına izin vermelidir.
- **Parametre:** `feature.refill.list` · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-REFILL-*

#### SWREQ-MGR-INCONS-001: Tutarsızlık çözümü
- **İfade:** Sistem, kabin stok tutarsızlıklarını varsa fotoğrafıyla göstermeli ve çözüldü olarak işaretlenmesine izin vermelidir; çözüm isteği idempotent olmalıdır.
- **Risk:** HAZ-A1, HAZ-010 · **Parametre:** `feature.manager.inconsistency` · **Doğrulama:** T

#### SWREQ-MGR-QR-001: Okutulmayan karekodlar
- **İfade:** Sistem, istasyon bazında okutulan, silinen ve okutulmayan karekodları listelemeli; okutulmayan kaydın silinmesine, uyarısının açılıp kapatılmasına ve toplu karekod toplanmasına izin vermelidir.
- **Parametre:** `feature.manager.qrTracking` (aday) · **Doğrulama:** T

#### SWREQ-MGR-REFUND-001: Eczane iade onayı
- **İfade:** Sistem, eczaneye gelen iadelerin onaylanmasına ya da gerekçeyle silinmesine izin vermeli, çekmece ve iade kutusu iadelerini ayrı listelemeli ve iade raporunu PDF olarak üretmelidir. Onay isteği idempotent olmalıdır.
- **Risk:** HAZ-A2, HAZ-010 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-RFLIST-U-001 | U | RFLIST-001 | stok 3, min 10 → tip "min" → önerilen 7 |
| TC-MGR-RFLIST-U-002 | U | RFLIST-001 | stok ≥ eşik → aday listesinde yok |
| TC-MGR-ASSIGN-U-001 | U | ASSIGN-001 | min > maks → form geçersiz (doğrulanmalı) |
| TC-MGR-INCONS-U-001 | U | INCONS-001 | Çözüldü → liste yenilenir, kayıt düşer |
| TC-MGR-REFUND-U-001 | U | REFUND-001 | Gerekçesiz sil → buton pasif |
| TC-MGR-RFLIST-I-001 | I | RFLIST-001 | Liste oluştur → client "Dolum Listesi"nde görünür |
| TC-MGR-ASSIGN-I-001 | I | ASSIGN-001 | Göze ilaç ata → client master dolumda göz seçilebilir |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.cabin.mobile` | ASSIGN/STSTOCK'ta mobil sekmeler |
| `feature.sensor.telemetry` | TEMP menüsü |
| `feature.refill.list` | RFLIST menüsü |
| `feature.manager.inconsistency` | INCONS menüsü |
| `feature.manager.qrTracking` (aday) | QR menüsü |
| `feature.returnBox` | REFUND-DRAWER'da iade kutusu listesi |

## 11. Tasarım notları (Claude Design)
ASSIGN, client'taki kabin görselleştiricisinin aynısını kullanır; eşik alanları göz kartında görünmeli.

## 12. Açık konular
- REDIR ekranının menüye bağlanıp bağlanmayacağı kararı.
- ASSIGN'da min ≤ kritik ≤ maks sırası istemcide doğrulanıyor mu kontrol edilmeli.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
