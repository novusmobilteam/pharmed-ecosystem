# pharmed-hbys-sim — HBYS simülatörü

PharMed'e hasta gönderen dış sistemi (HBYS) taklit eden küçük masaüstü uygulaması. Test ve demo içindir; sahaya gitmez, tıbbi cihaz yazılımının parçası değildir.

**Arayüzde "HBYS" geçmez.** Görünen ad "Hasta Kayıt" (`lib/core/env.dart` → `appDisplayName`; Windows pencere başlığı `windows/runner/main.cpp`, macOS `macos/Runner/MainFlutterWindow.swift`). Klasör, paket ve exe adı (`pharmed_hbys_sim`) değişmedi.

## Ne yapar

| Sekme / eylem | Servis |
| --- | --- |
| Giriş (PharMed kullanıcısı) | `POST /Login/login` (client/manager ile aynı) |
| **Kayıtlar** — sayfalı (50) liste, isme göre arama | `GET /DemoPatient` |
| Kayıt detayı (sağ panel, seçince güncel kayıt çekilir) | `GET /DemoPatient/{id}` |
| Yeni kayıt — "Örnek veri doldur" ile geçerli TC'li rastgele hasta | `POST /DemoPatient` |
| **PharMed'e aktar** — onaydan sonra kayıt PharMed'de yeni hasta olarak oluşturulur (kaynak id gönderilmez) | `POST /Patient` |
| **PharMed hastaları** — salt okunur liste + detay; aktarımı doğrulamak için | `GET /Patient` |

DemoPatient uçlarının request/response modeli `/Patient` ile aynıdır (`PatientDto`, `PatientMapper`). Backend'de `PUT` / `DELETE /DemoPatient/{id}` de var; uygulama şimdilik kullanmıyor.

"Aktarıldı" işareti yalnızca bu oturum içindir (uygulama kapanınca sıfırlanır); aynı kayıt tekrar aktarılırsa PharMed'de yeni bir hasta oluşur.

## Yapı

```
lib/
  main.dart, main_dev.dart, main_prod.dart   # flavor girişleri (sunucu: ApiConstants.baseUrl)
  core/
    env.dart              # flavor, APP_VERSION, görünen ad
    providers.dart        # Riverpod DI: APIManager, auth, hasta kaynakları, oturum
    patient_sources.dart  # DemoPatient datasource/repository, PharMed /Patient kaynağı + aktarım
    format.dart           # tarih/cinsiyet biçimleri, TC doğrulama
    sample_patient.dart   # örnek hasta üretici
  features/
    login/                # giriş ekranı
    patients/             # sekmeler, ortak liste+detay (PatientBrowser), yeni kayıt formu
```

Riverpod yalnızca DI/yaşam döngüsü için; ekran durumu `ChangeNotifier`'dadır (ADR 0001).

## Çalıştırma

```bash
dart run melos run run:hbys-sim:dev   # Windows
dart run melos run run:hbys-sim:mac   # macOS
```

Sunucu: `--dart-define=API_BASE_URL=<sunucu>` (verilmezse agena; sona `/api` kendiliğinden eklenir — bkz. kök README). VS Code'da `launch.json` içinde `toolArgs`'a yazılır. Windows paketi: Actions → *Windows Build* → app `hbys-sim`. Loglar `pharmed-hbys-sim-YYYY-MM-DD.log` olarak ortak log klasörüne yazılır, backend'e gönderilmez.
