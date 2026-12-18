# SCR-CLI-SETTINGS / SCR-CLI-PRN — Ayarlar ve Yazıcı

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-SETTINGS`, `SCR-CLI-PRN` (Ayarlar › Yazıcı) |
| **Uygulama** | pharmed-client |
| **Giriş** | Kullanıcı menüsü › Ayarlar |
| **Kod** | `features/settings/` (`SettingsNotifier`), `features/printer_settings/` (`PrinterSettingsNotifier`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kullanıcı ve cihaz ayarları: dil, şifre değiştirme, parmak izi tanıtma, yazıcı kurulumu ve (yalnızca test sürümünde) test kabini seçimi. Ayrıca sistem parametrelerini sunucudan çekip diğer ekranlara sağlar.

## 2. Kullanıcı ve yetki
Oturumdaki her kullanıcı. "Debug" bölümü yalnızca test cihazı kimliğiyle çalışan PC/mock build'lerde görünür; gerçek kabinde kabin tipi değiştirilemez.

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| Sistem parametreleri | `GET /SystemParameter` | `MiadDate` → `isPerCellMiadEnabledProvider` (dolum, sayım) |
| Dil | Yerel önbellek | TR / EN / FR |
| Yazıcı ayarı | Yerel (cihaz) | Bağlantı türü (USB / COM), port, baud (varsayılan 9600, gelişmiş bölümde) |
| Kabinin RS485 portu | Kurulum | Yazıcı listesinde gösterilmez |

## 4. Akış ve ekran durumları
Ayarlar, dashboard'da üst barın altında açılan bir sayfadır (kullanıcı menüsü › Ayarlar; Claude Design C03/C04): başlıkta geri düğmesi ve "Ayarlar · Bu istasyona özel ayarlar", solda bölüm listesi, sağda bölüm içeriği. Bölümler: **Görünüm** (dil seçenekleri, hemen uygulanır) · **Şifre** ([`auth.md`](auth.md); başarı/hata bandı) · **Parmak izi** ([`auth.md`](auth.md); kayıtlı parmaklar tarih ve "Sil" ile, "Yeni parmak tanıt") · **Yazıcı** · **Debug**.

**Yazıcı:**
1. Kayıtlı ayar yoksa bağlantı türü USB gelir; tek USB yazıcı bağlıysa kendiliğinden seçilir.
2. Birden çok USB yazıcıda kullanıcı seçer. COM seçeneğinde kabinin RS485 portu listelenmez.
3. **Test fişi** formdaki (henüz kaydedilmemiş) ayarla basılır.
4. **Kaydet**. Mock yazıcıda test fişi PNG önizleme olarak kaydedilir.
5. Görünüm (C03): başlıkta "Kaydedildi / Kaydedilmedi" durumu; adım göstergesi (Yazıcıyı seç → Test fişi → Kaydet); solda bağlantı türü (USB · COM · Windows yazıcısı) ve bağlı yazıcılar seçilebilir kutular olarak (yenile düğmesiyle), COM'da baud "Gelişmiş" kutusunda; sağda test fişi önizlemesi ve sonuç bandı; altta test fişi / yazıcıyı kaldır / kaydet (başarılı testten sonra "Fiş düzgün çıktı, kaydet").

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetSystemParametersUseCase` | `GET /SystemParameter` | Ayarlar açılışı; kabin işlem ekranlarına girişte yenileme |
| `GetCabinsUseCase` | `GET /Cabin`, `GET /Dashboard/cabin` | Debug kabin listesi |

## 6. Donanım etkileşimi
Termal yazıcı (EM5820, USB yazıcı sınıfı veya COM, ESC/POS).

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Sistem parametresi çekilemedi | Son bilinen değer; elle yenileme |
| Yazıcı bulunamadı | Liste boş, test fişi pasif |
| Yanlışlıkla kabin portu seçimi | Engellenir (listede yok) |

## 8. Gereksinimler
#### SWREQ-CLI-SETTINGS-001: Dil
- **İfade:** Sistem, arayüz dilini TR/EN/FR arasında değiştirmeye izin vermeli, seçimi cihazda saklamalı ve bağlamsız çevirilerin de yeni dili kullanmasını sağlamalıdır.
- **Varyant:** Ortak · **Parametre:** `param.l10n.languages`, `param.l10n.default` · **Doğrulama:** T · **Eski kimlik:** SWREQ-UI-SETTINGS-002 (kısmen)

#### SWREQ-CLI-SETTINGS-002: Sistem parametreleri
- **İfade:** Sistem, sistem parametrelerini sunucudan çekmeli ve ilgili ekranların bunları tek bir sağlayıcıdan okumasını sağlamalıdır; kabin işlem ekranına her girişte parametreleri yenilemelidir.
- **Varyant:** Ortak · **Doğrulama:** T

#### SWREQ-CLI-SETTINGS-003: Test kabini yalnızca test sürümünde
- **İfade:** Sistem, kabin seçimini değiştiren debug bölümünü yalnızca test cihazı kimliğiyle çalışan sürümlerde göstermeli; gerçek kabinde kabin tipinin değiştirilmesine izin vermemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-010 · **Doğrulama:** T, I

#### SWREQ-CLI-PRN-001: Kolay yazıcı kurulumu
- **İfade:** Sistem, yazıcı ayarı yokken USB bağlantıyı varsayılan almalı, tek USB yazıcıyı otomatik seçmeli, kabinin RS485 portunu yazıcı seçenekleri arasında göstermemeli ve test fişinin kaydedilmemiş ayarla basılmasına izin vermelidir.
- **Varyant:** Ortak · **Parametre:** `feature.printer.receipt` · **Risk:** HAZ-A6 (kabin kartlarına yanlış bayt) · **Doğrulama:** T · **Eski kimlik:** SWREQ-PRN-032/050/080

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-SETTINGS-U-001 | U | 001 | Dil FR → `contextlessL10n()` FR döner |
| TC-CLI-SETTINGS-U-002 | U | 002 | `MiadDate=0` → `isPerCellMiadEnabled=false` |
| TC-CLI-PRN-U-001 | U | PRN-001 | Ayar yok + 1 USB yazıcı → seçili |
| TC-CLI-PRN-U-002 | U | PRN-001 | COM listesi kabin portunu içermez |
| TC-CLI-SETTINGS-W-001 | W | 003 | Gerçek cihaz kimliği → Debug bölümü yok |
| TC-CLI-PRN-S-001 | S | PRN-001 | EM5820 USB ile test fişi |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.printer.receipt` | Yazıcı bölümü |
| `feature.auth.fingerprint` | Parmak izi bölümü |
| `param.l10n.languages` | Dil seçenekleri |

## 11. Tasarım notları (Claude Design)
- Sol bölüm listesi + sağ içerik. Yazıcı bölümü saha kullanıcısı için birkaç adımda bitmeli: bağlı yazıcı → test fişi → kaydet. Baud gelişmiş bölümde gizli.

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
