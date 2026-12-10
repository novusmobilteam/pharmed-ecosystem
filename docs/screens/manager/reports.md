# SCR-MGR-RPT-* — Raporlar

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | 15 rapor, `SCR-MGR-RPT-<KOD>` (tablo §4) |
| **Uygulama** | pharmed-manager |
| **Kod** | `apps/pharmed-manager/lib/features/reports/<rapor>/{notifier,view}`, `pharmed_core/features/report`, `pharmed_data/features/report` |
| **Güvenlik sınıfı** | Class B (salt okunur; klinik karar destek amaçlı değil, denetim ve izlenebilirlik) |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kurumlara hesap verebilirlik: stok hareketleri, miat, order/yükleme uyumu, boş gözler, hareketsiz malzeme, hasta envanteri, malzeme kullanımı, yetkiler, iadeler ve sıcaklık kayıtları.

## 2. Kullanıcı ve yetki
Her rapor ayrı menü öğesi; rol menü yetkisiyle açılır.

## 3. Girdiler ve parametreler
Ortak altyapı: genel tablo/sorgu (`PagedQueryParams`: sayfa, sıralama, filtre, tarih aralığı). Tarih aralığı çoğu raporda DevExtreme filtresiyle, bazılarında query parametresiyle gider (§4). Tüm raporlarda **Excel dışa aktarma** açık (`enableExcel: true`).

