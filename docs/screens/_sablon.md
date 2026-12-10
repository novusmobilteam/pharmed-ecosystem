# SCR-<APP>-<MOD>[-<VAR>] — <Ekran adı>

<!--
Şablon kullanımı:
- Dosya adı: docs/screens/<client|manager>/<mod>[-<mst|mob>].md (küçük harf). Örn. client/intake-mst.md
- Master ve mobil akışları çok farklıysa iki ayrı dosya, büyük ölçüde ortaksa tek dosyada iki bölüm.
- Bölüm başlıkları ve sıraları değiştirilmez. Boş kalan bölüm silinmez, "—" yazılır.
- Gereksinim ve test kimlikleri için: docs/compliance/swreq-standardi.md
-->

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-XXX-MST` |
| **Uygulama** | pharmed-client / pharmed-manager |
| **Menü rotası** | `drug-intake` (backend menü ağacındaki `route`) |
| **Varyant** | Master / Mobil / — |
| **Kod** | `apps/.../features/xxx/` (view, notifier) |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin / Riverpod Notifier (ADR 0001) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ <commit>, <tarih> |

## 1. Amaç
Ekranın ne işe yaradığı, kim tarafından, hangi klinik/operasyonel ihtiyaç için kullanıldığı. 2–4 cümle.

## 2. Kullanıcı ve yetki
- Menü görünürlüğü: backend menü ağacı (rol yetkisi) → `<route>`
- Kullanıcı bayrakları: `canCollectOverdueMedication`, `isNotOrdered` …
- İstasyon bayrakları: `drugStatus`, `canCreateEmergencyPatient` …
- İlaç bayrakları: `isQrCode`, şahit, sayım tipi …

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Tip | Etkisi |
|---|---|---|---|
| `StationCabinsContext` | Dashboard | — | İstasyondaki kabinler ve görsel verisi |
| `param.xxx` | Sistem parametresi (`SystemParameterKeys.xxx`) | bool | … |

## 4. Akış ve ekran durumları
Kısa akış (numaralı adımlar) ve tasarımın karşılaması gereken durumların listesi: boş, yükleniyor, hata, seçim, yürütme, uyarı, başarı…

## 5. Servisler
| Use case | Endpoint | Ne zaman | Önemli alanlar | Idempotent |
|---|---|---|---|---|
| `GetXxxUseCase` | `GET /api/Xxx/...` | Ekran açılışı | … | — |
| `CompleteXxxUseCase` | `POST /api/Xxx/...` | Tamamla | … | ✔ |

## 6. Donanım etkileşimi
Hangi donanım oturumu (master çekmece, mobil çekmece, RFID, avadanlık kilidi, yazıcı, kamera, barkod okuyucu) hangi adımda kullanılır. Yoksa "—".

## 7. Hata ve kenar durumları
Kullanıcıya gösterilen hata türleri (`CabinOperationFailure` alt tipleri, servis hataları) ve kurtarma yolu.

## 8. Gereksinimler
#### SWREQ-CLI-XXX-001: <Başlık>
- **İfade:** Sistem … -malıdır.
- **Varyant:** Master / Mobil / Ortak
- **Kaynak:** #issue, Madde N
- **Risk:** HAZ-xxx / RCM-xxx
- **Parametre:** `feature.xxx` / —
- **Doğrulama:** T (TC-…), I, A, S
- **Eski kimlik:** SWREQ-… / —

## 9. Doğrulama (test senaryoları)
### 9.1 Birim (U)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|
| TC-CLI-XXX-U-001 | SWREQ-CLI-XXX-001 | … | … | … |

### 9.2 Arayüz (W)
| TC | Doğrular | Verilen | Ne zaman | O zaman |
|---|---|---|---|---|

### 9.3 Entegrasyon (I)
| TC | Doğrular | Senaryo | Ortam |
|---|---|---|---|
| TC-CLI-XXX-I-001 | … | uçtan uca akış | mock donanım + mock API |

### 9.4 Saha / sistem (S)
Gerçek kabinde elle yürütülecek kontroller.

## 10. Parametrelenebilir özellikler
| Anahtar | Tip | Kapsam | Varsayılan | Ekrandaki etkisi | Bağımlılık |
|---|---|---|---|---|---|
| `feature.xxx.yyy` | bool | Kurum | açık | … | `feature.zzz` |

Katalogdaki tanım: `docs/admin-panel/parametre-katalogu.md`.

## 11. Tasarım notları (Claude Design)
Yerleşim, öncelikli bilgi, dokunmatik kullanım, master/mobil hizalama, çizilmesi gereken durum listesi.

## 12. Açık konular / bilinen sorunlar
Backlog maddeleri, doğrulanmamış varsayımlar.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
