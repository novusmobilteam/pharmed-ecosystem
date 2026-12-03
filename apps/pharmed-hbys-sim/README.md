# pharmed-hbys-sim — HBYS simülatörü

PharMed'in HBYS (Hastane Bilgi Yönetim Sistemi) tarafını taklit eden küçük masaüstü uygulaması. Test ve demo içindir; sahaya gitmez, tıbbi cihaz yazılımının parçası değildir.

## Ne yapar

| Ekran / eylem | Servis |
| --- | --- |
| Giriş (PharMed kullanıcısı) | `LoginUseCase` → `POST /Login/login` (client/manager ile aynı) |
| Hasta listesi — sayfalı (50), isme göre arama | `GET /Patient` |
| Hasta detayı (sağ panel) | Listeden gelen kayıt |
| Yeni hasta — "Örnek veri doldur" ile geçerli TC'li rastgele hasta | `POST /Patient` |
| PharMed'e gönder = yatış açma: fiziksel/yatan servis, oda, yatak, doktor, yatış tarihi, bebek | `GET /Service`, `GET /Room/service/{id}`, `GET /Bed/room/{id}`, doktorlar `GET /User/roleDoctor` → `POST /Patient/hospitalization` |

Yeni backend ucu yoktur; `pharmed_data`'daki `PatientRepositoryImpl`, `HospitalizationRepositoryImpl`, `ServiceRepositoryImpl`, `UserRepositoryImpl` kullanılır. Gönderilen yatış manager'daki **Yatışlar** ekranında ve client hasta listelerinde görünür.

"Gönderildi" işareti yalnızca bu oturum içindir (uygulama kapanınca sıfırlanır); aynı hasta tekrar gönderilirse yeni bir yatış açılır.

## Yapı

```
lib/
  main.dart, main_dev.dart, main_prod.dart   # flavor girişleri (sunucu: ApiConstants.baseUrl)
  core/
    env.dart            # flavor + APP_VERSION
    providers.dart      # Riverpod DI: APIManager, auth, repository'ler, oturum
    format.dart         # tarih/cinsiyet biçimleri, TC doğrulama
    sample_patient.dart # örnek hasta üretici
  features/
    login/              # giriş ekranı
    patients/           # liste + detay + yeni hasta (PatientsNotifier: ChangeNotifier)
    admission/          # PharMed'e gönder diyaloğu (AdmissionFormNotifier: ChangeNotifier)
```

Riverpod yalnızca DI/yaşam döngüsü için; ekran durumu `ChangeNotifier`'dadır (ADR 0001).

## Çalıştırma

```bash
dart run melos run run:hbys-sim:dev   # Windows
dart run melos run run:hbys-sim:mac   # macOS
```

Kuruma özel sunucu: `--dart-define=API_BASE_URL=<sunucu>` (bkz. kök README). Windows paketi: Actions → *Windows Build* → app `hbys-sim`. Loglar `pharmed-hbys-sim-YYYY-MM-DD.log` olarak ortak log klasörüne yazılır, backend'e gönderilmez.
