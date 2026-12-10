# SCR-CLI-EXCESS-MOB — Kabin Tutarsızlıkları (fazla stok çözümü)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-EXCESS-MOB` |
| **Uygulama** | pharmed-client |
| **Giriş** | Dashboard app bar uyarısı → dialog (menü rotası yok) |
| **Varyant** | Mobil |
| **Kod** | `features/excess_stock/` (`ExcessStockResolveNotifier`, `ExcessStockPlan`, `excess_stock_resolve_dialog`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Mobil kabin işlemlerinde kabine işlem dışı konan ilaçlardan doğan **fazla stok** tutarsızlık kayıtlarını, kabinin başındaki kullanıcının çekmeceyi açıp ilacı çıkararak çözmesi (#470). Daha önce yalnızca manager'dan çözülebiliyordu.

## 2. Kullanıcı ve yetki
Şimdilik kabin erişimi olan herkes. Kullanıcı akışı istediği an sonlandırabilmelidir.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Mobil kabin görsel verisi | Kaydın çekmece/göz konumunu çözmek |
| Kayıttaki `rfidCardTag` | Çıkarıldığının RFID ile doğrulanması; etiket yoksa doğrulanamaz |

## 4. Akış ve ekran durumları
1. App bar uyarısı (dashboard periyodik isteğiyle yenilenir) → **"Kabin Tutarsızlıkları"** dialogu.
2. Liste: ilaç, "Çekmece n · Göz m", etiket yoksa "Etiket yok, RFID ile doğrulanamaz". Tümünü seç, "Seçilenleri Çöz (N)". Çekmecesi bulunamayan kayıtlar için not ("…manager'dan çözülmeli").
3. Çekmeceler **tek tek** ("Çekmece 1/3"): tarama → çekmece açılır → "Listelenen ilaçları çekmeceden çıkarıp çekmeceyi kapatın" → kapanış taraması.
4. Kalem durumları: Çıkarılacak / Çıkarıldı / Hâlâ kabinde / Bırakıldı. Hâlâ okunan varsa: *Çekmeceyi Açıp Çıkar* ya da *Bırak ve Devam Et*.
5. Çıkarıldığı doğrulanan kayıtlar `mobileExcessStock/unload` ile kapatılır.
6. *İşlemi Sonlandır* her an kullanılabilir ("İşlem sonlandırılıyor; açık çekmece varsa kapatın").
7. Sonuç: "Tutarsızlık çözümü tamamlandı — X kayıt çözüldü, Y kayıt bırakıldı." / *Listeye Dön*. Boş: "Çözülecek tutarsızlık yok".

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetMobileExcessStocksUseCase` | `GET /CabinDrawrStock/mobileExcessStock` | Dialog açılışı, listeye dönüş | — |
| `UnloadMobileExcessStocksUseCase` | `POST /CabinDrawrStock/mobileExcessStock/unload` (inconsistencyId listesi) | Çekmece başına doğrulama sonrası | ✔ |
| Dashboard uyarı sorgusu | Dashboard periyodik istekleri | Uyarı rozeti | — |

## 6. Donanım etkileşimi
Mobil çekmece + RFID (kapalı çekmece taraması, [`cabop.md`](cabop.md) SWREQ-CMN-RFID-001).

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Çekmecesi bulunamayan kayıt | Listede not; seçilemez |
| Tarama / kayıt hatası | *Tekrar Dene* |
| Sonlandırma çekmece açıkken | Kapanış beklenir, sonra biter |

## 8. Gereksinimler
#### SWREQ-CLI-EXCESS-001: Tutarsızlık uyarısı
- **İfade:** Sistem, mobil kabinde çözülmemiş fazla stok tutarsızlığı varsa dashboard'da kalıcı bir uyarı göstermeli ve uyarıyı periyodik olarak yenilemelidir.
- **Varyant:** Mobil · **Kaynak:** #470 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-EXCESS-*

#### SWREQ-CLI-EXCESS-002: Çekmece çekmece çözüm
- **İfade:** Sistem, seçilen kayıtları çekmecelerine göre gruplamalı ve çekmeceleri tek tek açmalı; her çekmecede kapanış taramasıyla çıkarıldığı doğrulanan kayıtları kapatmalıdır.
- **Varyant:** Mobil · **Risk:** HAZ-A4 · **Doğrulama:** T (mevcut: `excess_stock_plan_test.dart`)

#### SWREQ-CLI-EXCESS-003: Hâlâ kabinde
- **İfade:** Sistem, kapanış taramasında hâlâ okunan kayıtlar için yeniden açıp çıkarma ya da kaydı bırakıp devam etme seçeneği sunmalı; bırakılan kaydı kapatmamalıdır.
- **Varyant:** Mobil · **Doğrulama:** T

#### SWREQ-CLI-EXCESS-004: Etiketsiz kayıt
- **İfade:** Sistem, etiketi olmayan kaydın RFID ile doğrulanamayacağını göstermelidir.
- **Varyant:** Mobil · **Doğrulama:** T

#### SWREQ-CLI-EXCESS-005: Her an sonlandırma
- **İfade:** Sistem, kullanıcının çözüm akışını her adımda sonlandırmasına izin vermeli; açık çekmece varsa kapanmasını bekleyip akışı bitirmeli ve özet göstermelidir.
- **Varyant:** Mobil · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-EXCESS-U-001 | U | 002 | 3 kayıt, 2 çekmece → plan 2 adım (mevcut test) |
| TC-CLI-EXCESS-U-002 | U | 003 | Kapanışta 1 etiket hâlâ var → `skipRemaining` → o kayıt bırakıldı, diğeri kapatıldı |
| TC-CLI-EXCESS-U-003 | U | 005 | 2. çekmece açıkken `requestEnd` → kapanış sonrası özet, 3. çekmece açılmaz |
| TC-CLI-EXCESS-W-001 | W | 004 | Etiketsiz kayıt → uyarı metni |
| TC-CLI-EXCESS-I-001 | I | 001–005 | Uyarı → dialog → 2 çekmece çöz, biri bırakılır |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.mobile.excessStockResolve` | Uyarı ve dialogun varlığı (kapalıysa yalnızca manager'dan çözülür) |

Aday: çözüm yetkisinin bir role bağlanması (bugün herkes).

## 11. Tasarım notları (Claude Design)
- Dialog, mobil işlem dialoguyla aynı adım dilini kullanmalı (tarama, açık, taranıyor) ve üstte "Çekmece n/N" ilerlemesi olmalı.
- *İşlemi Sonlandır* her adımda görünür ama ikincil.

## 12. Açık konular
- Yanlış alınan ilaç (eksik stok) için aynı akış backend servisini bekliyor (#471).
- Etiketsiz kayıt tutarsızlığı backlog'da (#468).

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
