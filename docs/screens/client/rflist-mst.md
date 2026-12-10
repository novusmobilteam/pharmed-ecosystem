# SCR-CLI-RFLIST-MST — Dolum Listesi

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-RFLIST-MST` |
| **Uygulama** | pharmed-client (listeyi hazırlayan ekran: `SCR-MGR-RFLIST`) |
| **Menü rotası** | `drug-refill-list` |
| **Varyant** | Master |
| **Kod** | `features/refill_list/` (`RefillListSelectionNotifier`, `RefillListExecutionNotifier`, `RefillListJobMapper`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md). Yürütme ve giriş alanları dolumla aynıdır ([`refill.md`](refill.md)).

## 1. Amaç
Manager'da atanmış ilaçlara ve stok durumuna göre hazırlanan istasyon dolum listelerinin client'ta seçilip yalnızca listedeki gözlere dolum yapılması. Liste birden çok kabine yayılabilir.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-refill-list`. Listedeki "Dolum Yapacak Kişi" bilgi amaçlıdır, erişimi kısıtlamaz.

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| `StationCabinsContext` | Dashboard | Liste istasyon kapsamlıdır, `stationId` taşır |
| `plannedQuantity` | Liste detayı | Yürütmede yalnızca bilgi çipi; girişi kısıtlamaz |
| `param.refill.perCellMiad` | Sistem parametresi | Dolumla aynı |

## 4. Akış ve ekran durumları
1. Sol: **Bekleyen / Tamamlanan** sekmeli liste kartları ("Dolum Listesi #id", Oluşturan, Oluşturulma Tarihi, Dolum Yapacak Kişi).
2. Sağ: seçili listenin tablosu: İlaç, Konum, Hedef Miktar, Doldurulan Miktar, Durum. Arama ve satır seçimi. Tamamlanan liste salt okunur.
3. "Doluma başla" → kuyruk (fiziksel çekmeceye göre; aynı ilaç birden çok çekmecede olabilir) → ortak yürütme (dolum modu + hedef miktar çipi).
4. Bitiş: listeler yeniden çekilir, aynı liste yeni durumuna göre doğru sekmede seçili kalır (kısmen tamamlandı / tamamlandı).

Durumlar: liste yok · liste seçilmedi ("Dolum Listesi Seçilmedi") · detay yükleniyor (liste değiştirildiğinde eski isteğin sonucu yok sayılır) · satır seçimi · salt okunur tamamlanan liste.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetRefillListsUseCase` | `GET /FiilingList/master/{stationId}` | Açılış, kuyruk sonu | — |
| `GetRefillListFillDetailUseCase` | `GET /FiilingList/detail/{fillingListId}` | Liste seçimi (gruplanmamış satırlar) | — |
| `RefillListRefillUseCase` | `POST /FiilingList/fiilingDetail/fill` | Hedef kaydı (`id` = liste detay satırı) | ✔ |

## 6. Donanım etkileşimi
Dolumla aynı (master çekmece, kübik, serum, kamera). Aynı istasyondaki kabinler aynı RS485 hattını paylaştığı için kabinler arası geçişte ek onay adımı yoktur.

## 7. Hata ve kenar durumları
Ortak. Ek: hızlı liste değişiminde önceki detay isteğinin sonucu yeni listenin yükleme durumunu kapatmaz.

## 8. Gereksinimler
#### SWREQ-CLI-RFLIST-001: Liste sekmeleri
- **İfade:** Sistem, istasyonun dolum listelerini Bekleyen ve Tamamlanan sekmelerinde göstermeli; tamamlanan listeleri yalnızca görüntülemeye izin vermelidir.
- **Varyant:** Master · **Parametre:** `feature.refill.list` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-RFLIST-001

#### SWREQ-CLI-RFLIST-002: Satır bazında kuyruk
- **İfade:** Sistem, kullanıcının seçtiği liste satırlarından kuyruğu fiziksel çekmece bazında kurmalıdır. Aynı ilacın farklı çekmecelerdeki satırları ayrı hedef olmalıdır.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-RFLIST-003: Hedef miktar yalnızca bilgi
- **İfade:** Sistem, listenin hedef dolum miktarını yürütmede bilgi olarak göstermeli ancak kullanıcının girdiği dolum miktarını bununla sınırlamamalıdır.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-RFLIST-004: Liste satırıyla eşleşen kayıt
- **İfade:** Sistem, her hedefin kaydını ilgili liste detay satırının kimliğiyle göndermelidir; sunucu doldurulan miktarı bu satıra işler.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-RFLIST-005: Bitiş sonrası seçimin korunması
- **İfade:** Sistem, kuyruk bitince listeleri yenilemeli ve doldurulan listeyi yeni durumuna göre doğru sekmede seçili tutmalıdır.
- **Varyant:** Master · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Senaryo / Verilen → Beklenen |
|---|---|---|---|
| TC-CLI-RFLIST-U-001 | U | 002 | Aynı ilaç 2 çekmecede → 2 job |
| TC-CLI-RFLIST-U-002 | U | 004 | Params'ta `id` = `RefillListDetail.id` |
| TC-CLI-RFLIST-U-003 | U | 005 | Bekleyen liste tümüyle doldu → Tamamlanan sekmesinde seçili |
| TC-CLI-RFLIST-U-004 | U | — | A listesi seçilip hızla B'ye geçildi; A'nın geç gelen yanıtı B'nin yükleme durumunu kapatmaz |
| TC-CLI-RFLIST-W-001 | W | 001 | Tamamlanan liste seçili → satırlarda checkbox yok, başlat butonu yok |
| TC-CLI-RFLIST-W-002 | W | 003 | Yürütmede "Hedef: 20" çipi; 25 girilebilir |
| TC-CLI-RFLIST-I-001 | I | 001–005 | 2 kabine yayılan liste, satırların bir kısmı → dolum → liste kısmen tamamlandı |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.refill.list` | Menü ve ekranın varlığı (manager'daki liste hazırlama ekranıyla birlikte) |
| `param.refill.perCellMiad` | Dolumla aynı |

## 11. Tasarım notları (Claude Design)
- İki panel: sol liste kartları (sekmeli), sağ tablo. Hedef ve Doldurulan Miktar yan yana; Durum rozetle.
- Yürütme ekranı dolumla aynı, ek olarak başlıkta hedef miktar çipi.

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
