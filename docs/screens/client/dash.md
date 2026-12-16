# SCR-CLI-DASH — Ana Ekran (Dashboard)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-DASH` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `dashboard` (uygulamanın ana kabuğu; diğer tüm ekranlar bunun içinde açılır) |
| **Kod** | `features/dashboard/` (`DashboardNotifier`, `DashboardScreen`, `dashboard_route_content`, app bar, paneller, uyarı dialogları) |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kioskun ana ekranı ve tüm ekranların kabuğu. Kullanıcının yetkili olduğu menüleri, yaklaşan tedavileri, ilaç hareketlerini, kabin durumunu ve kabin telemetrisini gösterir. İlgilenilmesi gereken durumlar için app bar uyarıları sunar. Kabin işlem ekranlarına `StationCabinsContext` sağlar.

## 2. Kullanıcı ve yetki
- Menü ağacı sunucudan kullanıcıya göre gelir (`/Menu/user/{id}`); yalnızca yetkili menüler görünür.
- Oturum kilitliyken dashboard salt okunurdur ([`auth.md`](auth.md)).
- Kabin işlemi yürütülürken navigasyon kilitlidir ([`cabop.md`](cabop.md) SWREQ-CLI-CABOP-010).

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| Cihaz kimliği, kurulumdaki kabin | Yerel kurulum kaydı | İstasyon ve kabinlerin çözümü |
| Kabin tipi (master / mobil) | Kurulum | Hangi uyarıların çekileceği, ekran varyantları |
| İkincil veri yenileme aralığı | Kod (300 sn) | Uyarıların ve panellerin tazeliği |

