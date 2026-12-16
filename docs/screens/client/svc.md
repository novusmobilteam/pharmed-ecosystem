# SCR-CLI-SVC — İstasyon Yetkisi ve Servis Seçimi

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-SVC` |
| **Uygulama** | pharmed-client |
| **Giriş** | Girişten sonra, dashboard'dan önce (`ActiveServiceGate`); dashboard'daki "servis değiştir" |
| **Kod** | `features/service_selection/` (`ActiveServiceNotifier`, `ActiveServiceGate`, `ServiceSelectionScreen`), dashboard `ActiveStationServiceCard` |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Girişten sonra kullanıcının bu istasyonda işlem yapma yetkisi olup olmadığını doğrulamak ve istasyon birden çok servise hizmet veriyorsa aktif servisi seçtirmek. Hasta listeleyen tüm ekranlar (alım, iade, fire/imha, acil hasta sonlandır, Hastalarım, istem inceleme) aktif servise göre filtrelenir (Madde 72/75).

## 2. Kullanıcı ve yetki
Kullanıcının `stationIds` listesi güncel istasyonu içermelidir.

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| Cihaz kimliği (MAC alanı, uygulamanın ürettiği UUID) | Yerel | İstasyon çözümü |
| `station.services` | Sunucu | Seçim gerekip gerekmediği |

## 4. Akış ve ekran durumları
1. Girişten sonra istasyon sunucudan çekilir, kullanıcının yetkisi kontrol edilir.
2. Durumlar: doğrulanıyor · yetkili · **yetkisiz** (tüm akış kilitli, servis seçimi bile gösterilmez) · **cihaz kayıtlı değil** (sunucu bu cihaza bağlı istasyon bulamadı → kuruluma yönlendirme) · doğrulanamadı (ağ/5xx, tekrar dene).
3. Yetkili ve istasyonun birden çok servisi varsa servis seçim ekranı: servis kartına dokunmak yalnızca vurgular, alttaki onay butonu (seçim yapılana kadar pasif) seçimi kesinleştirir.
4. Dashboard'da aktif istasyon + servis kartı; birden çok servis varsa "servis değiştir".
6. Bu ekranların hepsi ortak bir kabukta açılır (Claude Design C06/C18): üst barda logo, istasyon, saat ve kullanıcı menüsü ("Çıkış Yap" — servis seçiminde de oturum kapatılabilir). Servis kartları istasyonun kendi servisini ve istasyondan hizmet alan diğer servisleri ayırır; onay butonu seçilen servisin adını taşır ("Acil Servis ile devam et").
5. Çıkışta aktif servis sıfırlanır.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetCurrentStationUseCase` | `GET /Station/currentStation/{macAddress}` | Girişten sonra, servis değişiminde |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Bekleme ekranından farklı kullanıcı girdi | Yetki kontrolü yeni kullanıcı için baştan yapılır |
| 404 (cihaz kayıtlı değil) | Kurulum geçersiz kabul edilir (#297) |

## 8. Gereksinimler
#### SWREQ-CLI-SVC-001: İstasyon yetkisi (fail-safe)
- **İfade:** Sistem, kullanıcının yetkili istasyonları arasında güncel istasyon yoksa ya da yetki doğrulanamıyorsa (istasyon yok, liste boş, istek hatası) hiçbir ekrana geçişe izin vermemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-004 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-AUTH-002

#### SWREQ-CLI-SVC-002: Kayıtsız cihaz
- **İfade:** Sistem, sunucu cihaza bağlı istasyon bulamadığında yerel kurulumu geçersiz saymalı ve kullanıcıyı kuruluma yönlendirmelidir; diğer hatalarda tekrar deneme sunmalıdır.
- **Varyant:** Ortak · **Kaynak:** #297 · **Doğrulama:** T

#### SWREQ-CLI-SVC-003: Servis seçimi
- **İfade:** Sistem, istasyon birden çok servise hizmet veriyorsa dashboard'a geçmeden önce kullanıcıya aktif servisi açık bir onayla seçtirmeli; tek servis varsa onu otomatik seçmelidir.
- **Varyant:** Ortak · **Kaynak:** Madde 72 · **Doğrulama:** T

#### SWREQ-CLI-SVC-004: Servise göre hasta filtresi
- **İfade:** Sistem, hasta listeleyen tüm ekranlarda yalnızca aktif servisin hastalarını göstermelidir.
- **Varyant:** Ortak · **Kaynak:** Madde 75 · **Risk:** HAZ-A1 · **Doğrulama:** T

#### SWREQ-CLI-SVC-005: Kullanıcı değişiminde sıfırlama
- **İfade:** Sistem, çıkışta aktif servisi temizlemeli ve farklı bir kullanıcının önceki kullanıcının yetki sonucunu devralmasına izin vermemelidir.
- **Varyant:** Ortak · **Risk:** HAZ-004 · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-SVC-U-001 | U | 001 | `stationIds` güncel istasyonu içermiyor → `denied` |
| TC-CLI-SVC-U-002 | U | 001 | İstek hata → `unknown`, dashboard açılmaz |
| TC-CLI-SVC-U-003 | U | 002 | 404 → `notRegistered` |
| TC-CLI-SVC-U-004 | U | 003 | 1 servis → otomatik seçim; 2 servis → seçim gerekli |
| TC-CLI-SVC-U-005 | U | 005 | A kullanıcısı yetkili, kilit, B girer → kontrol B için baştan |
| TC-CLI-SVC-W-001 | W | 003 | Seçim yokken onay butonu pasif |
| TC-CLI-SVC-I-001 | I | 003, 004 | Servis değiştir → alım hasta listesi yeni servise göre |

## 10. Parametrelenebilir özellikler
Yok (servis yapısı kurum verisidir, manager'da tanımlanır).

## 11. Tasarım notları (Claude Design)
- Servis kartları büyük, dokunmatik; seçili kart belirgin; altta tek onay butonu.
- Yetkisiz ve kayıtsız cihaz durumları tam ekran ve ne yapılacağını söyleyen metinle.

## 12. Açık konular
- "Hastalarım" ekranının servis filtresindeki ters koşul hatası (Madde 75 çalışmasında not edildi) doğrulanmalı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
