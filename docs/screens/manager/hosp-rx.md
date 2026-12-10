# SCR-MGR-HOSP / SCR-MGR-RX / SCR-MGR-UNAPPL — Hasta Kayıt, Reçete, Uygulanmamış Reçeteler

| Alan | Değer |
|---|---|
| **Ekran kimlikleri** | `SCR-MGR-HOSP` (Hasta Kayıt / Yatış, rota `patientRegistration`), `SCR-MGR-RX` (Reçete, `prescription`), `SCR-MGR-UNAPPL` (Uygulanmamış Reçeteler, `unappliedPrescriptions`) |
| **Uygulama** | pharmed-manager |
| **Kod** | `features/hospitalization/`, `features/prescription/` (liste, detay paneli, reçete formu, şablon, geçmiş), `features/unapplied_prescriptions/` |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
- **Hasta Kayıt:** hasta ve yatış kayıtları, oda/yatak ataması, taburcu. HBYS entegrasyonu olan kurumlarda bu veriler HBYS'den gelir.
- **Reçete:** yatıştaki hastanın reçete kalemlerini inceleme; eczane onayı, reddi ve iptali; yeni reçete (sıfırdan, şablondan ya da geçmişten); mobil kabin için kaleme RFID etiketi atama.
- **Uygulanmamış Reçeteler:** alınmamış reçete kalemleri ve geciken uygulamalar.

## 2. Kullanıcı ve yetki
Menü: rol → ilgili rota. Doktor seçimi doktor rolündeki kullanıcılardan.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Aktif / taburcu filtresi | Yatış listeleri |
| Tarih aralığı | Reçete detay kalemleri (sunucuda), durum filtresi (yerelde, chip sayılarıyla) |
| HBYS entegrasyonu | Hasta/yatış/reçetenin elle girilip girilmeyeceği |

## 4. Akış ve ekran durumları
- **Hasta Kayıt:** yatış tablosu (Hasta, T.C No, Protokol No, Servis, Yatış/Çıkış Tarihi), "Yeni Yatış Oluştur" (hasta seç/oluştur → servis → oda → yatak → doktor), düzenle, hasta bilgisi düzenle, taburcu.
- **Reçete:** sol yatış listesi (aktif/taburcu), sağ detay paneli: kalemler **gün bazında gruplu**, durum chip'leri sayılı. Toplu **Onayla / Reddet / İptal**; onaydan önce kontrol, uyarı varsa "Kontrol Uyarısı" dialogu. Kalem satırında RFID etiketi ata/sil.
- **Yeni Reçete dialogu:** "Reçete oluştur veya geçmiş reçeteden içe aktar". Sekmeler: Şablonlar / Geçmiş; ilaç arama, saat ekleme, "Reçeteye Ekle (n)", "Reçeteyi Kaydet", şablon olarak kaydet.
- **Uygulanmamış:** uygulanmayanlar tablosu (hasta, oda/yatak, bekleyen adet, ilaçlar → "Malzeme Listesi" detayı) ↔ geciken uygulamalar tablosu (planlanan/uygulama zamanı, gecikme, uygulayan).

## 5. Servisler
| Use case | Endpoint |
|---|---|
| Hasta | `GET` / `POST /Patient`, `PUT /Patient/{id}` |
| Yatış | `GET /Patient/hospitalization/all`, `GET /Patient/hospitalization/currentAll`, `POST /Patient/hospitalization`, `PUT /Patient/hospitalization/{id}`, `PUT /Patient/hospitalizationExit/{id}` (taburcu) |
| Servis / oda / yatak / doktor | `GET /Service`, `GET /Room/service/{serviceId}`, `GET /Bed/room/{roomId}`, `GET /User/roleDoctor` |
| Reçete geçmişi | `GET /Prescription/prescriptionByPatientId/{patientId}` |
| Toplu işlem | `PUT /Prescription/detail/{prescriptionId}/approveBulkCheck` (kontrol), `…/approveBulk`, `…/rejectBulk`, `…/cancelBulk` |
| Yeni reçete | `POST /Prescription`, `POST /Prescription/detail/bulk` |
| Şablon | `GET` / `POST /PrescriptionTemplate`, `GET /PrescriptionTemplateDetail/{templateId}`, `POST /PrescriptionTemplateDetail/bulk` |
| RFID etiketi | `PUT /Prescription/detail/{itemId}/rfidCardTag/{epc}`, `DELETE /Prescription/detail/{itemId}/rfidCardTag` |
| İlaçlar | `GET /Material/all` |
| Uygulanmamış | `GET /Dashboard/prescriptionCollect`, `GET /Prescription/uncollectedPrescriptionMaster` |
| Geciken | `GET /Prescription/detail/overdueApplications` |

