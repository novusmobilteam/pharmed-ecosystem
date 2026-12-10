# SCR-CLI-CABDES — Kabin Dizayn (ve Kamera Kurulumu)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-CABDES` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `cabin-design` (dialog olarak açılır) |
| **Kod** | `features/cabin_design/` (`CabinDesignNotifier`, `CameraFormNotifier`, paneller: kabin listesi, temel ayarlar, çekmece detayı, serum yerleşimi, mobil düzen, yeni kabin, kamera formu) |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
İstasyondaki kabinlerin fiziksel yapısının yazılımdaki karşılığını yönetmek: kabin ekleme/düzenleme, çekmece taraması, çekmece yer değiştirme ve değiştirme, iade çekmecesi işaretleme, serum raf/avadanlık yerleşimi, bağımsız serum kabini kapakları, mobil çekmece düzeni ve kabinlere hizmet eden IP kameralar. Burada yapılan her değişiklik diğer tüm kabin ekranlarını etkiler.

## 2. Kullanıcı ve yetki
Menü: rol → `cabin-design` (saha teknisyeni / yetkili personel).

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| İstasyonun kabinleri | `GET /Station/currentStation/…` | Kabin listesi |
| Yönetim kartı adresi, COM port | Kullanıcı | Yeni kabin / bağlantı değişikliği |
| Atama ve stok kayıtları | Sunucu | Çekmece değiştirme ve serum kapak silme kısıtları |

## 4. Akış ve ekran durumları
- **Kabin listesi (sol):** istasyondaki kabinler, aktif/pasif durumu, "Kabin Ekle".
- **Seçili kabin:** temel ayarlar (ad, tip, yönetim kartı adresi, COM port; düzenle/kaydet/iptal), kabin görseli, çekmece detayı.
- **Çekmece işlemleri (master):**
  - **Yer değiştir:** kaynak çekmeceyi seç → görselden hedefi seç → kaydet. Yalnızca birim doz ve kübik çekmeceler; serum sabit. Adres fiziksel yuvaya bağlı kalır.
  - **Tekrar tara:** bağlantı değiştiyse yeni bağlantıyla tarar, değişmediyse aynı adreste tipi değişen çekmeceleri bulur ("değişiklik bulunamadı" durumu). Bekleyen yer değiştirmeyle birlikte yapılamaz.
  - **Çekmece değiştirme:** farklı tipte çekmece takılması yalnızca o çekmecede atama/stok yoksa kaydedilir.
  - **İade çekmecesi:** kübik çekmeceyi iade çekmecesi olarak işaretle/kaldır.
