# SCR-CLI-DESTR-MST — İlaç İmha (kabin stoğu)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-DESTR-MST` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `drug-destruction` |
| **Varyant** | Master |
| **Kod** | `features/destruction/` (`MasterDestructionSelectionNotifier`, `MasterDestructionExecutionNotifier`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

Ortak iskelet: [`cabop.md`](cabop.md). Hastaya alınmış ilacın imhası ayrı ekrandır: [`waste.md`](waste.md).

## 1. Amaç
Kabindeki stoktan (miadı geçmiş, bozulmuş vb.) ilacın çıkarılıp imha kaydına geçirilmesi. İlaç tanımında bu ilacı imha etmeye yetkili kullanıcılar tanımlıdır.

## 2. Kullanıcı ve yetki
| Kural | Kaynak |
|---|---|
| Menü | Rol → `drug-destruction` |
| İlaç bazlı imha yetkisi | İlacın `destroyableUsers` listesi (manager → İlaç). Tıbbi sarfta kısıt yok |

## 3. Girdiler ve parametreler
`StationCabinsContext`. SKT girilmez.

## 4. Akış ve ekran durumları
1. Seçim (istasyon geneli). Seçilebilir: çekmecesi çözülmüş **ve** kullanıcı yetkili **ve** stok > 0. Yetkisiz kalem: "Bu ilacı imha etmeniz için yetkiniz yoktur".
2. "İmha Et" → kuyruk → yürütme. Başlıkta "Kayıttaki Miktar", gövdede imha miktarı (kayıtlıyı aşamaz). Ölçü birimli ilaçta açık şişe onayı.
3. Başarı: "İmha kaydedildi — Lütfen ilacı imha prosedürüne uygun şekilde imha ediniz." Liste yenilenir.

## 5. Servisler
| Use case | Endpoint | Ne zaman | Idempotent |
|---|---|---|---|
| `GetMasterDisposableMaterialsUseCase` | `GET /CabinDrawrQuantity/cabinInMaterialsDestroyable`, `GET /Material/{id}` | Açılış, kuyruk sonu | — |
| `MasterDisposeMaterialUseCase` | `POST /CabinDrawrStock/destruction` | Hedef kaydı | ✔ |

## 6. Donanım etkileşimi
Master çekmece, kamera.

## 7. Hata ve kenar durumları
Ortak ([`cabop.md`](cabop.md) §7).

## 8. Gereksinimler
#### SWREQ-CLI-DESTR-001: İmha yetkisi
- **İfade:** Sistem, kabin stoğundan imhada bir ilacın yalnızca o ilaç için imha yetkisi tanımlı kullanıcılar tarafından seçilmesine izin vermeli, yetkisiz kalemde nedeni göstermelidir. İlaç olmayan malzemede bu kısıt uygulanmamalıdır.
- **Varyant:** Master · **Risk:** HAZ-004 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MDESTRUCTION-001

#### SWREQ-CLI-DESTR-002: Seçilebilirlik
- **İfade:** Sistem, çekmecesi çözülemeyen veya stoğu olmayan gözlerin imha için seçilmesine izin vermemelidir.
- **Varyant:** Master · **Doğrulama:** T

#### SWREQ-CLI-DESTR-003: İmha miktarı
- **İfade:** Sistem, imha miktarını kayıtlı miktarla sınırlamalı, SKT istememeli ve ölçü birimli ilaçta açık şişe onayını uygulamalıdır.
- **Varyant:** Master · **Kaynak:** #301 · **Risk:** HAZ-A4 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CLI-MDESTRUCTION-002, SWREQ-CORE-DESTRUCTION-001

#### SWREQ-CLI-DESTR-004: İmha talimatı
- **İfade:** Sistem, imha kaydından sonra ilacın imha prosedürüne göre imha edilmesi gerektiğini kullanıcıya göstermelidir.
- **Varyant:** Master · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-DESTR-U-001 | U | 001 | Kullanıcı `destroyableUsers`'ta değil → `canSelect=false` |
| TC-CLI-DESTR-U-002 | U | 001 | Tıbbi sarf → yetki kontrolü yok |
| TC-CLI-DESTR-U-003 | U | 002 | Stok 0 → seçilemez |
| TC-CLI-DESTR-U-004 | U | 003 | Kayıtlı 3, imha 4 → geçersiz |
| TC-CLI-DESTR-W-001 | W | 001 | Yetkisiz kalem → uyarı metni, seçim etkisiz |
| TC-CLI-DESTR-I-001 | I | 001–004 | Yetkili kullanıcı 2 ilaç imha eder |

## 10. Parametrelenebilir özellikler
| Anahtar | Ekrandaki etkisi |
|---|---|
| `feature.destruction.cabinStock` | Ekranın varlığı |

## 11. Tasarım notları (Claude Design)
- Yetkisiz kalemler listede görünür ama pasif ve neden yazılı olmalı (kullanıcı yetkiyi nereden isteyeceğini bilsin).
- İmha yıkıcı işlem: kırmızı vurgu (mod rengi).

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
