# SCR-MGR-AUTH / SCR-MGR-SETTINGS / SCR-MGR-MAIL — Giriş, Ayarlar, Mail Tercihleri

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-MGR-AUTH` (giriş modalı, oturum, şifre değiştir), `SCR-MGR-SETTINGS` (Ayarlar: Genel, Reçete, Kabin, Görünüm, Debug), `SCR-MGR-MAIL` (Mail Tercihleri, rota `mailPreference`) |
| **Uygulama** | pharmed-manager (Windows masaüstü, fare/klavye) |
| **Kod** | `features/auth/`, `features/change_password/`, `features/settings/`, `features/mail_preference/` |
| **Durum yönetimi** | Provider + ChangeNotifier |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
- **Giriş:** manager kullanıcısının e-posta + şifreyle girişi, oturum süresi, şifre değiştirme.
- **Ayarlar:** kurumun sistem parametrelerinin (`SystemParameter`) yönetimi ve görünüm/dil.
- **Mail Tercihleri:** rol bazında e-posta bildirim tercihleri.

## 2. Kullanıcı ve yetki
Menü ağacı rol yetkisine göre gelir. Ayarlar üst çubuktan açılır; sistem parametresi değişikliği tüm kurumu etkiler.

## 3. Girdiler ve parametreler
| Sistem parametresi (anahtar) | Ayarlar etiketi | Katalog |
|---|---|---|
| `CollectOrderTime` | Order Listeleme Zaman Aralığı (saat) | `param.intake.collectOrderTimeHours` |
| `WasteDescrutionTime` | Fire/İmha Süresi (saat) | `param.waste.windowHours` |
| `WasteOrderMayItFall` | Fire Order Yenilensin mi? | `param.waste.returnsToOrder` |
| `MiadDate` | İlaç dolum esnasında birim doz çekmecelerde her bölme için ayrı miad tarihi girilebilsin | `param.refill.perCellMiad` |
| `ManageCard` | Yönetici kartı girişinde şifre istensin | `param.auth.managerCardPassword` |
| (yok) | Reçete Erişilebilirlik Süresi (dakika), Reçete Ayarları bölümünde | Henüz bağlı değil (§12) |

## 4. Akış ve ekran durumları
- **Giriş modalı:** e-posta, şifre, dil seçimi. Giriş sonrası menüler çekilir.
- **Oturum:** zaman aşımı uyarısı ("Devam Et"), süre dolunca giriş modalı yeniden açılır.
- **Ayarlar dialogu:** sol bölüm listesi (Genel · Reçete Ayarları · Kabin Ayarları · Görünüm · Debug yalnızca debug build), sağda form. Parametre değişikliği tek tek kaydedilir.
- **Mail Tercihleri:** rol listesi ve tercih tablosu.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `LoginUseCase` | `POST /Login/login` | Giriş |
| Token yenileme | `POST /Login/refresh` | Otomatik |
| `GetFilteredMenusUseCase` | `GET /Menu/user/{userId}` | Giriş sonrası |
| `ChangePasswordUseCase` | `POST /User/change-password` | Şifre değiştir |
| `GetSystemParametersUseCase` | `GET /SystemParameter` | Ayarlar açılışı |
| `UpdateSystemParametersUseCase` | `PUT /SystemParameter/{id}` | Parametre kaydı |
| `GetMailPreferencesUseCase` | `GET /EmailSendingPreferences` (+ `/{id}`, `PUT /{userId}`, `POST`) | Mail tercihleri |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Servis hatası: mesaj; parametre formu eski değere döner.

## 8. Gereksinimler
#### SWREQ-MGR-AUTH-001: Giriş ve oturum
- **İfade:** Sistem, e-posta + şifre ile girişi desteklemeli, oturum süresi dolmadan uyarı göstermeli, süre dolduğunda oturumu kapatmalı ve yalnızca kullanıcının yetkili menülerini göstermelidir.
- **Varyant:** — · **Risk:** HAZ-009 · **Parametre:** `param.auth.managerIdleMinutes` · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-AUTH-*, SWREQ-DATA-AUTH-*

#### SWREQ-MGR-AUTH-002: Şifre değiştirme
- **İfade:** Sistem, oturumdaki kullanıcının mevcut şifresini doğrulayarak şifresini değiştirmesine izin vermelidir.
- **Doğrulama:** T

#### SWREQ-MGR-SETTINGS-001: Sistem parametreleri
- **İfade:** Sistem, yetkili kullanıcının §3'teki sistem parametrelerini görüntülemesine ve değiştirmesine izin vermeli; değişiklik sunucuya kaydedildikten sonra client'lar parametreyi bir sonraki okumada almalıdır.
- **Risk:** HAZ-A8 · **Parametre:** tümü (admin panel konsepti: hangi parametrenin kurumca değiştirilebileceği) · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-SETTINGS-001

#### SWREQ-MGR-MAIL-001: Mail tercihleri
- **İfade:** Sistem, rol bazında e-posta bildirim tercihlerinin görüntülenmesine ve güncellenmesine izin vermelidir.
- **Kaynak:** Madde 55 (#22) · **Parametre:** `feature.manager.mailPreference` · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-PREFERENCE-001

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-AUTH-U-001 | U | AUTH-001 | Süre doldu → çıkış, giriş modalı |
| TC-MGR-SETTINGS-U-001 | U | SETTINGS-001 | `MiadDate` değiştir → `PUT /SystemParameter/{id}` doğru değerle |
| TC-MGR-SETTINGS-W-001 | W | SETTINGS-001 | Release build → Debug bölümü yok |
| TC-MGR-SETTINGS-I-001 | I | SETTINGS-001 | Manager'da `MiadDate` kapat → client dolum ekranında tek SKT |

## 10. Parametrelenebilir özellikler
Bu ekran K2 kurum politikasının (admin panel konsepti §3) bugünkü düzenleme yeridir. Kontrol Merkezi devreye girince yalnızca `institutionEditable` işaretli parametreler burada düzenlenebilir kalmalı, diğerleri salt okunur gösterilmelidir.

## 11. Tasarım notları (Claude Design)
- Manager masaüstü, fare/klavye: client'tan daha yoğun düzen olabilir, tablo bileşenleri ayrıdır.
- Ayarlarda her parametrenin altında ne işe yaradığı ve hangi ekranı etkilediği yazmalı.

## 12. Açık konular
- "Reçete Ayarları" bölümündeki Reçete Erişilebilirlik Süresi alanı bir parametreye bağlı değil (değişiklik kaydedilmiyor).
- "Kabin Ayarları" bölümü şu an Görünüm ekranını gösteriyor (yer tutucu).
- Oturum süresi manager'da iki yerde farklı tanımlı (10 ve 60 dk).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
