# SCR-CLI-SETUP — Kabin Kurulum Sihirbazı

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-SETUP` |
| **Uygulama** | pharmed-client |
| **Giriş** | Cihazda yerel kurulum kaydı yokken uygulama açılışı; servis seçiminde "cihaz kayıtlı değil" |
| **Kod** | `features/setup_wizard/` (`SetupWizardNotifier`, `Step1…Step4*Notifier`, `installation_restore_view`, `step1…step5_view`) |
| **Durum yönetimi** | Riverpod Notifier (adım başına notifier) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kiosk PC'yi bir istasyona ve ana kabine bağlamak: kabin tipi, bağlantı bilgileri, istasyon ve hizmet kapsamı, çekmece yapısı. Daha önce kurulmuş bir cihazın yerel kaydı silinmişse kurulumu sunucudan geri yükler.

## 2. Kullanıcı ve yetki
Kurulum girişten önce çalışır. Saha teknisyeni tarafından yapılır.

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| Cihaz kimliği | Uygulamanın ürettiği ve sakladığı UUID (klonlanmış Windows imajlarında aynı olmasın diye OS kimliği kullanılmaz) | İstasyonun MAC alanına yazılır, geri yüklemede aranır |
| Kabin tipi | Kullanıcı seçimi; ancak gerçek tip kabin kartının cevabıyla belirlenir | Adım 4'ün içeriği |
| COM port, RFID IP/port, kamera (DVR) IP | Kullanıcı | Donanım bağlantıları |

## 4. Akış ve ekran durumları
**Ön kontrol:** "Kayıtlı kurulum kontrol ediliyor" → bulunduysa **"Kayıtlı Kurulum Bulundu"** (istasyon, kabin, tip, COM port özeti): *Geri yükle* / *Yeni kurulum*. Kontrol edilemediyse hata + tekrar dene / yeni kurulum.

**Sihirbaz (sol kenar çubuğu "Adım n / 5"):**
1. **Kabin tipi:** İlaç Bazlı (master) / Hasta Bazlı (mobil) kartları.
2. **Temel bilgiler:** kabin adı, COM port, (mobil) RFID IP/port + **RFID bağlantı testi**, kabin kartı testi.
3. **Hizmet kapsamı:** kurulmamış istasyonlar listesinden seçim. Mobilde istasyonun servisinden oda/yatak kapsamı seçilir.
4. **Çekmece yapısı:**
   - Master: **Cihazı Tara**. Yönetim kartı ve çekmeceler taranır, çekmece tipleri kartların cevabından okunur (kübik, birim doz, serum).
   - Mobil: çekmece sayısı (en fazla 5) ve her çekmecenin satır/sütun düzeni; "tümü aynı" seçeneği.
5. **Özet:** KABİN BİLGİLERİ, HİZMET KAPSAMI, ÇEKMECE YAPISI, KABİN ÖNİZLEMESİ → *Kaydet*.

**Kayıt:** kaydediliyor → **"Kurulum Tamamlandı!"** ya da **"Kayıt Başarısız"** + kaldığı yerden tekrar dene.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetStationInstallationUseCase` | `GET /Station/byMac/{macAddress}` | Ön kontrol (istasyon + kabinleri; `no = a` ana kabin) |
| `GetUnassignedStationsUseCase` | `GET /Station/uninstalled` | Adım 3 |
| `GetStationUseCase` / `GetServiceUseCase` | `GET /Station/{id}`, `GET /Service/{id}` | Adım 3 (mobil kapsam) |
| `ScanCabinUseCase` | — (RS485 tarama) | Adım 4 master |
| `TestRfidConnectionUseCase` | — (TCP okuyucu) | Adım 2 |
| `FinishCabinSetupUseCase` → `CreateCabinUseCase` | `POST /Cabin`, `PUT /Station/macAddress/{stationId}?macAddress=…` | Kaydet: kabin kaydı + istasyonun cihaz kimliği |
| `FinishCabinSetupUseCase` → `SaveCabinDesignUseCase` / mobil tasarım | `POST /CabinDesign/bulk` / `PUT /CabinDesign/mobileBulk` | Kaydet: çekmece tasarımı |

## 6. Donanım etkileşimi
RS485 yönetim kartı ve çekmece kartları taraması (adres indeksleri, kübik T/Z kartları, serum kartı); RFID okuyucu bağlantı testi.

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Tarama sonucu ile seçilen tip farklı | Kartın cevabı esas alınır |
| Kayıt yarıda hata (kabin oluştu, tasarım kaydedilemedi) | Hata ekranı, tekrar dene |
| Klonlanmış imajlar | Cihaz kimliği uygulama UUID'si olduğu için çakışmaz |

