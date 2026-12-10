# SCR-MGR-MED / SCR-MGR-FIRM / SCR-MGR-KIT / SCR-MGR-WARN — İlaç ve Tanımlar

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-MGR-MED` (İlaç / Tıbbi Sarf, rota `drug`, + tanım dialogları: etken madde, farmasötik form, ilaç sınıfı, ilaç tipi, birim, malzeme tipi), `SCR-MGR-FIRM` (`firm`), `SCR-MGR-KIT` (kit / kit içeriği, **rotası yok**), `SCR-MGR-WARN` (Uyarılar, `warning`) |
| **Uygulama** | pharmed-manager |
| **Kod** | `features/medicine/` (+ `FLOW.md` ölçü birimi kuralları), `features/{active_ingredient,dosage_form,drug_class,drug_type,unit,material_type}/`, `features/firm/`, `features/kit/`, `features/kit_content/`, `features/warning/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
İlaç ve tıbbi sarf ana verisinin tanımı. Kabin ekranlarının davranışını belirleyen ilaç bayrakları (karekod, şahit, sayım tipi, Al-Ver, ölçü birimi, imha yetkisi vb.) burada ayarlanır. Firmalar, kitler ve sistem uyarı metinleri de bu grupta.

## 2. Kullanıcı ve yetki
Menü: rol → ilgili rota. İlaç bazlı imha yetkisi ve sorumlu personel ilaç formunda seçilir.