## 4. Akış ve ekran durumları
- **Yükleme iki fazlı:** birincil veri (menüler, güncel istasyon, kabin görsel verisi), ardından ikincil veri (paneller ve uyarılar). İkincil veri periyodik yenilenir.
- **App bar (C12):** logo (ana sayfaya döner) · istasyon · **Ana Sayfa / Menü** sekmeleri; sağda sayılı uyarı çipleri, sistem durumu ("Sistem normal" / "Dikkat gerektiren durum var" / "Sunucuya bağlanılamıyor"), saat ve kullanıcı menüsü (Ayarlar, Çıkış Yap). Kabin işlemi sürerken sekmelerin yerine "Menü kilitli · işlem sürüyor".
- **Menü sayfası (C02):** kullanıcıya göre süzülmüş menü ağacı gruplar hâlinde (grup adı + sayı) büyük kartlarla; mobil kabinde mobil olmayan menüler pasif.
- **Uyarılar** (boşsa görünmez):
  - Okutulmayan karekodlar → dialog, oradan karekod okutma
  - Kabin tutarsızlıkları (yalnızca mobil) → [`excess-mob.md`](excess-mob.md)
  - SKT'si yaklaşan stoklar (14 gün) → liste dialogu
  - Kabin dışı malzemeler (order'ı olup istasyonda stoğu olmayan) → liste dialogu
- **Ana sayfa (C01):** okutulmayan karekod varsa en üstte uyarı bandı ("Şimdi okut"). Sol: aktif istasyon + servis ("Servis değiştir"), kabin durumu listesi (kabin başına doluluk yüzdesi, kritik göz sayısı, bağlantı), ortam koşulları (ısı/nem/akü). Orta: hızlı işlemler (kullanıcının yetkili olduğu alım/dolum/sayım/boşaltma/iade), yaklaşan tedaviler (saat sırasıyla; gecikmiş / "n dk kaldı" / sırada; ilk tedavi 60 dk içindeyse satır yanıp söner; vadesi gelmişte "Al" → alım; "Tümü" ayrıntılı panel). Sağ: uygulanmamış reçeteler (ilk 3 + "n kalem daha"), ilaç aktiviteleri ("Tümü" → İlaç Aktivite ekranı). Paneller veri gelene kadar iskelet gösterir.
- **Ekran içeriği:** seçili menünün rotasına göre ekran açılır; tanımsız rota için "Sayfa bulunamadı".

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetFilteredMenusUseCase` | `GET /Menu/user/{userId}` | Birincil |
| `GetCurrentStationUseCase` | `GET /Station/currentStation/{macAddress}` | Birincil |
| `GetCabinVisualizerDataUseCase` | `GET /CabinDesign/cabin/{cabinId}`, `/CabinDesign/cabinDrawr/{slotId}`, `/CabinDesign/drawCabinMobile/{cabinId}`, `/CabinDrawr/serum/details` | Birincil (kabin başına) |
| `GetUpcomingTreatmentsUseCase` | `GET /Dashboard/upcomingTreatments` | İkincil |
| `GetDrugActivitiesUseCase` | `GET /Dashboard/materialActivity` | İkincil |
| `GetDashboardUnappliedPrescriptionsUseCase` | `GET /Dashboard/prescriptionCollect`, `GET /Prescription/uncollectedPrescriptionMaster` | İkincil |
| `GetUnreadQrcodesUsecase` | `GET /Dashboard/unReadQrCode` | İkincil (uyarı) |
| `ScanQrCodeUseCase` | `POST /Prescription/detail/collectQrCodes` | Uyarı dialogunda okutma |
| `GetExpiringStocksUseCase` | `GET /CabinDrawrStock/expirationDate/14` | İkincil (uyarı) |
| `GetOrderedNotLoadedMaterialsUseCase` | `GET /Report/orderedUnloadedMaterials` | İkincil (uyarı) |
| `GetMobileExcessStocksUseCase` | `GET /CabinDrawrStock/mobileExcessStock` | İkincil, yalnızca mobil |

## 6. Donanım etkileşimi
Kabin telemetrisi (sensör okuma), kabin bağlantı durumu.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Birincil veri hatası | Boş durum + tekrar dene |
| İkincil veri hatası | Panel kendi boş/hata durumunu gösterir, dashboard çalışmaya devam eder |
| Bağlantı havuzu zaman aşımı | Birincil/ikincil ayrımı bunun için yapıldı |
| Yanlış COM port | Dashboard açılırken donma (#327, açık) |

## 8. Gereksinimler
#### SWREQ-CLI-DASH-001: Yetkili menüler
- **İfade:** Sistem, yalnızca sunucunun kullanıcıya döndürdüğü menüleri göstermeli ve tanımsız bir rota için "Sayfa bulunamadı" göstermelidir.
- **Varyant:** Ortak · **Risk:** HAZ-004 · **Parametre:** `feature.*` (kurum filtresi, admin panel konsepti §3.1) · **Doğrulama:** T

#### SWREQ-CLI-DASH-002: İki fazlı yükleme
- **İfade:** Sistem, menü, istasyon ve kabin verisini ikincil verilerden önce yüklemeli; ikincil verilerin hatası ana ekranın kullanılmasını engellememelidir.
- **Varyant:** Ortak · **Doğrulama:** T

#### SWREQ-CLI-DASH-003: Uyarılar
- **İfade:** Sistem, okutulmayan karekod, SKT'si 14 gün içinde dolacak stok ve kabin dışı malzeme durumlarını (mobilde ayrıca fazla stok tutarsızlığını) app bar uyarısı olarak göstermeli; uyarıyı veri boşken gizlemeli ve periyodik olarak yenilemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A3, HAZ-A9 · **Parametre:** `param.ui.expiringSoonDays` · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-DASH-ALERT-001/002, SWREQ-UI-DASH-QR-001

#### SWREQ-CLI-DASH-004: Yaklaşan tedavi
- **İfade:** Sistem, ilk yaklaşan tedavi 60 dakika içindeyse yaklaşan tedaviler panelini dikkat çekici biçimde göstermeli, değilse paneli gizlemelidir.
- **Varyant:** Ortak · **Doğrulama:** T

#### SWREQ-CLI-DASH-005: İstasyon bağlamı
- **İfade:** Sistem, kabin işlem ekranlarına istasyondaki tüm kabinlerin görsel verisini tek bağlamda (`StationCabinsContext`) sağlamalıdır.
- **Varyant:** Ortak · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-DASH-U-001 | U | 002 | İkincil veri hata → birincil state sağlam |
| TC-CLI-DASH-U-002 | U | 003 | Boş SKT listesi → `hasExpiringAlert=false` |
| TC-CLI-DASH-U-003 | U | 004 | İlk tedavi 75 dk sonra → panel null |
| TC-CLI-DASH-W-001 | W | 001 | Bilinmeyen rota → "Sayfa bulunamadı" |
| TC-CLI-DASH-W-002 | W | 003 | Okutulmayan karekod var → rozet; dokunma → dialog |
| TC-CLI-DASH-I-001 | I | 001–005 | Giriş → dashboard → menüden alım ekranı → geri |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.*` | Menü ağacının kurum filtresi |
| `feature.mobile.excessStockResolve` | Tutarsızlık uyarısı |
| `feature.intake.qrMandatory` | Okutulmayan karekod uyarısı |
| `feature.sensor.telemetry` | Telemetri paneli |
| `param.ui.expiringSoonDays` | SKT uyarı eşiği (bugün 14 gün sabit) |

Aday: `param.dashboard.refreshSeconds` (bugün 300 sn sabit).

## 11. Tasarım notları (Claude Design)
- Dashboard ilk bakışta "şimdi ne yapmalıyım" sorusunu cevaplamalı: yaklaşan tedavi ve uyarılar en üstte.
- Uyarı rozetleri sayılı; her biri kendi dialoguna açılır.
- Kilitli (salt okunur) dashboard görsel olarak açıkça ayrışmalı.

## 12. Açık konular
- İkincil veri yenileme yorumu 30 sn diyor, kod 300 sn kullanıyor; doğru değer netleşmeli.
- #327: yanlış COM portta dashboard açılırken donma (P0, açık).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