## 4. Rapor envanteri ve servisler
| Ekran kimliği | Rapor | Filtre | Endpoint (`GET /Report/…`) |
|---|---|---|---|
| `SCR-MGR-RPT-EXPIRED` | Miadı Dolmuş Malzemeler | istasyon | `expiredMiadDate/{stationId}` |
| `SCR-MGR-RPT-EXPDATE` | SKT'li Malzeme Listesi | istasyon | `remainingMiadDate/{stationId}` |
| `SCR-MGR-RPT-STTRANS` | İstasyon Hareketleri | tarih, sayfalı; satır → adımlar | `cabinStockTransaction`, `cabinStockTransaction/{id}/steps` |
| `SCR-MGR-RPT-UNORDLOAD` | Order'sız Yüklenen Malzemeler | tarih | `unorderedLoadedMaterials` |
| `SCR-MGR-RPT-ORDNOTLOAD` | Order'lı Yüklenmeyen Malzemeler | tarih | `orderedUnloadedMaterials` |
| `SCR-MGR-RPT-ORDLOAD` | Order'lı Yüklenen Malzemeler | tarih (query) | `orderedLoadedMaterials` |
| `SCR-MGR-RPT-EMPTYCELL` | İstasyon Boş Gözler | satır → detay | `stationEmptyCompartments`, `stationEmptyCompartments/details?cabinDesignId=` |
| `SCR-MGR-RPT-INERT` | Hareketsiz Malzemeler | tarih (query) | `inertMaterial` |
| `SCR-MGR-RPT-HOSPSTOCK` | Hastane Malzeme Listesi | istasyon | `hospitalMaterialList/{stationId}` |
| `SCR-MGR-RPT-PATINV` | Hasta Envanteri | hasta | `patientInventory/{patientId}` |
| `SCR-MGR-RPT-USAGE` | Malzeme Kullanımı | istasyon, tarih | `cabinStockMaterialCollect/{stationId}` |
| `SCR-MGR-RPT-AUTHSUM` | Yetki Listesi | satır → kullanıcı detayı | `authorizationList`, `authorizationList/{userId}` |
| `SCR-MGR-RPT-AUTHDEL` | Yetki Kırım (devredilmiş yetkiler) | istasyon, tarih (query) | `authorizationBreakdownList` |
| `SCR-MGR-RPT-REFUND` | İade Raporu (4 tür tek ekranda, #305) | tür, istasyon, tarih (query) | `patientRefundList` / `refundList` / `missingRefundList` / `pharmacyRefundList` |
| `SCR-MGR-RPT-TEMP` | İstasyon Sıcaklık Listesi | istasyon, "yalnız limit dışı" | `stationTemperatureList?stationId=&onlyOutOfRange=` |

## 5. Akış ve ekran durumları
Filtre çubuğu → tablo (yükleniyor / boş / hata / veri) → isteğe bağlı detay dialogu → Excel.

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
- Tarih aralığının iki ayrı yöntemle gönderilmesi (DevExtreme filtresi vs query) raporlar arasında tutarsız sonuç riskidir; her raporun integration testi tarih sınırını (başlangıç/bitiş günü dahil mi) doğrulamalıdır.
- `_dateOnly` kullanan raporlarda saat dilimi kaynaklı gün kayması (bkz. `param.hospital.utcOffsetMinutes`).

## 8. Gereksinimler
#### SWREQ-MGR-RPT-001: Ortak rapor davranışı
- **İfade:** Her rapor, tanımlı filtrelerle sunucudan veri almalı, sayfalama ve sıralamayı desteklemeli, yükleniyor/boş/hata durumlarını göstermeli ve tabloyu Excel olarak dışa aktarabilmelidir.
- **Risk:** HAZ-004 · **Parametre:** `feature.report.<kod>` · **Doğrulama:** T

#### SWREQ-MGR-RPT-002: Miat raporları
- **İfade:** Sistem, istasyon bazında miadı dolmuş ve miadı yaklaşan malzemeleri raporlamalıdır.
- **Risk:** HAZ-A3 · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-REPORT-EXPIRED-*, SWREQ-MGR-REPORT-EXPDATE-*

#### SWREQ-MGR-RPT-003: Stok hareketleri ve order uyumu
- **İfade:** Sistem, istasyon stok hareketlerini adım detaylarıyla; order'sız yüklenen, order'lı yüklenmeyen ve order'lı yüklenen malzemeleri; boş gözleri, hareketsiz malzemeleri, hastane malzeme listesini ve malzeme kullanımını raporlamalıdır.
- **Risk:** HAZ-004 · **Doğrulama:** T

#### SWREQ-MGR-RPT-004: Hasta envanteri
- **İfade:** Sistem, seçilen hastaya verilen reçete kalemlerini raporlamalıdır.
- **Risk:** HAZ-A1 · **Doğrulama:** T

#### SWREQ-MGR-RPT-005: Yetki raporları
- **İfade:** Sistem, kullanıcı yetki özetini kullanıcı detayıyla ve istasyon/tarih aralığındaki yetki kırımlarını (devredilmiş yetkiler) raporlamalıdır.
- **Risk:** HAZ-004 · **Doğrulama:** T

#### SWREQ-MGR-RPT-006: İade raporu
- **İfade:** Sistem, hasta iade, iade, eksik iade ve eczaneye iade listelerini tek ekranda tür seçimiyle, istasyon ve tarih aralığına göre raporlamalıdır.
- **Kaynak:** #305 · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-REPORT-REFUND-001

#### SWREQ-MGR-RPT-007: Sıcaklık raporu
- **İfade:** Sistem, istasyon kabinlerinin sıcaklık/nem kayıtlarını, isteğe bağlı olarak yalnızca limit dışı değerleri, raporlamalıdır.
- **Risk:** HAZ-A3 · **Parametre:** `feature.sensor.telemetry` · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-RPT-U-001 | U | RPT-001 | Tarih aralığı seçili → istek parametresi doğru biçimde (filtre veya query) |
| TC-MGR-RPT-U-002 | U | RPT-006 | Tür "Eksik İade" → `missingRefundList` çağrılır |
| TC-MGR-RPT-U-003 | U | RPT-007 | "Yalnız limit dışı" → `onlyOutOfRange=true` |
| TC-MGR-RPT-W-001 | W | RPT-001 | Boş cevap → boş durum; hata → hata durumu, tekrar dene |
| TC-MGR-RPT-I-001 | I | RPT-003 | Client'ta order'sız alım → UNORDLOAD raporunda görünür |
| TC-MGR-RPT-I-002 | I | RPT-001 | Tarih sınırı: bitiş günündeki kayıt her raporda dahil |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.report.<kod>` | Raporun menüde görünmesi (her rapor ayrı) |
| `feature.sensor.telemetry` | RPT-TEMP |
| `feature.intake.orderless` | Kapalıysa RPT-UNORDLOAD gizlenebilir |

## 11. Tasarım notları (Claude Design)
15 rapor tek bir "rapor şablonu"na oturur: filtre çubuğu + tablo + Excel + isteğe bağlı detay. Tasarım bu şablon üzerinden yapılmalı, rapora özel ekran çizilmemeli.

## 12. Açık konular
- Tarih filtresinin gönderim yönteminin tekleştirilmesi (backend ile).
- PDF dışa aktarma yalnız Eczane İade ekranında var; raporlarda istenip istenmediği.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
