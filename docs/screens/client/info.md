# İstasyon Bilgi Ekranları — SKT Yaklaşanlar, Okutulmayan Karekodlar, İstasyon Envanteri, İlaç Hareketleri, Stok Hareketleri

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-CLI-EXPIRY` (`expiring-materials`), `SCR-CLI-QR` (`unscanned-barcodes`), `SCR-CLI-INV` (`station-inventory`), `SCR-CLI-ACTIVITY` (`drug-activity`), `SCR-CLI-MOVE` (`stock-movements`) |
| **Uygulama** | pharmed-client |
| **Kod** | `features/expiring_items/`, `features/unscanned_barcodes/`, `features/inventory/` (+ `receipts/inventory_receipt.dart`), `features/drug_activity/`, `features/stock_movement/` |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
İstasyon düzeyinde salt okunur görünümler. Tek eylem içeren ekran Okutulmayan Karekodlar'dır: alımda okutulmamış kutuların sonradan okutulması.

| Ekran | Ne gösterir |
|---|---|
| SKT Yaklaşanlar | SKT'si 14 gün içinde dolacak kabin stokları |
| Okutulmayan Karekodlar | Oturumdaki kullanıcının istasyonda okutmadığı karekodlar; satırdan karekod okutma |
| İstasyon Envanteri | İstasyondaki tüm atamalar; fiş çıktısı (ilaç adı + barkod metni) |
| İlaç Hareketleri | İstasyondaki ilaç hareketleri listesi |
| Stok Hareketleri | Manager "İstasyon Hareketleri" raporunun grafiksel hali: KPI şeridi, zaman çizelgesi (gün/saat gruplu çubuk), hareket tipi halka grafiği, en çok hareket gören malzemeler, kabin dağılımı |

## 2. Kullanıcı ve yetki
Menü: rol → ilgili rota.

## 3. Girdiler ve parametreler
| Parametre | Ekran | Etkisi |
|---|---|---|
| SKT eşiği (14 gün, sabit) | EXPIRY | Liste kapsamı |
| Tarih aralığı: Bugün / Son 7 gün / Son 30 gün / Özel | MOVE | Sunucudan yeniden çekilir |
| Hareket tipi ve kabin filtresi | MOVE | İstemcide uygulanır (dokunuşta istek yok) |

## 4. Akış ve ekran durumları
- Tablolar: yükleniyor · boş · hata · liste.
- QR: satırda "Okut" → ortak karekod dialogu → gönderildiyse liste yenilenir.
- INV: başlıkta "Çıktı al" (liste boşken pasif).
- MOVE: tek günlük aralıkta saatlik, daha uzunda günlük gruplama; tip renkleri tüm grafiklerde aynı.

## 5. Servisler
| Use case | Endpoint | Ekran |
|---|---|---|
| `GetExpiringStocksUseCase` | `GET /CabinDrawrStock/expirationDate/14` | EXPIRY |
| `GetUnscannedBarcodesUseCase` | `GET /Prescription/detail/unReadQrCodeCurrentStation` | QR |
| `ScanQrCodeUseCase` | `POST /Prescription/detail/collectQrCodes` | QR |
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | INV |
| `GetCurrentStationDrugActivityUseCase` | `GET /Prescription/detail/materialActivityCurrentStation` | ACTIVITY |
| `GetStationTransactionsUseCase` | `GET /Report/cabinStockTransaction` | MOVE |

## 6. Donanım etkileşimi
Termal yazıcı (INV), barkod okuyucu (QR).

## 7. Hata ve kenar durumları
Ağ hatası: boş durum. Karekod gönderim hatası: dialog açık kalır.

## 8. Gereksinimler
#### SWREQ-CLI-EXPIRY-001: SKT yaklaşan stoklar
- **İfade:** Sistem, istasyondaki SKT'si belirlenen gün sayısı içinde dolacak kabin stoklarını listelemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A3 · **Parametre:** `param.ui.expiringSoonDays` · **Doğrulama:** T

#### SWREQ-CLI-QR-001: Sonradan karekod okutma
- **İfade:** Sistem, kullanıcının alımda okutmadığı karekodları listelemeli ve satır bazında ortak karekod dialoguyla okutup göndermesine izin vermelidir; gönderimden sonra listeyi yenilemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-A9 · **Parametre:** `feature.intake.qrMandatory` · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-QRSCAN-001

#### SWREQ-CLI-INV-001: İstasyon envanteri ve çıktısı
- **İfade:** Sistem, istasyondaki tüm atamaları listelemeli ve çıktıya filtre uygulanmamış tüm satırları tablodaki sırayla (ilaç adı ve barkod metni) basmalıdır.
- **Varyant:** Ortak · **Parametre:** `feature.printer.receipt` · **Doğrulama:** T · **Eski kimlik:** SWREQ-PRN-101

#### SWREQ-CLI-ACTIVITY-001: İlaç hareketleri
- **İfade:** Sistem, istasyondaki ilaç hareketlerini salt okunur listelemelidir.
- **Varyant:** Ortak · **Doğrulama:** T

#### SWREQ-CLI-MOVE-001: Stok hareket grafikleri
- **İfade:** Sistem, seçilen tarih aralığındaki istasyon stok hareketlerini manager İstasyon Hareketleri raporuyla aynı veri kaynağından almalı; hareket tipi ve kabin filtrelerini istemcide uygulamalı; tek günlük aralıkta saatlik, daha uzun aralıkta günlük gruplamalıdır.
- **Varyant:** Ortak · **Doğrulama:** T (özet hesabı saf Dart: `stock_movement_summary.dart`) · **Eski kimlik:** — (kodda "SWREQ-XXX (atanacak)")

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-QR-U-001 | U | QR-001 | Dialog `submitted` → `fetch` çağrılır; `cancelled` → çağrılmaz |
| TC-CLI-INV-U-001 | U | INV-001 | Arama uygulanmış ekran → fiş tüm satırlar |
| TC-CLI-MOVE-U-001 | U | MOVE-001 | Bugün aralığı → saatlik kova; 7 gün → günlük |
| TC-CLI-MOVE-U-002 | U | MOVE-001 | Tip filtresi değişimi → yeni istek yok |
| TC-CLI-MOVE-W-001 | W | MOVE-001 | Veri yok → kart içi boş durum |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `param.ui.expiringSoonDays` | EXPIRY kapsamı (bugün 14 sabit, sunucu yolunda) |
| `feature.intake.qrMandatory` | QR ekranının anlamı |
| `feature.printer.receipt` | INV çıktısı |

## 11. Tasarım notları (Claude Design)
- Liste ekranları aynı tablo bileşeni (dokunmatik, büyük satır).
- Stok Hareketleri bir dashboard: üstte tarih segmentleri + filtre çipleri, KPI şeridi, altında grafik kartları. Renkler hareket tipine sabit.

## 12. Açık konular
- Stok Hareketleri kodunda SWREQ "atanacak"; bu dokümanla SWREQ-CLI-MOVE-001 atandı.
- SKT eşiği istemcide 14 (uç noktada) ve 30 (liste rengi) olarak iki farklı yerde sabit; kurum parametresine bağlanmalı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
