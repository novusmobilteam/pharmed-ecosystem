# SCR-CLI-WASTE-MST / SCR-CLI-WASTE-MOB — Fire / İmha (alınmış ilaç)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-WASTE-MST`, `SCR-CLI-WASTE-MOB` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-waste` |
| **Kod** | `features/waste/master_waste/` (`MasterWasteNotifier`, `WasteMedicineGroup`), `features/waste/mobile_waste/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Kabin stoğundan imha ayrı ekrandır: [`destr-mst.md`](destr-mst.md).

## 1. Amaç
Hastaya alınmış ama uygulanmamış ilacın **fire** (kayıp, kırılma vb.) ya da **imha** olarak kayda geçirilmesi. Donanım kullanılmaz; ilaç fiziksel olarak fire kutusuna bırakılır veya imha prosedürüne göre imha edilir.

## 2. Kullanıcı ve yetki
Menü: rol → `drug-waste`. Şahit, ilaç bayrağı ve istasyon kuralına göre gerekir (master).

## 3. Girdiler ve parametreler
| Parametre | Kaynak | Etkisi |
|---|---|---|
| `param.waste.windowHours` | `SystemParameter.WasteDescrutionTime` | Alımdan sonra fire/imha yapılabilecek süre (sunucu listeyi buna göre süzer) |
| `param.waste.returnsToOrder` | `SystemParameter.WasteOrderMayItFall` | Fire yapılan malzemenin order'a tekrar düşüp düşmeyeceği (sunucu) |
| Hasta filtresi: Fire/İmha Girilebilir Durumdakiler | Hasta paneli | Hasta listesi |
| Kalem `dosePiece` | Kalem | Miktar üst sınırı |

## 4. Akış ve ekran durumları
### Master
1. Sol hasta paneli; sağda ilaç gruplarına ayrılmış kalemler (grup başına seçim, miktar, şahit).
2. Ölçü birimli ilaçta miktar order miktarına sabittir (değiştirilemez).
3. Grup başına **"Fire Et"** veya **"İmha Et"** → seçili kalemler sırayla gönderilir; ilk hatada kalanlar gönderilmez.
4. En az bir başarılı gönderim varsa liste döngü sonunda bir kez yeniden çekilir. Fişe yalnızca kaydı başarılı kalemler girer.
5. Başarı: "Fire kaydedildi — …fire kutusuna bırakınız." / "İmha kaydedildi — …imha prosedürüne uygun…".

### Mobil
Hasta → kalem → miktar (uygulanan dozla sınırlı) → **Fire Et** / **İmha Et** → kayıt → başarı.

Durumlar: hasta seçilmedi ("Fire/imha işlemi hasta bazında yürütülür…") · kalem yok ("Fire/imha edilebilir ilaç bulunamadı.") · şahit gerekli · gönderiliyor · başarı · hata.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Varyant | Idempotent |
|---|---|---|---|---|
| `GetCurrentStationUseCase` | `GET /Station/currentStation/{macAddress}` | Açılış (şahit kuralı) | M | — |
| `GetMasterDisposablesUseCase` | `GET /Prescription/detail/getFireDestruction/{hospitalizationId}`, `GET /Material/{id}` | Hasta seçimi | M | — |
| `WitnessUserLoginUseCase` | `POST /User/otherLogin` | Şahit girişi | M | — |
| `MasterWastageUseCase` | `POST /Prescription/detail/wastage` | Fire Et (kalem başına) | M | ✔ |
| `MasterDestructionUseCase` | `POST /Prescription/detail/destruction` | İmha Et (kalem başına) | M | ✔ |
| `GetBedAssignmentsUseCase` | `GET /CabinMobileDrawrQuantity/currentStation` | Açılış | B | — |
| `GetMobileDisposablesUseCase` | `GET /Prescription/detail/getFireDestructionMobileCabin/{hospitalizationId}` | Hasta seçimi | B | — |
| `MobileWastageUseCase` / `MobileDestructionUseCase` | `POST /Prescription/detail/wastageMobile` / `…/destructionMobile` | Fire Et / İmha Et | B | ✔ |

## 6. Donanım etkileşimi
Yalnızca termal yazıcı (master fiş).

## 7. Hata ve kenar durumları
| Durum | Davranış |
|---|---|
| Gruptaki 2. kalem hata | 3. ve sonrası gönderilmez; başarılılar kayıtlı, liste yenilenir |
| Yazıcı hatası | Kayıt etkilenmez, bildirilir |

## 8. Gereksinimler
#### SWREQ-CLI-WASTE-001: Hasta bazlı liste
- **İfade:** Sistem, fire/imha edilebilir kalemleri seçili hasta için listelemeli ve master'da ilaç bazında gruplamalıdır.
- **Varyant:** Ortak · **Parametre:** `param.waste.windowHours` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MWASTE-*, SWREQ-WASTE-*

#### SWREQ-CLI-WASTE-002: Miktar sınırı
- **İfade:** Sistem, fire/imha miktarını kalemin uygulanmış dozuyla sınırlamalı; ölçü birimli ilaçta miktarı order miktarına sabitlemelidir.
- **Varyant:** Ortak (ölçü birimi kuralı master) · **Kaynak:** #301 · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-WASTE-003: Şahit
- **İfade:** Sistem, master'da şahit gerektiren kalemde şahit girilmeden fire/imha gönderimine izin vermemelidir ([`intake-mst.md`](intake-mst.md) SWREQ-CLI-INTAKE-010 ile aynı kurallar).
- **Varyant:** Master · **Risk:** HAZ-A7 · **Parametre:** `feature.witness` · **Doğrulama:** T

#### SWREQ-CLI-WASTE-004: Sıralı gönderim
- **İfade:** Sistem, bir gruptaki seçili kalemleri sırayla göndermeli, ilk hatada kalan kalemleri göndermemeli ve en az bir başarı olduysa listeyi döngü sonunda bir kez yeniden çekmelidir.
- **Varyant:** Master · **Risk:** HAZ-A4 · **Doğrulama:** T

#### SWREQ-CLI-WASTE-005: Fiş ve talimat
- **İfade:** Sistem, fire/imha sonrası yalnızca kaydı başarılı kalemleri içeren fişi basmalı ve işlem tipine göre fiziksel talimat mesajını (fire kutusu / imha prosedürü) göstermelidir.
- **Varyant:** Master (talimat ortak) · **Parametre:** `feature.printer.receipt` · **Doğrulama:** T · **Eski kimlik:** SWREQ-PRN-095

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-WASTE-U-001 | U | 002 | Uygulanan 1, girilen 2 → reddedilir |
| TC-CLI-WASTE-U-002 | U | 002 | Ölçü birimli kalem → `updateAmount` etkisiz |
| TC-CLI-WASTE-U-003 | U | 003 | Şahitsiz kalem seçili → gönderim engelli |
| TC-CLI-WASTE-U-004 | U | 004 | 3 kalem, 2. hata → 3. çağrılmaz, liste 1 kez yenilenir |
| TC-CLI-WASTE-U-005 | U | 005 | Fiş satırları yalnızca başarılı kalemler |
| TC-CLI-WASTE-W-001 | W | 003 | "Şahit girişi gerekli" uyarısı ve pasif buton |
| TC-CLI-WASTE-I-001 | I | 001–005 | Master: şahitli fire + imha, yazıcı mock |
| TC-CLI-WASTE-I-002 | I | 001–002 | Mobil fire |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.waste` | Ekranın varlığı |
| `param.waste.windowHours`, `param.waste.returnsToOrder` | Listelenen kalemler (sunucu) |
| `feature.witness` | Şahit alanları |
| `feature.printer.receipt` | Fiş |

Aday: `param.waste.allowedTypes` (kurum yalnızca fire ya da yalnızca imha kullanıyorsa).

## 11. Tasarım notları (Claude Design)
- Master'da ilaç grubu kartı: başlıkta ilaç, içinde kalemler, altta iki eylem (Fire Et / İmha Et). İkisi yıkıcı ama farklı renk.
- Başarı mesajı fiziksel talimat içerir; snackbar yerine kısa süreli belirgin bildirim önerilir.

## 12. Açık konular
- Mobil fire/imha isteğinde `witnessId` olarak oturumdaki kullanıcı gönderiliyor; mobilde şahit akışı yok. Bunun kasıtlı olup olmadığı doğrulanmalı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
