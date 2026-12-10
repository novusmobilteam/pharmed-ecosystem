# SCR-MGR-ROLE / SCR-MGR-AUTHZ / SCR-MGR-USER — Rol, Yetkilendirme, Kullanıcı

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-MGR-ROLE` (`role`), `SCR-MGR-AUTHZ` (`authorization`), `SCR-MGR-USER` (`user`) |
| **Uygulama** | pharmed-manager |
| **Kod** | `features/role/`, `features/authorization/`, `features/user/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kimin neyi görebileceğini ve yapabileceğini belirlemek: roller, rol başına menü/ilaç/tıbbi sarf yetkileri, kullanıcı başına menü yetkisi, kullanıcı hesapları ve kişiye özel bayraklar.

## 2. Kullanıcı ve yetki
Yalnızca yetkili yöneticiler.

## 3. Girdiler ve parametreler — kullanıcı bayrakları (K5)
| Alan | Client'taki etkisi | Katalog |
|---|---|---|
| Rol, istasyonlar (`stationIds`) | Menü ağacı, istasyon yetkisi | — |
| Yönetici kartı | Kartla giriş | — |
| Son geçerlilik tarihi | Hesabın geçerliliği | — |
| Order'sız alım (`isNotOrdered`) | Order'lı/Order'sız geçişi | `feature.intake.orderless` |
| Zamanı geçmiş ilaç (`canCollectOverdueMedication`) | Zamanı geçmiş kalem alımı | `feature.intake.overdue` |
| Acil hasta (`canCreateEmergencyPatient`) | Acil hasta oluşturma | `feature.intake.urgentPatient` |
| Kit alımı (`kitPurchase`) | Kit alımı | `feature.manager.kit` |
| Şahitli istasyon girişi (`isWitnessedStationEntry`) | Doğrulanacak | `feature.witness` |
| Admin | — | — |

## 4. Akış ve ekran durumları
- **Rol:** liste + form (ad).
- **Yetkilendirme:** iki sekme. **Rol Yetkilendirme:** rol seç → alt sekmeler **Menü** (ağaç, işaretle), **İlaç** (ilaç başına İlaç Çeker / Dolum / İade / İmha; "Tüm İlaçlar" satırı), **Tıbbi Sarf**. **Kullanıcı Yetkilendirme:** kullanıcı tablosu (ad, meslek tipi, son geçerlilik, kalan gün, durum) → kullanıcı menü yetkisi.
- **Kullanıcı:** tablo + form (oluştur/düzenle; şifre boş bırakılırsa değişmez; kart okutma) ve toplu "Son Geçerlilik Tarihi Güncelle".

## 5. Servisler
| Use case | Endpoint |
|---|---|
| Rol | `GET` / `POST /Role`, `PUT` / `DELETE /Role/{id}` |
| Menü listesi | `GET /Menu` |
| Rol menü yetkisi | `GET /RoleMenuAuthentication`, `GET …/{roleId}`, `PUT …/{id}`, `POST` |
| Rol ilaç yetkisi | `GET /RoleDrugAuthentication`, `POST …/bulk` |
| Rol tıbbi sarf yetkisi | `GET /RoleMedicalConsumablesAuthentication/role/{roleId}`, `PUT …/{id}`, `POST` |
| Kullanıcı menü yetkisi | `GET /UserAuthentication`, `GET …/{id}`, `PUT …/{userId}`, `POST` |
| Kullanıcı | `GET /User/type/{type}`, `POST /User`, `PUT` / `DELETE /User/{id}`, `PUT /User/bulkUpdateTimeBasedDate` |
| İstasyonlar | `GET /Station` |

## 6. Donanım etkileşimi
Yönetici kartı okuyucu (kart verisi kullanıcıya bağlanır).

## 7. Hata ve kenar durumları
Kullanımdaki rolün silinmesi sunucu tarafından reddedilir.

## 8. Gereksinimler
#### SWREQ-MGR-ROLE-001: Roller
- **İfade:** Sistem, rollerin oluşturulmasına, düzenlenmesine ve silinmesine izin vermelidir.
- **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-ROLE-UC-*, SWREQ-DATA-ROLE-*

#### SWREQ-MGR-AUTHZ-001: Menü yetkisi
- **İfade:** Sistem, rol ve kullanıcı bazında menü yetkisi tanımlanmasına izin vermeli; client ve manager yalnızca yetkili menüleri göstermelidir.
- **Risk:** HAZ-004 · **Parametre:** `feature.*` (kurumda kapalı modülün menüsü yetki ekranında da gösterilmemeli) · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-AUTHZ-001, SWREQ-DATA-{ROLE,USER}AUTHORIZATION-*, SWREQ-AUTH-MTX-001

#### SWREQ-MGR-AUTHZ-002: İlaç ve sarf yetkisi
- **İfade:** Sistem, rol bazında her ilaç için ilaç çekme, dolum, iade ve imha yetkilerinin ve tıbbi sarf yetkilerinin tanımlanmasına izin vermelidir.
- **Risk:** HAZ-004, HAZ-A2 · **Doğrulama:** T

#### SWREQ-MGR-USER-001: Kullanıcı hesapları
- **İfade:** Sistem, kullanıcı hesaplarının rol, istasyon, yönetici kartı, son geçerlilik tarihi ve kişisel yetki bayraklarıyla yönetilmesine; şifre alanı boş bırakıldığında şifrenin değişmemesine; son geçerlilik tarihinin toplu güncellenmesine izin vermelidir.
- **Risk:** HAZ-004 · **Parametre:** §3 · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-USER-001, SWREQ-CORE-USER-*, SWREQ-DATA-USER-*

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-AUTHZ-U-001 | U | AUTHZ-002 | "Tüm İlaçlar" satırında İmha işaretle → tüm satırlar işaretli |
| TC-MGR-USER-U-001 | U | USER-001 | Şifre boş → istekte şifre alanı yok |
| TC-MGR-AUTHZ-I-001 | I | AUTHZ-001 | Rolden `drug-intake` menüsünü kaldır → client'ta alım menüsü yok |

## 10. Parametrelenebilir özellikler
§3: kurumda kapalı özelliğin kullanıcı bayrağı formda gösterilmemelidir. Menü yetki ağacı kurum modül filtresiyle süzülmelidir.

## 11. Tasarım notları (Claude Design)
İlaç yetki tablosu büyük (ilaç × 4 yetki); "Tüm İlaçlar" satırı ve arama şart.

## 12. Açık konular
- `isWitnessedStationEntry` bayrağının client'taki etkisi bulunamadı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
