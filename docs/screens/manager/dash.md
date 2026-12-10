# SCR-MGR-DASH — Manager Ana Ekranı

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-MGR-DASH` |
| **Uygulama** | pharmed-manager |
| **Menü rotası** | `dashboard` |
| **Kod** | `features/dashboard/` (`DashboardNotifier`, `OutOfCabinAlertNotifier`), `features/home/` (kabuk, menü) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Eczane ve yöneticiler için kurumun anlık özeti: kabinler, uygulanmamış reçeteler, yaklaşan tedaviler, ilaç hareketleri, SKT'si geçmiş malzemeler ve mobil kabinlerden gelen eksik stok bildirimlerinin onayı/reddi. App bar'daki "Kabin Dışı Malzemeler" uyarısı her ekranda görünür.

## 2. Kullanıcı ve yetki
Menü ağacı rol yetkisiyle gelir.

## 3. Girdiler ve parametreler
—

## 4. Akış ve ekran durumları
- Paneller: Kabinler (liste güncel değilse "Kabin listesi güncel değil") · UYGULANMAMIŞ REÇETELER · YAKLAŞAN TEDAVİLER · İLAÇ HAREKETLERİ · SKT GEÇMİŞ MALZEMELER (kabin/konum, miktar, SKT) · **EKSİK STOK BİLDİRİMLERİ** (saat, hasta, ilaç; **Onayla / Reddet**).
- App bar: **Kabin Dışı Malzemeler** uyarısı (order edilmiş ama istasyon kabinlerinde stoğu olmayan malzemeler); oturum açıkken periyodik yenilenir, kapanınca temizlenir.
- Kullanıcı bazlı dashboard özelleştirmesi (widget seçimi) planlı: Madde 47 (#19).

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetDashboardCabinsUseCase` | `GET /Dashboard/cabin`, `GET /Cabin` | Açılış |
| `GetDashboardUnappliedPrescriptionsUseCase` | `GET /Dashboard/prescriptionCollect`, `GET /Prescription/uncollectedPrescriptionMaster` | Açılış |
| `GetUpcomingTreatmentsUseCase` | `GET /Dashboard/upcomingTreatments` | Açılış |
| `GetDrugActivitiesUseCase` | `GET /Dashboard/materialActivity` | Açılış |
| `GetExpiringMaterialsUseCase` | `GET /Dashboard/miadDate` | Açılış |
| `GetMissingStocksUseCase` | `GET /Dashboard/mobileStockShortageReported` | Açılış |
| `ApproveMissingStockUseCase` | `POST /CabinDrawrStock/mobileStockShortageReportedApprove/{prescriptionItemId}` (idempotent) | Onayla |
| `RejectMissingStockUseCase` | `POST /CabinDrawrStock/mobileStockShortageReportedReject/{prescriptionItemId}` (idempotent) | Reddet |
| `GetOrderedNotLoadedMaterialsUseCase` | `GET /Report/orderedUnloadedMaterials` | App bar uyarısı (#315) |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Panel bazında hata/boş durum; bir panelin hatası diğerlerini etkilemez.

## 8. Gereksinimler
#### SWREQ-MGR-DASH-001: Özet paneller
- **İfade:** Sistem, kabinleri, uygulanmamış reçeteleri, yaklaşan tedavileri, ilaç hareketlerini ve SKT'si geçmiş malzemeleri ayrı panellerde göstermeli; bir panelin hatası diğerlerini engellememelidir.
- **Risk:** HAZ-A3 · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-DASH-*, SWREQ-DATA-DASH-*

#### SWREQ-MGR-DASH-002: Eksik stok onayı
- **İfade:** Sistem, mobil kabinlerden gelen eksik stok bildirimlerini listelemeli ve eczanenin her bildirimi onaylamasına ya da reddetmesine izin vermelidir; işlem tekrar korumalı olmalıdır.
- **Risk:** HAZ-A4, HAZ-014 · **Doğrulama:** T

#### SWREQ-MGR-DASH-003: Kabin dışı malzeme uyarısı
- **İfade:** Sistem, order edilmiş ancak istasyon kabinlerinde stoğu olmayan malzemeleri her ekranda görünen bir uyarıyla göstermeli, oturum açıkken periyodik yenilemeli ve oturum kapanınca temizlemelidir.
- **Kaynak:** #315 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-DASH-U-001 | U | 002 | Onayla → approve çağrısı, liste yenilenir |
| TC-MGR-DASH-U-002 | U | 003 | Çıkış → uyarı listesi boş |
| TC-MGR-DASH-W-001 | W | 001 | Bir panel hata → diğerleri çizilir |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.cabin.mobile` | Eksik stok bildirimleri paneli |
| `feature.manager.dashboardWidgets` (aday, #19) | Kullanıcı bazlı panel seçimi |

## 11. Tasarım notları (Claude Design)
Masaüstü dashboard; eksik stok bildirimleri eylem gerektiren tek panel, öne çıkmalı.

## 12. Açık konular
- #19 kullanıcı bazlı dashboard özelleştirme.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