## 6. Donanım etkileşimi
RFID etiket ataması için etiket okuyucu/elle EPC girişi (eczane).

## 7. Hata ve kenar durumları
Onay kontrolü uyarısı: kullanıcı onaylarsa devam edilir. Taburcu hastanın reçetesine işlem yapılamaz (sunucu).

## 8. Gereksinimler
#### SWREQ-MGR-HOSP-001: Hasta ve yatış
- **İfade:** Sistem, hasta ve yatış kayıtlarının oluşturulmasına ve düzenlenmesine, yatışa servis/oda/yatak/doktor atanmasına ve taburcu işlemine izin vermelidir.
- **Risk:** HAZ-A1 · **Parametre:** `feature.hbys.integration` (açıkken elle kayıt kapatılabilir) · **Doğrulama:** T · **Eski kimlik:** SWREQ-DATA-HOSPITALIZATON-001, SWREQ-DATA-PATIENT-*

#### SWREQ-MGR-RX-001: Reçete inceleme ve eczane kararı
- **İfade:** Sistem, seçili yatışın reçete kalemlerini tarih aralığıyla getirmeli, gün bazında gruplamalı, durum filtresini sayılarıyla göstermeli; seçili kalemleri onaylama, reddetme ve iptal etmeye izin vermeli, onaydan önce sunucu kontrolünü çalıştırıp uyarıları göstermelidir.
- **Risk:** HAZ-A1, HAZ-A2 · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-RX-001/002, SWREQ-CORE-MED-RX-*

#### SWREQ-MGR-RX-002: Reçete oluşturma
- **İfade:** Sistem, yeni reçetenin ilaç ve uygulama saatleriyle sıfırdan, şablondan ya da hastanın geçmiş reçetesinden oluşturulmasına ve şablon olarak kaydedilmesine izin vermelidir. Ölçü birimli ilaçta doz ml olarak kaydedilmelidir.
- **Kaynak:** #301 · **Parametre:** `feature.hbys.integration` · **Doğrulama:** T · **Eski kimlik:** SWREQ-MGR-RX-FORM-*

#### SWREQ-MGR-RX-003: RFID etiketi
- **İfade:** Sistem, mobil kabine gidecek reçete kalemine RFID etiketi atanmasına ve kaldırılmasına izin vermelidir.
- **Risk:** HAZ-A1 · **Parametre:** `feature.cabin.mobile` · **Doğrulama:** T · **Eski kimlik:** SWREQ-RFID-ASSIGN-001

#### SWREQ-MGR-UNAPPL-001: Uygulanmamış ve geciken
- **İfade:** Sistem, alınmamış reçete kalemlerini hasta bazında ve geciken uygulamaları gecikme süresiyle listelemelidir.
- **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-MGR-RX-U-001 | U | RX-001 | 3 kalem, filtre "Onay bekliyor" → yerelde süzülür, chip sayıları doğru |
| TC-MGR-RX-U-002 | U | RX-001 | approveBulkCheck uyarı → dialog; onaylanınca approveBulk |
| TC-MGR-RX-U-003 | U | RX-002 | Şablondan içe aktar → kalemler + saatler forma gelir |
| TC-MGR-HOSP-U-001 | U | HOSP-001 | Servis değişince oda listesi yenilenir, yatak temizlenir |
| TC-MGR-RX-I-001 | I | RX-001, 003 | Reçete onayla + etiket ata → client mobil dolumda kalem görünür |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.hbys.integration` | Hasta/yatış/reçete oluşturma butonlarının varlığı |
| `feature.cabin.mobile` | RFID etiket ataması |

## 11. Tasarım notları (Claude Design)
Reçete detayında gün grupları, durum chip'leri ve toplu eylem çubuğu; eczanenin en sık kullandığı ekran.

## 12. Açık konular
- Manager hasta listesi için servis filtresi kuralı client'takiyle (Madde 75) hizalanmalı.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
