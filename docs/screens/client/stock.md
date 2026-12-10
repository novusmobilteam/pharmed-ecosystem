# SCR-CLI-STOCK-MST / SCR-CLI-STOCK-MOB — Kabin Stok

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-STOCK-MST`, `SCR-CLI-STOCK-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `cabin-stock` |
| **Kod** | `features/cabin_stock/master/` (+ `receipts/cabin_stock_receipt.dart`), `features/cabin_stock/mobile/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Salt okunur stok görünümü. Master'da istasyondaki tüm kabinlerin göz stokları ve çıktı alma. Mobilde hasta bazında kabindeki ilaçlar.

## 2. Kullanıcı ve yetki
Menü: rol → `cabin-stock`.

## 3. Girdiler ve parametreler
`StationCabinsContext` (master), mobil kabin kimliği (mobil).

## 4. Akış ve ekran durumları
### Master
- Sol: kabin şeridi + iç yerleşim (yalnızca bilgi). Sağ: stok listesi (ilaç, konum, mevcut/maks, stok seviyesi, SKT), kabin filtresi, arama.
- **Çıktı al**: kabin filtresi uygulanmış, arama **uygulanmamış** listeyi fişe basar (ilaç, konum, mevcut/maks). Liste boşken veya yüklenirken pasif.

### Mobil
- Hasta listesi (yatak atamalarından) → hastanın kabinde duran kalemleri (yalnızca "alım bekliyor" durumundakiler) → kalem detayı.

Durumlar: yükleniyor · liste boş ("Bu kabine atanmış ilaç yok") · arama sonucu boş · hata.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant |
|---|---|---|---|
| `GetStationAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterials` | Açılış | M |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | B |
| `GetPatientPrescriptionHistoryUseCase` | `GET /Prescription/prescriptionByPatientId/{patientId}` | Hasta seçimi | B |

## 6. Donanım etkileşimi
Termal yazıcı (master çıktı).

## 7. Hata ve kenar durumları
Yazıcı hatası bildirilir.

## 8. Gereksinimler
#### SWREQ-CLI-STOCK-001: İstasyon geneli stok
- **İfade:** Sistem, istasyondaki tüm kabinlerin göz stoklarını kabin filtresi ve aramayla listelemeli, kabin yerleşimini yalnızca bilgi olarak göstermelidir.
- **Varyant:** Master · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-CABINSTOCK-001

#### SWREQ-CLI-STOCK-002: Stok çıktısı
- **İfade:** Sistem, stok çıktısına kabin filtresi uygulanmış ancak arama uygulanmamış tüm atamaları ekrandaki sırayla basmalıdır.
- **Varyant:** Master · **Parametre:** `feature.printer.receipt` · **Doğrulama:** T · **Eski kimlik:** SWREQ-PRN-102

#### SWREQ-CLI-STOCK-010: Mobil hasta stoğu
- **İfade:** Sistem, mobil kabinde seçili hastanın kabinde duran (alım bekleyen) kalemlerini listelemelidir.
- **Varyant:** Mobil · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-STOCK-U-001 | U | 002 | Filtre Kabin A + arama "para" → `filteredStocks` Kabin A'nın tümü |
| TC-CLI-STOCK-U-002 | U | 010 | Reçete kalemlerinden yalnızca `purchasePending` listelenir |
| TC-CLI-STOCK-W-001 | W | 002 | Liste boş → çıktı butonu pasif |
| TC-CLI-STOCK-I-001 | I | 001–002 | 2 kabin, filtre + çıktı (`PRINTER_MOCK`) |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.printer.receipt` | Çıktı butonu |
| `param.ui.expiringSoonDays` | SKT renk eşiği |

## 11. Tasarım notları (Claude Design)
- Seçim ekranı düzeninin salt okunur sürümü; aynı liste bileşeni, seçim kutuları yok.

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