## 8. Gereksinimler
#### SWREQ-CLI-SETUP-001: Kurulumu geri yükleme
- **İfade:** Sistem, yerel kurulum kaydı yokken cihaz kimliğine kayıtlı istasyon ve kabin varsa kullanıcıya geri yüklemeyi önermeli; geri yüklemede kabin tipi, ana kabin (`no = a`), istasyon ve COM portu yerel kayda yazmalıdır.
- **Varyant:** Ortak · **Kaynak:** Kasım 2026 · **Doğrulama:** T · **Eski kimlik:** SWREQ-SETUP-RESTORE-*

#### SWREQ-CLI-SETUP-002: Cihaz kimliği
- **İfade:** Sistem, cihaz kimliği olarak işletim sistemi kimliğini değil, ilk çalıştırmada üretip kalıcı sakladığı UUID'yi kullanmalıdır.
- **Varyant:** Ortak · **Kaynak:** Aralık 2026 (klonlanmış imaj sorunu) · **Risk:** HAZ-A1 (yanlış kabin kurulumu) · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-ID-001

#### SWREQ-CLI-SETUP-003: Kabin tipinin kaynağı
- **İfade:** Sistem, kabin tipini ve çekmece tiplerini kabin kartlarının tarama cevabından belirlemelidir; kullanıcının tip seçimi ile kart cevabı çelişirse kart cevabı esas alınmalıdır.
- **Varyant:** Master · **Risk:** HAZ-010 · **Doğrulama:** T, S

#### SWREQ-CLI-SETUP-004: Bağlantı testleri
- **İfade:** Sistem, kurulumda RFID okuyucu ve kabin kartı bağlantısını test etme imkânı sunmalı, sonucu açıkça göstermelidir.
- **Varyant:** Ortak · **Doğrulama:** T, S · **Eski kimlik:** SWREQ-RFID-004

#### SWREQ-CLI-SETUP-005: Kurulum kaydı
- **İfade:** Sistem, kurulumu kabin kaydı, istasyonun cihaz kimliği ve çekmece tasarımı olarak kaydetmeli; hata durumunda kullanıcıya kaldığı yerden tekrar deneme sunmalıdır.
- **Varyant:** Ortak · **Doğrulama:** T · **Eski kimlik:** SWREQ-SETUP-UC-001, SWREQ-SETUP-UI-*

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-SETUP-U-001 | U | 001 | `byMac` istasyon + kabinler → `WizardInstallationFound`; `restoreInstallation` → yerel kayıt `no=a` kabini |
| TC-CLI-SETUP-U-002 | U | 001 | `byMac` 404 → sihirbaz adım 1 |
| TC-CLI-SETUP-U-003 | U | 002 | İkinci açılış → aynı UUID |
| TC-CLI-SETUP-U-004 | U | 005 | Tasarım kaydı hata → `WizardSaveError`, `retryFromError` |
| TC-CLI-SETUP-W-001 | W | 004 | RFID testi başarısız → hata rozeti |
| TC-CLI-SETUP-I-001 | I | 001–005 | Mock kabin ile master kurulum baştan sona |
| TC-CLI-SETUP-S-001 | S | 003 | Gerçek kabinde tarama: kübik 16/20, birim doz, serum kartı |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.cabin.master` / `feature.cabin.mobile` | Adım 1'deki seçenekler; kapalı tip taranırsa kurulum reddedilir |
| `feature.cabin.serum` | Serum kartının kabul edilmesi |
| `feature.camera.recording` | DVR/kamera IP alanı |

İlk kurulumda kurum yapılandırması çekilemezse kurulum tamamlanmamalı (admin panel konsepti §4.2).

## 11. Tasarım notları (Claude Design)
- Sol kenar çubuğunda adımlar ve "Adım n / 5"; sağda adım içeriği; altta Geri / İleri.
- Tarama adımı ilerleme ve bulunan çekmeceleri canlı göstermeli.
- Özet adımı kabin önizlemesini içerir.
- Saha teknisyeni kullanır: hata metinleri ne yapılacağını söylemeli.

## 12. Açık konular
- #137: açılışta donanım/bağımlılık kontrolü. #136: tek adımlı kurulum dosyası.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