## 3. Girdiler ve parametreler — ilaç bayrakları (K6)
| Form alanı | Client'taki etkisi | Katalog |
|---|---|---|
| Karekodlu | Alımda karekod, iadede karekod doğrulaması | `feature.intake.qrMandatory` |
| Şahitli Alım | Alımda şahit | `feature.witness` |
| Fire/İmha Şahitli | Fire/imha'da şahit | `feature.witness` |
| Fire/İmha Eczane Onayı Alınsın mı? | Eczane onay akışı | — |
| Fire Order Yenilensin mi? | Fire sonrası order | `param.waste.returnsToOrder` (ilaç düzeyinde de var) |
| Belirtilen dozdan düşük doz alınabilir | Alım doz stepper'ının alt sınırı | — |
| Ölçü Birimi Kullan (+ doz, ölçü birimi) | ml/adet modeli (#301) | — |
| RFID Kullanılabilir | Mobil kabinde etiket takibi | `feature.cabin.mobile` |
| Al-Ver Butonu Aktif mi? | Serum avadanlığında Al-Ver doğrulaması | `feature.cabin.serum.takeGive` |
| Kamera Kayıt | İlaç bazında kamera kaydı | `feature.camera.recording` |
| İmha Edilebilir (+ yetkili kullanıcılar) | Kabin stoğundan imha seçilebilirliği | `feature.destruction.cabinStock` |
| Serbest İlaç (+ servisler) | Alımda serbest ilaç listesi | `feature.intake.free` |
| Çoklu Hasta Erişim, Tek Kullanımlık | — | — |
| Kübik / serum kabininde maks. değere bakma | Dolumda maks kontrolü | — |
| Muadil ilaçlar | Alımda muadil önerisi, boşaltmada ilaç değiştirme | `feature.intake.equivalent` |
| Sayım tipi (yok / normal / kör) | Alımda sayım alanı | — |

## 4. Akış ve ekran durumları
- **İlaç:** tablo (arama, filtre) + sağ form paneli (ilaç / tıbbi sarf). Form bölümleri: kimlik, sınıf/tip/form/etken madde/birim/firma seçimleri (seçim dialoglarından yeni tanım eklenebilir), doz ve ölçü birimi, bayraklar, muadiller, yetkili personel, istasyon/servis kısıtları.
- **Tanım dialogları:** liste + oluştur/düzenle/sil.
- **Firma, Uyarılar:** tablo + form dialogu. Uyarı: konu (ör. Tutarsızlık Çözümü), metin, aktiflik.
- **Kit:** kit ve kit içeriği (ilaç + miktar) tanımı; menüde rotası yok.

## 5. Servisler
| Use case | Endpoint |
|---|---|
| İlaç listesi / tekil | `GET /Material/all`, `GET /Material/{id}` |
| İlaç oluştur / güncelle / sil | `POST /Material` veya `/MedicalConsumables`; `PUT` / `DELETE /Material/{id}` veya `/MedicalConsumables/{id}` |
| Muadiller | `GET /Material/equivalentMaterials/{medicineId}` |
| Serbest ilaç servisleri | `PUT /Material/independentServices` |
| Etken madde | `GET` / `POST` / `PUT /ActiveIngredient`, `DELETE /ActiveIngredient/{id}` |
| Farmasötik form | `/DosageForm` (CRUD) |
| İlaç sınıfı | `GET` / `POST` / `PUT /DrugClass`, `DELETE /DrugClass/{id}` |
| İlaç tipi | `GET` / `POST` / `PUT /DrugType`, `DELETE /DrugType/{id}` |
| Birim | `/UnitCode` (CRUD) |
| Malzeme tipi | `/MaterialType` (CRUD) |
| Firma | `/Firm` (CRUD) |
| Kit / kit içeriği | `/Kit` (CRUD); `GET /KitContent/byKit/{kitId}`, `POST` / `PUT /KitContent`, `DELETE /KitContent/{id}` |
| Uyarı | `/Warning` (CRUD) |
| Personel / istasyon / servis seçimleri | `GET /User/type/{type}`, `GET /Station`, `GET /Service` |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Kullanımdaki tanımın silinmesi sunucu tarafından reddedilir. Ölçü birimli ilaçta `doseMeasureUnit ≤ dose` kuralı.

## 8. Gereksinimler
#### SWREQ-MGR-MED-001: İlaç ana verisi
- **İfade:** Sistem, ilaç ve tıbbi sarf kayıtlarının tanım sözlükleriyle birlikte oluşturulmasına, güncellenmesine ve silinmesine izin vermelidir.
- **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-MEDICINE-*, SWREQ-CORE-MEDICINE-*, SWREQ-DATA-MEDICINE-*, tanım sözlükleri (`CORE/DATA-{DOSAGE,DRUGCLASS,DRUGTYPE,INGREDIENT,MATERIALTYPE,UNIT}-*`)

#### SWREQ-MGR-MED-002: Güvenlik bayrakları
- **İfade:** Sistem, ilacın karekod, şahitli alım, şahitli fire/imha, sayım tipi, Al-Ver, RFID, kamera kaydı ve imha yetkisi bayraklarının tanımlanmasına izin vermeli; bu bayraklar client kabin işlemlerinin kontrol adımlarını belirler.
- **Risk:** HAZ-A2, HAZ-A7, HAZ-A9 · **Parametre:** §3 · **Doğrulama:** T, I

#### SWREQ-MGR-MED-003: Ölçü birimi modeli
- **İfade:** Sistem, ölçü birimli ilaçta doz ve ölçü birimini almalı, ölçü biriminin dozdan büyük olmasına izin vermemelidir.
- **Kaynak:** #301 · **Risk:** HAZ-A2 · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-MED-UNIT-001

#### SWREQ-MGR-FIRM-001 / SWREQ-MGR-WARN-001 / SWREQ-MGR-KIT-001: Tanım ekranları
- **İfade:** Sistem, firma, sistem uyarı metni (konu, metin, aktiflik), kit ve kit içeriği kayıtlarının yönetilmesine izin vermelidir.
- **Parametre:** `feature.manager.kit` · **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-FIRM-UC-*, SWREQ-DATA-{FIRM,WARNING,KIT,KITCONTENT}-*

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-MED-U-001 | U | 003 | Doz 100, ölçü 120 → kaydedilemez |
| TC-MGR-MED-U-002 | U | 001 | Tıbbi sarf kaydet → `POST /MedicalConsumables` |
| TC-MGR-MED-I-001 | I | 002 | Karekodlu işaretle → client alımda karekod dialogu |
| TC-MGR-MED-I-002 | I | 002 | Kullanıcıyı imha yetkilisinden çıkar → client imhada kalem pasif |

## 10. Parametrelenebilir özellikler
§3 tablosu: her bayrak bir kurum özelliğine bağlıdır; kurumda kapalı özelliğin bayrağı formda gösterilmemelidir (ör. mobil kabin yoksa "RFID Kullanılabilir").

## 11. Tasarım notları (Claude Design)
İlaç formu uzun; bölümlere ayrılmış, güvenlik bayrakları ayrı ve vurgulu bir bölümde olmalı.

## 12. Açık konular
- Kit ekranlarının menüde rotası yok: kullanılmıyorsa kaldırılmalı, kullanılıyorsa rota eklenmeli.
- "Fire Order Yenilensin mi?" hem sistem parametresi hem ilaç bayrağı olarak var; önceliği netleşmeli.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
