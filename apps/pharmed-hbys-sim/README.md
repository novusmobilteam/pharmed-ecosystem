# pharmed-hbys-sim — HBYS simülatörü

PharMed'e hasta gönderen dış sistemi (HBYS) taklit eden küçük masaüstü uygulaması. Test ve demo içindir; sahaya gitmez, tıbbi cihaz yazılımının parçası değildir.

**Arayüzde "HBYS" geçmez** (hiçbir dilde). Görünen ad dile göre "Hasta Kayıt" / "Patient Registry" / "Registre des patients" (ARB key `app_displayName`); Windows pencere başlığı `windows/runner/main.cpp`, macOS `macos/Runner/MainFlutterWindow.swift` içinde sabit "Hasta Kayıt". Klasör, paket ve exe adı (`pharmed_hbys_sim`) değişmedi.

## Dil desteği (TR / EN / FR)

- Dil giriş kartının sağ üstünden ve üst bardan (🌐 TR/EN/FR) seçilir; seçim Hive'da (`hbyssim_settings` kutusu) saklanır, açılışta geri yüklenir. Varsayılan Türkçe.
- Metinler uygulamaya özeldir: `lib/l10n/app_{tr,en,fr}.arb` → `SimLocalizations` (`l10n.yaml`). Simülatör metinleri paylaşılan `pharmed_ui` ARB'lerine girmez; `pharmed_ui` bileşenleri (seçim alanları, birimler) kendi `AppLocalizations`'ıyla aynı dili kullanır.
- Widget'larda `context.sim.<key>`, notifier/veri kaynağında (aktarım, mükerrer TC, doğrulama mesajları) `simL10n().<key>`. Dil değişince `main.dart` hem `setSimLocale` hem `pharmed_ui`'nin `setCurrentLocale`'ini günceller.
- Key adları `modül_tanım` kalıbında (`patients_`, `clinical_`, `transfer_`, `enumCore_` …). `@key` açıklaması yalnızca TR dosyasında (İngilizce); parametreli key'lerin `placeholders` bloğu üç dosyada da var.
- Yeni metin: üç ARB'ye ekle, sonra `apps/pharmed-hbys-sim` içinde `flutter gen-l10n` (ya da `flutter run`/`build`, `generate: true` olduğu için kendiliğinden üretir). `sim_localizations*.dart` üretilmiş dosyalardır, elle düzenlenmez.
- Sunucudan gelen hata metinleri (`e.message`) sunucunun döndürdüğü dilde gösterilir.

## Ne yapar

