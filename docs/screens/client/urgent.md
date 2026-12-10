# SCR-CLI-URGENT — Acil Hasta Sonlandır

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-URGENT` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `emergency-patient-end` |
| **Kod** | `features/urgent_patient/` (`UrgentPatientNotifier`) |
| **Durum yönetimi** | ChangeNotifier + ApiRequestMixin |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Alım ekranında acil durumda oluşturulan geçici "acil hasta" kayıtlarını ([`intake-mst.md`](intake-mst.md) SWREQ-CLI-INTAKE-005), hastanın gerçek yatış kaydıyla eşleştirip kapatmak. Böylece acil kayıt üzerinden alınan ilaçlar gerçek hastaya aktarılır.

## 2. Kullanıcı ve yetki
Menü: rol → `emergency-patient-end`.

## 3. Girdiler ve parametreler
| Parametre | Etkisi |
|---|---|
| Aktif servis | Eşleştirilecek hasta listesi |

## 4. Akış ve ekran durumları
1. Sol: **Acil Hastalar** listesi ("Acil Hasta #kod", "İlaç Alındı" / "İlaç Yok" ve "Kayıt Açık" rozetleri).
2. Acil hasta seçilince: **Acil Kayıt** (kaynak), **Alınan İlaçlar** listesi, **Eşleştirilecek Hasta** seçimi (servis hastaları).
3. **"Eşleştir ve Sonlandır"**: acil kaydı, alınan ilaçlarıyla birlikte seçilen yatışa birleştirir.
4. İlaç alınmamış acil kayıt sonlandırılamaz; yalnızca silinebilir ("Bu acil kayıt üzerinden ilaç alınmamış").
5. Seçim yokken: "Devam etmek için bir acil hasta seçin".

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetUrgentPatientsUseCase` | `GET /Patient/urgent` | Açılış, işlem sonrası |
| `GetHospitalizationsByServiceUseCase` | `GET /Patient/hospitalization/service/{serviceId}` | Eşleştirilecek hasta |
| `EndUrgentPatientUseCase` | `POST /Patient/merge` (yatış, acil yatış, reçete kalemi id'leri) | Eşleştir ve Sonlandır |
| `DeleteUrgentPatientUseCase` | `DELETE /Patient/urgent/{patientId}` | Sil |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
Servis hatası: mesaj, seçim korunur. Başarıda seçim temizlenir, liste yenilenir.

## 8. Gereksinimler
#### SWREQ-CLI-URGENT-001: Eşleştirme
- **İfade:** Sistem, acil hasta kaydını kullanıcının seçtiği gerçek yatış kaydıyla, acil kayıt üzerinden alınan tüm ilaç kalemleriyle birlikte eşleştirip kapatmalıdır.
- **Varyant:** Master · **Risk:** HAZ-A1 · **Parametre:** `feature.intake.urgentPatient` · **Doğrulama:** T

#### SWREQ-CLI-URGENT-002: İlaçsız acil kayıt
- **İfade:** Sistem, üzerinden ilaç alınmamış acil kaydın sonlandırılmasına izin vermemeli, yalnızca silinmesine izin vermelidir.
- **Varyant:** Master · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-URGENT-U-001 | U | 001 | Acil hasta (2 kalem) + yatış seçili → `submit` params 2 kalem id'si |
| TC-CLI-URGENT-U-002 | U | 002 | Kalemsiz acil kayıt → submit yok, sil mümkün |
| TC-CLI-URGENT-W-001 | W | 001 | Eşleştirilecek hasta seçilmeden buton pasif |
| TC-CLI-URGENT-I-001 | I | 001 | Alımda acil hasta oluştur + ilaç al → burada eşleştir |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.intake.urgentPatient` | Menü ve ekranın varlığı |

## 11. Tasarım notları (Claude Design)
- Kaynak (acil kayıt) ve hedef (gerçek hasta) yan yana; eşleştirme yönü görsel olarak açık olmalı. Birleştirme geri alınamaz; onay gerekir.

## 12. Açık konular
- Eşleştirme öncesi onay dialogu olup olmadığı UI güncellemesinde netleşmeli.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