- **Serum yerleşimi:** 3 raf; raf tipi avadanlıklı (küçük 1, orta 2, büyük 4 alan; en çok 8 alan) ya da Açık Raf; elektromıknatıs kilidi; Al-Ver. Kayıtlı yerleşim okunmadan düzenleme yapılamaz.
- **Bağımsız serum kabini:** kapak sayısı (en çok 4), kapak ekleme. Atanmış ilacı olan kapak kaldırılamaz; son kapak kaldırılırsa kabin de silinir.
- **Mobil düzen:** çekmece seçimi, satır başına göz sayısı, satır ekle/kaldır, çekmece ekle/kaldır (en çok 5), değişiklikleri geri al.
- **Yeni kabin:** ad, tip, yönetim kartı adresi → adres doğrulama → çekmece taraması → kabin oluşturma → tasarım kaydı.
- **Kamera:** ağdaki kameraları bul (SADP) ya da IP'yi elle gir → fabrika ayarındaysa yönetici şifresi belirle → kayıt hesabı → (istenirse) IP değişikliği → görüntü doğrulama → kaydet. Bir kamera birden çok kabine hizmet edebilir; bir kabin en çok bir kameraya atanır. "Bağlantıyı Yeniden Kur", sil.
- **Kapanış:** kalıcı değişiklik yapıldıysa dashboard'daki istasyon/kabin verisi yenilenir.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetCurrentStationUseCase` | `GET /Station/currentStation/{macAddress}` | Açılış |
| `GetCabinVisualizerDataUseCase` | `GET /CabinDesign/cabin/{id}`, `/CabinDesign/cabinDrawr/{slotId}`, `/CabinDesign/drawCabinMobile/{id}`, `/CabinDrawr/serum/details` | Kabin seçimi |
| `GetMedicineAssignmentsUseCase` / `GetBedAssignmentsUseCase` | `GET /CabinDrawrQuantity/cabin/{id}` / `GET /CabinMobileDrawrQuantity/currentStation` | Değiştirme/silme kısıtları |
| `ScanCabinUseCase` | — (RS485) | Tara / yeni kabin |
| `CreateCabinUseCase` | `POST /Cabin`, `PUT /Station/macAddress/{stationId}?macAddress=…` | Yeni kabin |
| `UpdateCabinUseCase` | `PUT /Cabin/{id}` | Temel ayarlar, aktif/pasif |
| `SaveCabinDesignUseCase` | `POST` / `PUT /CabinDesign/bulk` | Tarama sonrası tasarım |
| `ChangeDrawerPositionUseCase` | `PUT /CabinDesign/changePosition` | Yer değiştir |
| `SetReturnDrawerUseCase` | `PUT /CabinDesign/updateReturnDrawer/{id}?isReturnDrawerHere=…` | İade çekmecesi |
| `GetSerumLayoutUseCase` / `SaveSerumLayoutUseCase` | `GET /CabinDrawr/serum/details`, `POST` / `PUT /CabinDrawr/serum` | Serum yerleşimi |
| `AddSerumLidsUseCase` / `RemoveSerumLidUseCase` | `POST /CabinDesign/bulk` / `DELETE /CabinDesign/{id}`, `DELETE /Cabin/{id}` | Bağımsız serum kapakları |
| `UpdateMobileCabinLayoutUseCase` | `PUT /CabinDesign/mobileBulk` | Mobil düzen |
| Kamera | Yerel depo (kamera tanımı) + güvenli depo (DPAPI, kayıt hesabı şifresi) | Kamera formu |

