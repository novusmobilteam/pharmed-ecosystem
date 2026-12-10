# SCR-CLI-RBOX-MST — İade Kutusu / İade Çekmecesi Boşaltma

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-RBOX-MST` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `return-box-unload` |
| **Varyant** | Master |
| **Kod** | `features/unload_drawer/` (`UnloadDrawerNotifier`, selection/execution view) |
| **Durum yönetimi** | Riverpod Notifier |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
İadelerle iade çekmecesinde ya da iade kutusunda biriken ilaçların eczane personeli tarafından boşaltılıp kaydının kapatılması.

## 2. Kullanıcı ve yetki
Menü: rol → `return-box-unload`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| `StationCabinsContext` | Açılışta iade çekmecesi olan ilk kabin görüntülenir; çekmece görüntülenen kabinden açılır |
| Mod: İade Çekmecesi / İade Kutusu | Donanımlı / donanımsız akış |

## 4. Akış ve ekran durumları
1. Kabin şeridi + segment: **İade Çekmecesi / İade Kutusu**. Liste: ilaç, miktar, İade Eden, İade Notu; arama, satır seçimi.
2. **İade Kutusu:** seçim → "Kutu Boşaltmayı Tamamla" → kayıt → liste yenilenir.
3. **İade Çekmecesi:** "Çekmece Boşaltmayı Başlat" → çekmece açılır ("İade Çekmecesi Boşaltma Devam Ediyor") → kullanıcı aldığı kalemleri işaretler → "Çekmece Boşaltmayı Tamamla" → kayıt → "Çekmeceyi kapatın" → kapanınca liste yenilenir.
4. Durdur: "Çekmece kapanacak ve boşaltma tamamlanmayacak. Devam etmek istiyor musunuz?"
5. Donanım açıkken kabin değiştirilemez.

Durumlar: kabinde iade çekmecesi yok · çekmecede/kutuda ilaç yok · seçim · çekmece aşamaları · kayıt hatası ("Boşaltma Hatası").

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetReturnDrawerMedicinesUseCase` | `GET /ReturnDrawerMaterial` | Çekmece modu listesi | — |
| `GetReturnBoxMedicinesUseCase` | `GET /ReturnBoxMaterial` | Kutu modu listesi | — |
| `UnloadReturnDrawerUseCase` | `POST /ReturnDrawerMaterial/empty` | Çekmece Boşaltmayı Tamamla | ✔ |
| `UnloadReturnBoxUseCase` | `POST /ReturnBoxMaterial/empty` | Kutu Boşaltmayı Tamamla | ✔ |

## 6. Donanım etkileşimi
Master çekmece oturumu (kübik çekmecenin iade sütunu; kapak komutu yok), kamera yok.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Kayıt hatası (çekmece açıkken) | Kuyruk hatası dialogu (devam / sonlandır) |
| Donanım hatası | Hata durumu, çekmece oturumu durdurulur |

## 8. Gereksinimler
#### SWREQ-CLI-RBOX-001: İki mod
- **İfade:** Sistem, iade çekmecesi ve iade kutusu için ayrı listeler sunmalı; iade kutusunu çekmece açmadan, iade çekmecesini çekmece açarak boşaltmalıdır.
- **Varyant:** Master · **Parametre:** `feature.cabin.returnDrawer` · **Doğrulama:** T

#### SWREQ-CLI-RBOX-002: İşaretlenen kalemlerin kaydı
- **İfade:** Sistem, iade çekmecesi boşaltmasında yalnızca kullanıcının çekmece açıkken işaretlediği kalemleri boşaltılmış olarak kaydetmeli, kayıttan sonra kapanışı beklemeli ve kapanınca listeyi yenilemelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-RBOX-003: Kabin kilidi
- **İfade:** Sistem, iade çekmecesi açıkken görüntülenen kabinin değiştirilmesine izin vermemelidir.
- **Varyant:** Master · **Risk:** HAZ-A6 · **Doğrulama:** T

#### SWREQ-CLI-RBOX-004: İade çekmecesi olmayan kabin
- **İfade:** Sistem, görüntülenen kabinde iade çekmecesi tanımlı değilse bunu belirtmeli ve çekmece boşaltmayı başlatmamalıdır.
- **Varyant:** Master · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-RBOX-U-001 | U | 001 | Kutu modu, 2 seçili → `confirmBoxUnload` → empty çağrısı 2 id, çekmece oturumu yok |
| TC-CLI-RBOX-U-002 | U | 002 | Çekmece açık, 3 kalemden 2 işaretli → kayıt 2 id; `confirmClose` |
| TC-CLI-RBOX-U-003 | U | 003 | Executing → `viewCabin(B)` → değişmez |
| TC-CLI-RBOX-W-001 | W | 004 | İade çekmecesiz kabin → "Bu kabinde iade çekmecesi tanımlı değil" |
| TC-CLI-RBOX-I-001 | I | 001–002 | Kutu boşaltma + çekmece boşaltma |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.cabin.returnDrawer` | Çekmece modu ve ekranın varlığı |

Aday: `feature.returnBox` (iade kutusu kullanılmayan kurumlar).

## 11. Tasarım notları (Claude Design)
- Segment üstte; çekmece modunda yürütme ekranı diğer işlemlerin yürütme düzeniyle uyumlu olmalı (durum katmanı, alt bilgi).
- Liste kalemlerinde iade eden kişi ve not önemli (eczacı doğrulaması için).

## 12. Açık konular
- Ekran Riverpod Notifier; ADR 0001'e göre ChangeNotifier'a taşınabilir.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
