# SCR-MGR-STATION — İstasyon Kurulumu (Şube, Servis, Depo, İstasyon)

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-MGR-STATION` |
| **Uygulama** | pharmed-manager |
| **Menü rotası** | `station` |
| **Kod** | `features/station_setup/` (`StationSetupNotifier`, `station_setup_wizard_view`, parçalar: `branch`, `service`, `warehouse`, `station`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Kurumun organizasyon yapısının tanımı: şubeler, servisler (odalar ve yataklarıyla), depolar ve istasyonlar. Client kurulumu (`SCR-CLI-SETUP`) burada tanımlanan, henüz kurulmamış istasyonlardan seçim yapar.

## 2. Kullanıcı ve yetki
Menü: rol → `station`.

## 3. Girdiler ve parametreler
| Alan | Etkisi |
|---|---|
| İstasyon `drugStatus` / `medicalConsumableStatus` (order'lı / order'sız) | Client alım ekranının modu |
| İstasyon `canCreateEmergencyPatient` | Acil hasta oluşturma |
| İstasyon servisleri | Client servis seçimi, hasta filtreleri |
| İstasyon tipi, malzeme/sarf depoları | Stok hareketleri |
| İstasyon cihaz kimliği (MAC alanı) | Client kurulumu yazar |

## 4. Akış ve ekran durumları
Sekmeli/adımlı kurulum: Şube tablosu → Servis (oda/yatak) → Depo → İstasyon. Her seviyede liste + form dialogu (oluştur/düzenle/sil).

## 5. Servisler
| Use case | Endpoint |
|---|---|
| Şube | `GET` / `POST` / `PUT /Branch`, `DELETE /Branch/{id}` |
| Servis | `GET` / `POST /Service`, `PUT` / `DELETE /Service/{id}`; oda/yatak silme `DELETE /Room/{id}`, `DELETE /Bed/{id}` |
| Depo | `GET` / `POST` / `PUT /Warehouse`, `DELETE /Warehouse/{id}` |
| İstasyon | `GET` / `POST /Station`, `GET` / `PUT` / `DELETE /Station/{id}` |
| Kullanıcılar | `GET /User/type/{type}` (istasyon sorumluları) |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Bağlı kaydı olan şube/servis/istasyonun silinmesi sunucu tarafından reddedilir; mesaj gösterilir.

## 8. Gereksinimler
#### SWREQ-MGR-STATION-001: Organizasyon tanımı
- **İfade:** Sistem, şube, servis (oda ve yataklarıyla), depo ve istasyon kayıtlarının oluşturulmasına, düzenlenmesine ve silinmesine izin vermelidir.
- **Doğrulama:** T · **Eski kimlik:** SWREQ-CORE-BRANCH-UC-*, SWREQ-CORE-SERVICE-UC-*, SWREQ-CORE-STATION-UC-*, SWREQ-CORE-WAREHOUSE-UC-*, SWREQ-DATA-{BRANCH,SERVICE,STATION,WAREHOUSE}-*

#### SWREQ-MGR-STATION-002: İstasyon davranış bayrakları
- **İfade:** Sistem, istasyonun order'lı/order'sız çalışma modunu, acil hasta oluşturma iznini ve hizmet verdiği servisleri tanımlamaya izin vermelidir; bu değerler client'ta alım ve hasta filtrelerini belirler.
- **Risk:** HAZ-A1 · **Parametre:** `feature.intake.orderless`, `feature.intake.urgentPatient` (kapalıysa ilgili alanlar gizlenir) · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-STATION-U-001 | U | 001 | Servis formu kaydet → `POST /Service` |
| TC-MGR-STATION-I-001 | I | 002 | İstasyonu order'sız yap → client alımda geçiş görünmez, mod order'sız |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.intake.orderless` | `drugStatus` alanı |
| `feature.intake.urgentPatient` | `canCreateEmergencyPatient` alanı |

## 11. Tasarım notları (Claude Design)
Hiyerarşik yapı (şube → servis → oda → yatak; istasyon → servisler) tablo + form dialoglarıyla; hiyerarşi görünür olmalı.

## 12. Açık konular
—

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