## 6. Donanım etkileşimi
RS485 tarama (yönetim kartı, birim doz, kübik T/Z kartları, serum kartı); IP kamera (SADP keşfi, ISAPI etkinleştirme, RTSP görüntü doğrulama).

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Atamalı çekmecenin tipini değiştirme | Kaydedilmez, kullanıcı önce boşaltıp atamaları silmeli |
| Serum yerleşimi okunamadı | Düzenleme kapalı |
| Kamera kurulum adımı hata | O adımda durur; tekrar denendiğinde tamamlanan adımlar atlanır |
| `changePosition` yalnızca sırayı değiştiriyor | Adresin de değişmesi backend bekliyor (#101) |

## 8. Gereksinimler
#### SWREQ-CLI-CABDES-001: Tarama ile tasarım
- **İfade:** Sistem, kabin tasarımını yönetim kartı taramasından oluşturmalı; tekrar taramada bağlantı değişikliğini ve aynı adreste tipi değişen çekmeceleri ayırt etmeli ve değişiklikleri kullanıcı onaylayınca kaydetmelidir.
- **Varyant:** Master · **Risk:** HAZ-010, HAZ-013 · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-CLI-CABIN-DESIGN-001, SWREQ-UI-CABIN-DESIGN-*

#### SWREQ-CLI-CABDES-002: Yer değiştirme ve değiştirme kısıtları
- **İfade:** Sistem, yalnızca birim doz ve kübik çekmecelerin yer değiştirmesine izin vermeli; farklı tipte çekmece değişimini yalnızca çekmecede atama ve stok kaydı yoksa kaydetmelidir.
- **Varyant:** Master · **Kaynak:** #101 · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-CABDES-003: Serum yerleşimi
- **İfade:** Sistem, serum raflarını avadanlıklı (alan kapasitesi 8) veya Açık Raf olarak tanımlamaya, raf kilidi ve Al-Ver ayarına izin vermeli; kayıtlı yerleşim okunmadan düzenlemeye izin vermemelidir.
- **Varyant:** Master · **Parametre:** `feature.cabin.serum*` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-CABIN-SERUM-*, SWREQ-DATA-CABIN-SERUM-*

#### SWREQ-CLI-CABDES-004: Bağımsız serum kapakları
- **İfade:** Sistem, bağımsız serum kabinine en çok 4 kapak tanımlanmasına izin vermeli, atanmış ilacı olan kapağın kaldırılmasını engellemeli ve son kapak kaldırılırsa kabinin de silineceğini bildirmelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-CABDES-005: Mobil düzen
- **İfade:** Sistem, mobil kabinde en çok 5 çekmece ve çekmece başına satır/göz düzeni tanımlanmasına, bekleyen değişikliklerin geri alınmasına izin vermelidir.
- **Varyant:** Mobil · **Kaynak:** #408 · **Doğrulama:** T

#### SWREQ-CLI-CABDES-006: Kamera kurulumu
- **İfade:** Sistem, IP kamerayı uygulama içinden bulup etkinleştirmeli, yalnızca canlı izleme yetkili ve şifresi uygulamanın ürettiği bir hesapla kaydetmeli, bu şifreyi güvenli depoda tutmalı ve yönetici şifresini hiçbir yere kaydetmemeli ve loglamamalıdır. Bir kabin en çok bir kameraya atanmalıdır.
- **Varyant:** Ortak · **Kaynak:** #330 · **Risk:** HAZ-016 · **Parametre:** `feature.camera.recording` · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-CAM-056/060

#### SWREQ-CLI-CABDES-007: Değişiklik sonrası yenileme
- **İfade:** Sistem, dizayn ekranında kalıcı bir değişiklik yapıldıysa ekran kapanınca dashboard'daki istasyon ve kabin verisini yenilemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-013 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-CABDES-U-001 | U | 001 | Aynı bağlantı, 3. adreste tip değişti → `changedDrawers` 1 |
| TC-CLI-CABDES-U-002 | U | 002 | Serum çekmece → `canSwap=false` |
| TC-CLI-CABDES-U-003 | U | 002 | Atamalı çekmecede tip değişimi → kaydet hata |
| TC-CLI-CABDES-U-004 | U | 003 | 4 + 4 + 1 alan → kaydedilmez (8'i aşar) |
| TC-CLI-CABDES-U-005 | U | 005 | 6. çekmece ekleme → engellenir |
| TC-CLI-CABDES-U-006 | U | 006 | Kayıt sırasında yönetici şifresi log ve depoya yazılmaz |
| TC-CLI-CABDES-U-007 | U | 007 | Değişiklik sayacı > 0 → kapanışta yenileme |
| TC-CLI-CABDES-I-001 | I | 001 | Mock kabinde yeni kabin ekleme akışı |
| TC-CLI-CABDES-S-001 | S | 001, 006 | Gerçek kabinde tarama + Hikvision kamera kurulumu |

Not: `cabin_design_notifier.dart` 1.300+ satır. Birim testlerin çoğu, saf hesaplamanın ayrı sınıflara çıkarılmasına (#354) bağlıdır.

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.cabin.serum`, `.openShelf`, `.trayLock`, `.takeGive` | Serum paneli ve seçenekleri |
| `feature.cabin.mobile` | Mobil düzen paneli |
| `feature.cabin.returnDrawer` | İade çekmecesi anahtarı |
| `feature.camera.recording` | Kamera bölümü |

## 11. Tasarım notları (Claude Design)
- Dialog içinde üç sütun: kabin listesi, kabin görseli, detay paneli (seçime göre: temel ayarlar / çekmece / serum / mobil / kamera).
- Yer değiştirme modunda görsel üzerinde hedef seçimi açıkça yönlendirilmeli; iptal her zaman görünür.
- Kamera kurulumu adım adım ilerleme ve hangi adımda hata olduğunu göstermeli.

## 12. Açık konular
- #101: yer değiştirmede adresin de değişmesi backend tarafında bekliyor.
- #489: birim doz port yönü (`isPortReversed`) kabin dizaynına ayar olarak eklenebilir.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