| Sekme / eylem | Servis |
| --- | --- |
| Giriş (PharMed kullanıcısı) | `POST /Login/login` (client/manager ile aynı) |
| **Kayıtlar** — sayfalı (50) liste, isme göre arama | `GET /DemoPatient` |
| Kayıt detayı (sağ panel, seçince güncel kayıt çekilir): başlıkta ad/TC/PharMed durumu; **Bilgiler** ve **Yatışlar ve reçeteler** sekmeleri | `GET /DemoPatient/{id}` |
| Yeni kayıt — "Örnek veri doldur" ile geçerli TC'li rastgele hasta; aynı TC'li başka kayıt varsa kaydedilmez | `GET /DemoPatient` (TC araması) → `POST /DemoPatient` |
| Düzenle (aynı TC kontrolü, kaydın kendisi hariç) | `PUT /DemoPatient/{id}` |
| Sil (onaylı; backend silinmiş olarak işaretler, PharMed'e aktarılmış hasta etkilenmez) | `DELETE /DemoPatient/{id}` |
| PharMed durumu — kayıt seçilince TC PharMed'de aranır: "PharMed'de kayıtlı (Id …)" / "PharMed'de yok" | `GET /Patient` (`filter=["tcNo","=",…]`) |
| **PharMed'e aktar** — yalnızca PharMed'de aynı TC yoksa etkin; onaydan sonra TC tekrar kontrol edilir, sonra kayıt PharMed'de yeni hasta olarak oluşturulur (kaynak id gönderilmez) | `GET /Patient` (TC) → `POST /Patient` |
| **Yatış aç** — fiziksel/yatan servis, oda, yatak, doktor (PharMed tanımlarından), yatış tarihi, bebek; rastgele 9 haneli yatış kodu | demo yatış ucu (aşağıda) |
| **Yatışı düzenle** — servis değişikliği (ör. Kardiyoloji → Dahiliye): fiziksel/yatan servis, oda, yatak, doktor, yatış tarihi, açıklama, bebek. Manager'daki yatış düzenleme formu gibi: mevcut değerlerle açılır, servis değişince oda/yatak listesi yeniden yüklenir; yatan servis fiziksel servisle aynıysa onunla birlikte değişir. Yatış kodu değişmez; taburcu yatış düzenlenmez. Yatış PharMed'deyse değişiklik oraya da yazılır (PharMed'e özgü alanlar — çıkış tarihi, renk, acil — korunur). PharMed'deki yatışın servis/oda/yatak/doktoru farklıysa kartta uyarı + **Güncellemeyi aktar** | `PUT /DemoPatientHospitalization/{id}`, PharMed'de `PUT /Patient/hospitalization/{id}` |
| **Reçete yaz** — yalnızca yatışı olan hastaya; doktor + kalemler (ilaç, doz, istem tipi, 1–6 uygulama saati, ilk doz acil / doktora sor / gerektiğinde, açıklama); rastgele 9 haneli reçete kodu. Normal akıştaki gibi başlık → kalemler; adet bazlı kalemler `CreatePrescriptionUseCase` kuralıyla bölünür | demo reçete uçları (aşağıda) |
| **Aktarım** — "Hepsini PharMed'e aktar" (hasta + yatışlar + reçeteler) ya da tek tek (hasta / yatış / reçete). Eksik üst kayıt önce aktarılır; PharMed'de olan atlanır. Aktarılmış reçetelerde PharMed'deki durumlar (aşağıda) gösterilir, kalemler penceresi PharMed'deki kalemleri açar | `POST /Patient`, `POST /Patient/hospitalization`, `POST /Prescription` + `POST /Prescription/detail/bulk` |
| **PharMed hastaları** — liste + detay; aktarımı doğrulamak için. Detayda **Yatışlar ve reçeteler** sekmesi: hastanın PharMed yatışları (servis/oda/yatak/doktor, taburcu), reçeteleri ve kalemleri (saatler, birimli doz, durumlar). Yatış burada da **Yatışı düzenle** ile değiştirilebilir (aynı form, PharMed'e kaydedilir); simülatörde karşılığı varsa (TC + yatış kodu) değişiklik oraya da yansıtılır. Simülatördeki kayıt farklıysa kartta uyarı + **Bu sisteme yansıt** | `GET /Patient`, `GET /Patient/hospitalization/all` (`patientId =`), `GET /Prescription/prescription/{yatışId}`, `GET /Prescription/prescriptionByPatientId/{hastaId}`, `PUT /Patient/hospitalization/{id}`, `GET /DemoPatient` (`tcNo =`) + `PUT /DemoPatientHospitalization/{id}` |

DemoPatient uçlarının request/response modeli `/Patient` ile aynıdır (`PatientDto`, `PatientMapper`).

### Demo yatış / reçete uçları

Sözleşmeler PharMed karşılıklarıyla birebir aynı (`HospitalizationDto`, `PrescriptionDto`, `PrescriptionItemDto`); yollar `lib/core/demo_endpoints.dart` içinde. Listeler DevExtreme grid parametreleri + aşağıdaki query parametresiyle çağrılır ve `{data, totalCount}` döner; istemci ayrıca üst kayda göre süzer.

| İş | Demo uç | PharMed karşılığı |
| --- | --- | --- |
| Hastanın yatışları | `GET /DemoPatientHospitalization?patientId=` | `GET /Patient/hospitalization/all` |
| Yatış aç | `POST /DemoPatientHospitalization` | `POST /Patient/hospitalization` |
| Yatış güncelle (servis/oda/yatak) — iki yönde: simülatörde düzenlenince PharMed'e, PharMed sekmesinde düzenlenince simülatöre yazılır | `PUT /DemoPatientHospitalization/{id}` | `PUT /Patient/hospitalization/{id}` |
| Yatışın reçeteleri | `GET /DemoPrescription?patientHospitalizationId=` | `GET /Prescription/prescription/{id}` |
| Reçete başlığı | `POST /DemoPrescription` | `POST /Prescription` |
| Reçetenin kalemleri | `GET /DemoPrescriptionDetail?prescriptionId=` | — |
| Kalemleri kaydet | `POST /DemoPrescriptionDetail/bulk` | `POST /Prescription/detail/bulk` |

Backend'de ayrıca `/{id}` GET/DELETE, yatış için `PUT /DemoPatientHospitalization/hospitalizationExit/{id}` (taburcu) ve `PUT /DemoPrescriptionDetail/bulk` var; uygulama şimdilik kullanmıyor.

### Reçete durumları

Durum PharMed'deki her kalem satırının (uygulama saati / kopya) son hareketidir (`lastMovement.type` → `PrescriptionMovementType`: Onay Bekliyor, Alım Bekliyor, Dolum Bekliyor, Uygulandı, İade Onayı Bekliyor, Eksik Bildirildi, İkmal Bekliyor …). Etiket, renk ve sıra PharMed'in tanımından gelir; görünüm client'taki `MedInfoChip` ile aynı. Reçete satırında duruma göre adet özeti (ör. "Alım Bekliyor ×2 · Uygulandı"), kalemler penceresinde her saatin durumu ("08:00 · Alım Bekliyor") gösterilir; silinmiş satırlar sayılmaz. Kaynak hastanın tüm PharMed kalemleri (`GET /Prescription/prescriptionByPatientId/{hastaId}`, tek istek). Simülatörün kendi kalemlerinde durum yoktur; durum yalnızca aktarılmış reçetelerde görünür.

### Eşleştirme (mükerrer kontrolü)

| Kayıt | Anahtar | PharMed'de arama |
| --- | --- | --- |
| Hasta | TC | `GET /Patient` (`tcNo =`) |
| Yatış | yatış kodu (`code`) | `GET /Patient/hospitalization/all` (`code =`), aynı hastanınki |
| Reçete | reçete kodu (`code`) | `GET /Prescription/prescription/{PharMed yatış id}` |

Demo yatış listesi servis/doktor/oda/yatağı yalnızca id olarak döndürür; okurken bu id'lerden nesneler tamamlanır (ortak `HospitalizationMapper.toDto` id'leri nesnelerden okur), servis ve doktor adları PharMed listelerinden çözülür. Kayıt seçilince her yatış ve reçetenin PharMed durumu ("PharMed · Id …" / "Aktarılmadı") gösterilir. Sunucu her uygulama saatini ayrı kalem satırı olarak saklar ve tekil `time` döndürür (gönderirken `time: [..]` listesi); detayda satırlar mantıksal kaleme gruplanıp saatler birlikte, doz reçete birimiyle (ör. `100 ml`, `2 adet`) gösterilir. Kalemde ilaç nesnesi gelmezse ilaç id'den çözülür. Aktarımda her satır kendi saatiyle ve ilaç nesnesiyle gönderilir, böylece miktar PharMed birimine doğru çevrilir. Reçete aktarımında kalemler demo tarafta zaten bölünmüş ve PharMed birimine çevrilmiş olduğundan yeniden bölünmez/çevrilmez (yalnızca ilaç id'si gönderilir). Servis/oda/yatak/doktor/ilaç PharMed tanımlarından seçildiği için id'ler iki tarafta aynıdır.

**TC kontrolü:** TC araması DevExtreme filtresiyle (`tcNo = …`) yapılır, yanıt istemcide de tam eşleşmeye süzülür. TC'si olmayan kayıt aktarılmaz. PharMed kontrolü yapılamazsa (servis hatası) aktarım yapılmaz; DemoPatient'teki mükerrer kontrolü yapılamazsa kayda engel olunmaz (backend karar verir). Aktarılmış bir kaydı sonradan düzenlemek PharMed'deki hastayı değiştirmez.

## Yapı

```
lib/
  main.dart, main_dev.dart, main_prod.dart   # flavor girişleri (sunucu: ApiConstants.baseUrl)
  core/
    env.dart              # flavor, APP_VERSION
    language.dart         # arayüz dili (Hive'da saklanır) + dil seçici
    providers.dart        # Riverpod DI: APIManager, auth, hasta kaynakları, oturum
    demo_endpoints.dart   # demo uç yolları (tek yer)
    clinical_sources.dart # demo yatış/reçete + PharMed eşleştirme ve aktarım (PharmedTransferService)
    patient_sources.dart  # DemoPatient datasource/repository (CRUD + TC araması), PharMed /Patient kaynağı + TC araması + aktarım
    format.dart           # tarih/cinsiyet biçimleri, TC doğrulama
    sample_patient.dart   # örnek hasta üretici
  l10n/                   # app_{tr,en,fr}.arb → SimLocalizations; l10n.dart: context.sim / simL10n()
  features/
    login/                # giriş ekranı
    patients/             # sekmeler, ortak liste+detay (PatientBrowser), kayıt formu (yeni/düzenle)
    clinical/             # yatışlar+reçeteler bölümü, yatış formu (aç/düzenle), reçete formu, aktarım (ClinicalNotifier), reçete durumları (prescription_status.dart)
```

Riverpod yalnızca DI/yaşam döngüsü için; ekran durumu `ChangeNotifier`'dadır (ADR 0001).

## Çalıştırma

```bash
dart run melos run run:hbys-sim:dev   # Windows
dart run melos run run:hbys-sim:mac   # macOS
```

Sunucu: `--dart-define=API_BASE_URL=<sunucu>` (verilmezse agena; sona `/api` kendiliğinden eklenir — bkz. kök README). VS Code'da `launch.json` içinde `toolArgs`'a yazılır. Windows paketi: Actions → *Windows Build* → app `hbys-sim`. Loglar `pharmed-hbys-sim-YYYY-MM-DD.log` olarak ortak log klasörüne yazılır, backend'e gönderilmez.
