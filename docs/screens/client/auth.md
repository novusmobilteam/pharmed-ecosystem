# SCR-CLI-AUTH / SCR-CLI-AUTH-PWD / SCR-CLI-FP — Giriş, Oturum, Şifre, Parmak İzi

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-AUTH` (giriş + oturum zaman aşımı), `SCR-CLI-AUTH-PWD` (şifre değiştir), `SCR-CLI-FP` (parmak iziyle giriş + parmak izi tanıtma), `SCR-CLI-FP-TEST` (okuyucu testi, geliştirici) |
| **Uygulama** | pharmed-client |
| **Giriş** | Uygulama açılışı; kilitli dashboard'daki "Giriş Yap"; Ayarlar › Şifre / Parmak izi |
| **Kod** | `features/auth/`, `features/change_password/`, `features/fingerprint_login/`, `features/fingerprint_enrollment/`, `features/fingerprint_test/` |
| **Durum yönetimi** | `AuthNotifier` (Riverpod Notifier), `SessionCountdownNotifier`, `FingerprintLoginNotifier` / `FingerprintEnrollmentNotifier` (ChangeNotifier) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kioskta kimin işlem yaptığını kesin belirlemek ve açık bırakılan oturumun başkası tarafından kullanılmasını önlemek. Üç giriş yolu vardır: e-posta + şifre, yönetici kartı ve parmak izi. Oturum, belirli süre etkileşim olmazsa uyarı verip kapanır.

## 2. Kullanıcı ve yetki
- Giriş sonrası istasyon yetkisi ve servis seçimi: [`svc.md`](svc.md).
- Yönetici kartıyla girişte şifre istenip istenmeyeceği sistem parametresidir (`ManageCard`).

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| Oturum süresi | `AuthConfig` (client 10 dk, uyarı 60 sn) | Zaman aşımı ve uyarı |
| `param.auth.managerCardPassword` | `SystemParameter.ManageCard` | Kartla girişte şifre |
| Parmak izi okuyucu | Cihaz (SecuGen U10 / BioMini Slim 2S / mock) | Parmak izi paneli |
| Cihaz kimliği | Uygulamanın ürettiği kalıcı UUID | Giriş isteğinde istasyon çözümü |

## 4. Akış ve ekran durumları
**Giriş ekranı:** e-posta + şifre formu, yönetici kartı okutma, altta parmak izi paneli. Durumlar: boş, gönderiliyor, hata mesajı.

**Parmak iziyle giriş:** okuyucu açılıyor → (sensörde parmak varsa) kaldırılması bekleniyor → parmak bekleniyor → sunucuda doğrulanıyor → başarılı. Art arda başarısız denemelerden sonra geri sayımlı bekleme. Uzun süre parmak gelmezse dinleme durur ("Dinle" ile yeniden). Okuyucu yoksa "kullanılamıyor" + tekrar dene.

**Oturum zaman aşımı:** etkileşim yoksa uyarı bandı ("Oturumunuz N saniye içinde kapanacak." + Devam Et). Süre dolarsa ya da sunucu 401 dönerse dashboard **kilitli** (salt okunur) gösterilir: "Oturumunuz zaman aşımı nedeniyle kapatıldı. İşlem yapmak için giriş yapın." ve app bar'da "Giriş Yap". Çekmece açıkken ya da RFID taranırken sayaç durur.

**Şifre değiştir (Ayarlar):** mevcut şifre, yeni şifre, tekrar. Başarı/hata bildirimi, form yeniden düzenlenince temizlenir.

**Parmak izi tanıtma (Ayarlar):** 3 adım:
1. Şifre doğrulama (oturumu etkilemeyen doğrulama; açık bırakılmış oturumda başkası kendi parmağını tanıtamasın).
2. KVKK aydınlatma + açık rıza (rıza zaten varsa atlanır, kayıt başarısızsa ilerlenmez).
3. Parmak seçimi; seçilen parmak için 3 okuma. Kayıtlı parmaklar listelenir, silinebilir.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `LoginUseCase` | `POST /Login/login` | E-posta + şifre |
| `LoginWithBadgeUseCase` | `POST /Login/loginManageCard` | Yönetici kartı |
| `LoginWithFingerprintUseCase` | `POST /Login/loginFingerprint` | Parmak izi şablonu (eşleştirme sunucuda) |
| Token yenileme | `POST /Login/refresh` | 401 öncesi otomatik |
| `LogoutUseCase` | — (yerel) | Çıkış |
| `ChangePasswordUseCase` | `POST /User/change-password` | Şifre değiştir |
| `WitnessUserLoginUseCase` | `POST /User/otherLogin` | Parmak izi tanıtmada şifre doğrulama |
| `GetFingerprintConsentUseCase` / `SaveFingerprintConsentUseCase` | `GET /Fingerprint/consent/{userId}` / `POST /Fingerprint/consent` | KVKK rızası |
| `GetEnrolledFingersUseCase` / `EnrollFingerprintsUseCase` / `DeleteEnrolledFingerUseCase` | `GET /Fingerprint/me`, `POST /Fingerprint/enroll`, `DELETE /Fingerprint/me/{position}` | Parmak tanıtma |

## 6. Donanım etkileşimi
Parmak izi okuyucu (SecuGen/BioMini DLL, SOUP), yönetici kartı okuyucu (klavye girişi).

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Şablon | Yalnızca bellekte, loglanmaz |
| 401 | Oturum kilitlenir, dashboard salt okunur |
| Kilitli dashboard'dan farklı kullanıcı girer | Önceki kullanıcının istasyon yetkisi devralınmaz ([`svc.md`](svc.md)) |
| TLS sertifika hatası | Bugün "Bir hata oluştu" gösteriliyor (#456) |

## 8. Gereksinimler
#### SWREQ-CLI-AUTH-001: Giriş yolları
- **İfade:** Sistem, e-posta + şifre, yönetici kartı ve parmak izi ile girişi desteklemeli; giriş hatasında sunucunun mesajını göstermelidir.
- **Varyant:** Ortak · **Parametre:** `feature.auth.fingerprint`, `param.auth.managerCardPassword` · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-AUTH-*, SWREQ-CORE-AUTH-001

#### SWREQ-CLI-AUTH-002: Oturum zaman aşımı
- **İfade:** Sistem, kullanıcı etkileşimi olmadan geçen süre oturum süresine ulaşmadan önce geri sayımlı bir uyarı göstermeli, süre dolduğunda oturumu kapatıp dashboard'u salt okunur kilitli duruma getirmelidir. Herhangi bir dokunuş sayacı sıfırlamalıdır.
- **Varyant:** Ortak · **Risk:** HAZ-009 · **Parametre:** `param.auth.clientIdleMinutes`, `param.auth.idleWarningSeconds` · **Doğrulama:** T

#### SWREQ-CLI-AUTH-003: Uzun işlemlerde sayaç
- **İfade:** Sistem, çekmece açıkken veya RFID taraması sürerken oturum sayacını durdurmalı, işlem bitince tam süreyle yeniden başlatmalıdır.
- **Varyant:** Ortak · **Risk:** HAZ-006 · **Doğrulama:** T

#### SWREQ-CLI-AUTH-004: 401'de kilit
- **İfade:** Sistem, sunucu yetkisiz yanıtı (401) aldığında oturumu kilitli duruma geçirmelidir.
- **Varyant:** Ortak · **Risk:** HAZ-009 · **Doğrulama:** T

#### SWREQ-CLI-AUTH-010: Şifre değiştirme
- **İfade:** Sistem, oturumdaki kullanıcının mevcut şifresini doğrulayarak şifresini değiştirmesine izin vermeli; yeni şifre tekrarını yalnızca form doğrulamasında kullanmalıdır.
- **Varyant:** Ortak · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-AUTH-PWD-001

#### SWREQ-CLI-FP-001: Parmak iziyle giriş
- **İfade:** Sistem, parmak izi şablonunu sunucuya göndermeli, eşleştirmeyi sunucuya bırakmalı; sensörde kalmış parmağı giriş denemesi saymamalı; art arda başarısız denemelerden sonra belirli süre dinlemeyi durdurmalı; şablonu loglamamalıdır.
- **Varyant:** Ortak · **Parametre:** `feature.auth.fingerprint` · **Risk:** HAZ-015 · **Doğrulama:** T · **Eski kimlik:** SWREQ-FP-103/104/105

#### SWREQ-CLI-FP-002: Parmak izi tanıtma
- **İfade:** Sistem, parmak izi tanıtmadan önce kullanıcının şifresini oturumu etkilemeden doğrulamalı, KVKK açık rızası kaydedilmeden parmak okumaya geçmemeli, her parmak için 3 okuma almalı ve yalnızca bu oturumda okunan parmakları tek istekte göndermelidir.
- **Varyant:** Ortak · **Kaynak:** KVKK · **Doğrulama:** T · **Eski kimlik:** SWREQ-FP-100/101/102/106

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-AUTH-U-001 | U | 002 | Oturum açık, süre − uyarı süresi geçti → countdown başlar; `onUserActivity` → iptal |
| TC-CLI-AUTH-U-002 | U | 002 | Süre doldu → `AuthLoggedOut(locked: true)` |
| TC-CLI-AUTH-U-003 | U | 003 | `pauseInactivityTimer` ×2, `resume` ×1 → sayaç durmuş kalır |
| TC-CLI-AUTH-U-004 | U | 004 | `onUnauthorized` → kilitli |
| TC-CLI-FP-U-001 | U | FP-001 | 3 başarısız eşleşme → 30 sn cooldown durumu |
| TC-CLI-FP-U-002 | U | FP-002 | Rıza kaydı hata → parmak adımına geçilmez |
| TC-CLI-AUTH-W-001 | W | 002 | Kilitli dashboard → "Giriş Yap" butonu ve kilit mesajı |
| TC-CLI-AUTH-I-001 | I | 001–004 | Giriş → zaman aşımı → kilitli dashboard → tekrar giriş |
| TC-CLI-FP-S-001 | S | FP-001/002 | Gerçek okuyucuyla tanıtma + giriş (SecuGen ve BioMini) |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.auth.fingerprint` | Parmak izi paneli ve Ayarlar › Parmak izi bölümü |
| `param.auth.clientIdleMinutes`, `param.auth.idleWarningSeconds` | Zaman aşımı süreleri |
| `param.auth.managerCardPassword` | Kartla girişte şifre |

## 11. Tasarım notları (Claude Design)
- Giriş ekranında üç yol aynı anda görünür; parmak izi paneli durum metinleriyle (yerleştirin / kaldırın / doğrulanıyor / bekleme) altta.
- Zaman aşımı uyarısı ekranı kapatmayan bir bant; kilitli dashboard ise tüm etkileşimi kapatan net bir durum.
- Parmak izi tanıtma 3 adımlı sihirbaz; KVKK metni okunabilir uzunlukta, onay kutusu + devam.

## 12. Açık konular
- #456: TLS sertifika hatası kullanıcıya genel hata olarak gösteriliyor.
- Parmak izi eşleştirme servisleri backend'de tamamlanana kadar sahada doğrulanamaz.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
