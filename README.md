# PharMed

Hastane ilaç kabini yönetim sistemi. Kabinlerin yanındaki dokunmatik kiosk uygulaması, eczane/yönetim için masaüstü yönetim paneli, cihaz loglarını izleme paneli ve ortak paketler bu monorepo'da. Yazılım IEC 62304 Class B tıbbi cihaz yazılımı olarak geliştirilir; kodda `SWREQ-…` izlenebilirlik etiketleri ve `MedLogger` ile yapılandırılmış loglama kullanılır.

> **Bu dosyayı güncel tutun.** Build adımı, GitHub Actions iş akışı, flavor, `--dart-define` ayarı, yeni bir uygulama/paket ya da çalıştırma komutu değiştiğinde README aynı PR'da güncellenir.

## İçindekiler

- [Parçalar](#parçalar)
- [Gereksinimler](#gereksinimler)
- [İlk kurulum](#ilk-kurulum)
- [Flavor'lar](#flavorlar)
- [Test sürümleri: bilgisayar ve kabin](#test-sürümleri-bilgisayar-ve-kabin)
- [Cihaz kimliği](#cihaz-kimliği)
- [Bilgisayarda birden çok kabin (test cihazı)](#bilgisayarda-birden-çok-kabin-test-cihazı)
- [Windows'ta çalıştırma ve derleme](#windowsta-çalıştırma-ve-derleme)
- [macOS'ta çalıştırma ve derleme](#macosta-çalıştırma-ve-derleme)
- [Kuruma özel sunucu ile build](#kuruma-özel-sunucu-ile-build)
- [Derleme ayarları (`--dart-define`)](#derleme-ayarları---dart-define)
- [GitHub Actions](#github-actions)
- [Log paneli](#log-paneli)
- [Cihazdaki loglar](#cihazdaki-loglar)
- [Donanım dokümanları](#donanım-dokümanları)
- [Ekran ve uygunluk dokümanları](#ekran-ve-uygunluk-dokümanları)
- [Geliştirme akışı](#geliştirme-akışı)

## Parçalar

| Klasör | Ne | Teknoloji | Nerede çalışır |
| --- | --- | --- | --- |
| `apps/pharmed-client` | Kiosk uygulaması: ilaç alım, iade, dolum, sayım, boşaltma, imha; kabin donanımı (RS485, RFID), parmak izi, fiş yazıcı, kamera kaydı | Flutter, Riverpod | Kabin yanındaki Windows kiosk |
| `apps/pharmed-manager` | Yönetim paneli: ilaç/kullanıcı/rol/istasyon tanımları, reçete onayı, raporlar | Flutter, Provider/ChangeNotifier | Windows masaüstü |
| `apps/pharmed-hw-test` | Saha teknisyenleri için donanım test uygulaması (istasyondan bağımsız): hat taraması (yönetim kartları a–p), kart taraması (tip/tanım eşleşmesi, kübik göz yoklama), master çekmece/kübik/serum testi, mobil kabin çekmece testi, serum kabini kapak keşfi, RFID okuyucu testi (TCP / RS232), ham komut konsolu, test raporu. Ayrıntı: [`apps/pharmed-hw-test/README.md`](apps/pharmed-hw-test/README.md) | Flutter, Riverpod | Kabin bilgisayarı (Windows) |
| `apps/pharmed-hbys-sim` | HBYS simülatörü (test aracı, sahaya gitmez; arayüzde "Hasta Kayıt" adıyla görünür, "HBYS" geçmez; TR / EN / FR dil desteği, uygulamaya özel ARB'ler): PharMed hesabıyla giriş; **Kayıtlar** sekmesi `/DemoPatient` (liste, detay, yeni kayıt, düzenleme, silme; aynı TC'li mükerrer kayıt engeli) ve seçili kaydı PharMed'e aktarma (`POST /Patient`; PharMed'de aynı TC varsa aktarılmaz); kayda demo yatış açma ve mock reçete yazma, hasta + yatış + reçeteyi hepsi birden ya da tek tek PharMed'e aktarma (normal uçlarla; yatış/reçete kodu ile mükerrer kontrolü); **PharMed hastaları** sekmesi `GET /Patient` salt okunur liste. Ayrıntı: [`apps/pharmed-hbys-sim/README.md`](apps/pharmed-hbys-sim/README.md) | Flutter, Riverpod (DI) + ChangeNotifier | Windows / macOS masaüstü |
| `apps/pharmed-log-panel` | Kiosk ve sunucu loglarını izleme paneli: sorun grupları, log gezgini, istek izi, teşhis kartı, sunucu hataları | Vite, React, TypeScript | Tarayıcı (statik dosyalar) |
| `apps/pharmed-widgetbook` | `pharmed_ui` bileşen kataloğu | Flutter, Widgetbook | Tarayıcı / Windows |
| `packages/pharmed_core` | Domain: entity'ler, use case'ler, `Result<T>`, `AppException` | Dart | client + manager |
| `packages/pharmed_data` | Veri katmanı: `APIManager`, remote/local datasource'lar, repository'ler, ağ loglama | Dart, Dio, Hive | client + manager |
| `packages/pharmed_hardware` | Kabin donanımı servisleri: RS485 seri port, yönetim/çekmece/kübik kart komutları, UHFEx10 RFID okuyucu — TCP ya da RS232 (gerçek + mock); Hikvision IP kamera kurulumu (SADP ile ağda bulma, ISAPI ile etkinleştirme / kayıt hesabı / IP). Protokol: [`docs/hardware/rs485-protokol.md`](docs/hardware/rs485-protokol.md) | Flutter, flutter_libserialport | client + manager (RFID) + hw-test |
| `packages/pharmed_ui` | Tasarım sistemi (`MedColors`, `MedTextStyles`…), ortak widget'lar, l10n (TR/EN/FR), `MedLogger` | Flutter | client + manager |
| `packages/pharmed_utils` | Ortak yardımcılar | Dart | client + manager |

Her uygulamanın kendi README'si o uygulamaya özel ayrıntıları içerir.

## Gereksinimler

| Araç | Sürüm | Not |
| --- | --- | --- |
| Flutter | **3.38.6** | `.fvmrc` ile sabit. [FVM](https://fvm.app) kullanıyorsanız `fvm use` yeterli |
| Dart | `^3.10.7` | Flutter ile gelir |
| Melos | `^7.5.0` | Kökte `dev_dependency`; `dart run melos <komut>` |
| Windows derleme | Visual Studio 2022, "Desktop development with C++" | Windows build için |
| macOS derleme | Xcode | macOS'ta geliştirme için |
| Node.js | 20.19+ (22 önerilir) | Yalnızca log paneli |

## İlk kurulum

```bash
git clone https://github.com/novusmobilteam/pharmed-ecosystem.git
cd pharmed-ecosystem

# Pub workspace: tüm Flutter paketleri kökten tek seferde çözülür.
flutter pub get

# Üretilen dosyalar (*.g.dart, *.freezed.dart) repoda YOK — üretilmezse
# derleme "part file not found" ile kırılır. Model değiştikçe tekrar çalıştırın.
cd packages/pharmed_data
dart run build_runner build --delete-conflicting-outputs
cd ../..
```

Melos betikleri (kökte):

| Komut | Ne yapar |
| --- | --- |
| `dart run melos run get` | Tüm paketlerde `flutter pub get` |
| `dart run melos run analyze` | Tüm paketlerde `flutter analyze` |
| `dart run melos run test` | Tüm paketlerde `flutter test` |
| `dart run melos run run:client:dev` | Client'ı dev flavor ile çalıştırır |
| `dart run melos run run:manager:dev` | Manager'ı dev flavor ile macOS'ta çalıştırır |
| `dart run melos run run:hw-test:dev` | Donanım test uygulamasını dev ortamıyla Windows'ta çalıştırır |
| `dart run melos run run:hw-test:mac` | Donanım test uygulamasını macOS'ta açar — yalnız arayüz kontrolü (seri port/kabin yok) |
| `dart run melos run run:hbys-sim:dev` | HBYS simülatörünü dev ortamıyla Windows'ta çalıştırır |
| `dart run melos run run:hbys-sim:mac` | HBYS simülatörünü macOS'ta çalıştırır |

Widgetbook kataloğu workspace dışındadır (kendi `pubspec.lock`'u var); kurulumu için `apps/pharmed-widgetbook/README.md`.

## Flavor'lar

Her Flutter uygulamasının üç giriş noktası var: `lib/main_<flavor>.dart`. Flavor derleme zamanında seçilir, çalışırken değişmez. `-t` verilmezse (`lib/main.dart`) **dev** açılır; client ve manager'da loglama ve yerel depo yine kurulur (#356). Sahaya giden build'de `-t lib/main_prod.dart` zorunludur.

| Flavor | Giriş | Servis | Ne zaman |
| --- | --- | --- | --- |
| `mock` | `lib/main_mock.dart` | Servise çıkılmaz, sahte veri | Arayüz geliştirme, demo |
| `dev` | `lib/main_dev.dart` | `https://agena.novusyazilim.com/api` (ya da `API_BASE_URL`) | Geliştirme ve test |
| `prod` | `lib/main_prod.dart` | `https://agena.novusyazilim.com/api` (ya da `API_BASE_URL`) | Sahadaki kurulum |

> `dev` ve `prod` varsayılan olarak aynı sunucuyu gösterir. Adres tek yerde tanımlıdır: `packages/pharmed_core/lib/src/constants/api_constants.dart` (`ApiConstants.baseUrl`); client ve manager `core/flavor/app_flavor.dart`, hw-test `lib/main_<flavor>.dart` üzerinden kullanır. Kurumun kendi sunucusu için bkz. [Kuruma özel sunucu ile build](#kuruma-özel-sunucu-ile-build).

Flavor'lar dev ve mock'ta konsola ayrıntılı log yazar; prod'da konsola yalnızca hatalar düşer. Üçünde de loglar cihazdaki dosyaya yazılır (bkz. [Cihazdaki loglar](#cihazdaki-loglar)).

Flavor yalnızca **hangi backend'e** gidileceğini belirler. Cihazların (seri port, kabin kartı, tepsi kilidi, RFID, parmak izi okuyucu, fiş yazıcı) gerçek mi sahte mi olacağı ayrı bir ayardır: `--dart-define=HARDWARE=mock|real` (client). Verilmezse `prod` → gerçek, `dev` ve `mock` → sahte cihaz.

## Test sürümleri: bilgisayar ve kabin

Testçilere iki client paketi gider; ikisi de gerçek API'ye (`dev`) bağlanır, yalnızca cihaz servisleri farklıdır:

| Paket | Derleme | Cihazlar | Kim kullanır |
| --- | --- | --- | --- |
| `pharmed-client-…-dev-pc-windows.zip` | `-t lib/main_dev.dart --dart-define=HARDWARE=mock` | Sahte — kabin ve diğer cihazlar "varmış gibi" davranır | Bilgisayarda test edenler |
| `pharmed-client-…-dev-kabin-windows.zip` | `-t lib/main_dev.dart --dart-define=HARDWARE=real` | Gerçek kabin donanımı | Kabinde test edenler |

- Release yayınlanınca ikisi otomatik üretilir (bkz. [GitHub Actions](#github-actions)).
- Uygulamanın sol alt köşesinde sürüm etiketi görünür: **DEV · PC — sahte cihaz** ya da **DEV · KABİN**. `prod` + gerçek cihazda etiket yoktur.
- Loglarda ve log panelinde sürüm `dev-pc` / `dev-kabin` olarak görünür (gönderimdeki `device.flavor`).
- Bilgisayar sürümünde mobil işlemlerde (dolum, alım, sayım, boşaltma) **İşlemi tamamla** kayıttan sonra sahte çekmeceyi de kapatır; fiziksel kapanış beklenmez.
- Sahte RFID okuyucuda (`RFID_REAL` verilmezse) bir mobil işlem kabini ilk kez taradıktan sonra sol altta **Sahte RFID** düğmesi çıkar. Mobil işlem taramadan önce kabini sunucunun etiket listesiyle doldurur; panelden etiket **Koy / Çıkar**, **İşlem ilaçlarını kabine koy / kabinden çıkar**, **Yabancı etiket koy** ve **Kabin listesine sıfırla** ile çekmece açıkken yapılan hareket taklit edilir. Çekmece kapanınca tarama bu listeyi okur; böylece konmayan / alınmayan ilaç, işlem dışı alım, yabancı ilaç ve Kabin Tutarsızlıkları çözümü bilgisayarda denenebilir.
- Bilgisayar sürümünde kabin taraması master (A) için kübik + birim doz + serum kartları döner. A dışındaki bir adrese tipi **Serum Kabini** olan kabin eklenirse tarama sahadaki gibi yalnızca satır 26'daki serum kartını bulur (bağımsız serum kabini). Kapak sayısı seçimi ve **Kapak Ekle** cihazsız test edilebilir.
- Kabin sürümünde tek bir cihaz eksikse yalnızca onu sahtelemek için `FINGERPRINT_MOCK=true` / `PRINTER_MOCK=true` kullanılabilir.
- Tersi de mümkün: bilgisayar sürümünde (`HARDWARE=mock`) yalnızca RFID okuyucuyu gerçek yapmak için `RFID_REAL=true`. Çekmeceler sahte kalır ("Çekmeceyi Kapat (Test)" düğmesi çalışır), kapalı çekmece taramaları gerçek okuyucuyla yapılır. Okuyucu `192.168.1.190:6000` adresinden bağlanır; bilgisayarın bu ağa erişmesi gerekir. Test cihazıyla birlikte kullanılabilir.

## Cihaz kimliği

Backend istasyonu client'ın gönderdiği cihaz kimliğiyle eşleştirir (login, `Station/byMac`, kurulum, dashboard). Bu kimlik bir MAC adresi değildir. Uygulama ilk açılışta bir UUID üretir ve dosyaya yazar, sonraki açılışlarda aynısını okur (#401):

| Sistem | Dosya |
| --- | --- |
| Windows | `%ProgramData%\PharMed\device-identity.json`; ProgramData'ya yazılamazsa `%LOCALAPPDATA%\PharMed\device-identity.json` |
| macOS | `~/Library/Application Support/PharMed/device-identity.json` (sandbox'ta uygulamanın container'ı) |

- Eskiden Windows'un kendi kimliği okunuyordu (`HKLM\SOFTWARE\Microsoft\SQMClient\MachineId`). Bu değer klonlanmış imajlarda bütün PC'lerde aynı olduğu için kabinler birbirinin istasyonuna yönlendiriliyordu. Bu değer artık yalnızca açılış logunda `systemId` olarak görünür.
- Windows'ta dosyaya bilgisayar adı da yazılır. Dosya farklı adlı bir bilgisayarda bulunursa (imajla taşınmış demektir) yeni kimlik üretilir ve `device_identity.host_changed` uyarısı loglanır. macOS'ta bilgisayar adı ağa göre değişebildiği için bu kontrol yapılmaz.
- Dosya hiçbir yere yazılamazsa kimlik yalnızca o oturumda geçerli olur ve `device_identity.not_persisted` hatası loglanır. İstasyon eşleşmez, kurulum sihirbazı açılır.
- Yeni kimlikle açılan kabin backend'de eşleşme bulamaz ve kurulum sihirbazı açılır. İstasyon seçilince istasyonun MAC alanı yeni kimlikle güncellenir. #401'den önce kurulmuş kabinler güncellemeden sonra bu adımdan bir kez geçer.
- **İmaj hazırlarken:** İmajı almadan önce `device-identity.json` dosyasını silin. Klonlanan PC'lere farklı bilgisayar adları verin; aynı ad kalırsa kopyalanan kimlik fark edilmez.
- Bir kabinin kimliğini sıfırlamak için dosyayı silip uygulamayı yeniden açın. Kabin kurulum sihirbazıyla istasyona yeniden bağlanır.
- [Test cihazı](#bilgisayarda-birden-çok-kabin-test-cihazı) seçiliyken bu kimlik kullanılmaz, test cihazının kimliği gönderilir.

## Bilgisayarda birden çok kabin (test cihazı)

Backend istasyonu cihaz kimliğiyle eşleştirir ve bir kimliğe tek kabin kurulur. Bilgisayar sürümünde (`HARDWARE=mock`, `prod` dışı) aynı makinede birden çok kabin denemek için **test cihazı** kullanılır:

- Giriş ekranının sağ üstündeki **Test cihazı** düğmesi (ya da Ayarlar › Debug) ile cihaz eklenir ve seçilir. Seçimden sonra uygulama kapanır; yeniden açıldığında seçilen cihaz olarak başlar.
- Her test cihazının kendi kimliği (`PCTEST-…`, ya da eklerken elle girilen) ve **kendi yerel verisi** vardır (kurulum durumu, kabin cache'i, oturum…). Yeni cihaza ilk girişte kabin kurulum sihirbazı açılır.
- **Bu bilgisayar** seçeneği eski davranıştır: bilgisayarın kalıcı [cihaz kimliği](#cihaz-kimliği) ve mevcut kurulum.
- Sol alt köşedeki etiket aktif cihazı gösterir: **DEV · PC — Mobil kabin**.
- Kabin sürümünde (`HARDWARE=real`) ve `prod`'da düğme görünmez, her zaman bilgisayarın kalıcı [cihaz kimliği](#cihaz-kimliği) kullanılır; sahadaki kabinin tipi buradan değiştirilemez.
- Veriler: `<veri kökü>/dev-devices/` (`registry.json` + cihaz başına `hive/` klasörü). Veri kökü Windows'ta `%LOCALAPPDATA%\PharMed`, macOS'ta `~/Library/Application Support/PharMed`.

IDE'de cihazı sabitlemek için `PHARMED_DEVICE_ID` (ve isteğe bağlı `PHARMED_DEVICE_NAME`) verilir; bu durumda ekrandan değiştirilemez. Aynı kimlik sonra ekrandan (kimlik alanına yazılarak) eklenirse aynı yerel veriyi kullanır, yani komutsuz da o cihaz olarak açılabilir:

```bash
flutter run --flavor dev -t apps/pharmed-client/lib/main_dev.dart \
  --dart-define=PHARMED_DEVICE_ID=PCTEST-MOBIL-0001 --dart-define=PHARMED_DEVICE_NAME="Mobil kabin"
```

## Windows'ta çalıştırma ve derleme

Kiosklar ve yönetim bilgisayarları Windows'tadır; sahaya giden sürüm Windows build'idir.

```bash
cd apps/pharmed-client          # ya da apps/pharmed-manager

# Geliştirme
flutter run -d windows -t lib/main_dev.dart

# Release build
flutter build windows --release -t lib/main_prod.dart --dart-define=APP_VERSION=v0.4.1
```

Çıktı: `build/windows/x64/runner/Release/` — klasörün tamamı dağıtılır (exe tek başına çalışmaz).

Visual C++ çalışma zamanı DLL'leri (`vcruntime140.dll`, `vcruntime140_1.dll`, `msvcp140.dll` vb.) build sırasında CMake (`InstallRequiredSystemLibraries`) ile exe'nin yanına kopyalanır; hedef makinede ayrıca "Microsoft Visual C++ Redistributable" kurmak gerekmez. Bu DLL'ler olmadan uygulama "VCRUNTIME140_1.dll bulunamadı" hatasıyla açılmaz.

Dikkat edilecekler:

- **Video bileşeni (media_kit):** CMake aşamasında ANGLE ve libmpv arşivleri GitHub'dan indirilir. İlk build internet ister; arşivler `build/windows/x64/*.7z` altında kalır ve sonraki build'lerde tekrar indirilmez.
- **ffmpeg (client, hw-test):** Kamera kaydı ve kamera testi için pakete girer; ayrıca kurulum gerekmez. İlk derlemede (yerel `flutter run` dahil) sabit sürümlü LGPL derleme indirilir (~170 MB), SHA-256 doğrulanır, exe'nin yanındaki `ffmpeg\` klasörüne kopyalanır; zip `build/windows/x64/` altında kalır. Sürüm ve yükseltme: [`packages/pharmed_hardware/third_party/ffmpeg/README.md`](packages/pharmed_hardware/third_party/ffmpeg/README.md). İndirmeden derlemek için `PHARMED_SKIP_FFMPEG=1` (kayıt çalışmaz). Başka bir ffmpeg kullanmak için `--dart-define=FFMPEG_PATH=C:\...\ffmpeg.exe`.
- **Kamera kurulumu (client):** Kabin Dizayn → Kamera formu ağdaki Hikvision kameraları SADP çoklu yayınıyla bulur (UDP 37020; Windows Güvenlik Duvarı ilk aramada izin isteyebilir, SADP aracı açıksa port çakışır). Fabrika ayarındaki kamerayı etkinleştirir, yalnızca izleme yetkili `pharmed` kayıt hesabını açar (şifresini uygulama üretir, DPAPI'de saklar), istenirse IP'yi değiştirir. Kameranın PC ile aynı alt ağda olması gerekir; kamera için ayrı ağ kartı önerilir.
- **Cihazlar (client):** `dev` build varsayılan olarak sahte cihazlarla çalışır; kabinde `--dart-define=HARDWARE=real` verin (bkz. [Test sürümleri](#test-sürümleri-bilgisayar-ve-kabin)).
- **Parmak izi (client, hw-test):** SecuGen / Suprema BioMini SDK DLL'leri gerekir. DLL'ler `packages/pharmed_hardware/third_party/` altındadır; client ve hw-test'in Windows CMake'i build sırasında exe'nin yanına kopyalar. Sürücü kodu (parmak izi okuyucu, ESC/POS fiş yazıcı) `pharmed_hardware` paketindedir. Okuyucusuz makinede `--dart-define=FINGERPRINT_MOCK=true`.
- **Ekran klavyesi (client, #506):** Uygulama metin alanlarında Windows dokunmatik klavyesini (TabTip) değil kendi Türkçe ekran klavyesini açar; sayısal alanlarda tuş takımı açılır, karekod okuma alanında klavye açılmaz, çekmece açıkken klavye açılmaz. Fiziksel klavye her zaman çalışır. Windows'un dokunuşta kendi klavyesini açmaması için kiosk kurulumunda dokunmatik klavyenin kendiliğinden açılması kapatılır: *Ayarlar › Zaman ve dil › Yazma › Dokunmatik klavye › "Dokunmatik klavyeyi göster: Hiçbir zaman"* (Windows 11) ya da kayıt defterinde `HKCU\Software\Microsoft\TabletTip\1.7` altında `EnableDesktopModeAutoInvoke=0` ve `TouchKeyboardAutoInvokeEnabled=0` (DWORD); kiosk kullanıcısı için yapılır. Geliştirici makinesinde ekran klavyesi `--dart-define=PHARMED_KEYBOARD=false` ile kapatılabilir.
- **Fiş yazıcı (client, hw-test):** Sahadaki EM5820 / POS-58 USB ile bağlanır ve Windows'ta yazıcı sınıfı cihaz olarak tanınır (Aygıt Yöneticisi'nde "USB Yazdırma Desteği"). Uygulama yazıcıya Windows'un dahili `usbprint` sürücüsü üzerinden doğrudan yazar: **üretici sürücüsü (POS-58) ya da Windows yazıcı kuyruğu kurmak gerekmez.** Kurulum: yazıcıyı tak → Ayarlar › Yazıcı (tek yazıcı varsa kendiliğinden seçilir) → Test fişi → Kaydet. Yazıcı port adıyla değil USB kimliğiyle (`VID_xxxx&PID_xxxx`) kaydedilir; başka USB girişine takılınca ayar bozulmaz. Seri port (USB-TTL dönüştürücü, varsayılan 9600 baud) ve Windows yazıcısı seçenekleri "Gelişmiş bağlantı ayarları"ndadır. Yazıcısız makinede `--dart-define=PRINTER_MOCK=true` — fişler PNG olarak kaydedilir.

## macOS'ta çalıştırma ve derleme

macOS geliştirme ortamı olarak kullanılır; sahaya macOS build'i gitmez ve CI'da macOS build'i yoktur.

```bash
cd apps/pharmed-client          # ya da apps/pharmed-manager
flutter run -d macos -t lib/main_dev.dart

# Gerekirse yerel release build
flutter build macos --release -t lib/main_dev.dart
# Çıktı: build/macos/Build/Products/Release/<uygulama>.app
```

Dikkat edilecekler:

- **Donanım:** Parmak izi SDK'ları ve kamera kaydı (ffmpeg) Windows'a göre kurgulandı. macOS'ta `--dart-define=FINGERPRINT_MOCK=true --dart-define=PRINTER_MOCK=true` ile ya da `mock` flavor ile çalışın.
- **Sandbox:** Uygulama macOS sandbox'ında çalışır (`macos/Runner/*.entitlements`). Dosyalar uygulamanın container'ına yazılır, örneğin loglar `~/Library/Containers/com.example.pharmedClient/Data/Library/Logs/PharMed/`.
- **Bundle id:** Şu an Flutter şablonundaki `com.example.pharmedClient`. Değiştirilirse yukarıdaki yollar da değişir.

## Kuruma özel sunucu ile build

Uygulamalar birden çok kurumda kullanılır ve her kurumun kendi sunucusu vardır. Sunucu adresi derleme zamanında `--dart-define=API_BASE_URL=<sunucu>` ile verilir; **verilmezse agena sunucusu** (`https://agena.novusyazilim.com/api`) kullanılır. Ayar client, manager, hw-test ve hbys-sim için aynıdır; `mock` flavor'da servise çıkılmadığı için etkisizdir.

- Değer sunucu köküdür: şema + IP/alan adı + port, örneğin `https://10.0.0.5:8443`. Uygulama sonuna `/api` ekler (`https://10.0.0.5:8443/api`). Swagger adresi (`/swagger/index.html`) verilmez.
- `/api` ile birlikte verilirse tekrar eklenmez; sondaki `/` atılır.
- `localhost` yalnızca backend uygulamayla **aynı makinede** çalışıyorsa doğrudur; başka bir makinedeki sunucu için o makinenin IP'si verilir.
- HTTPS sertifikası uygulamanın çalıştığı Windows makinesinde güvenilir olmalıdır (self-signed / geliştirme sertifikası "Güvenilen Kök Sertifika Yetkilileri"ne eklenir); aksi halde istekler sertifika hatasıyla düşer.

Gerçek cihazda (kabin / yönetim bilgisayarı / saha) çalışacak Windows build'leri — her komut kendi uygulama klasöründe, örnek sunucu `https://localhost:8443`:

```powershell
# pharmed-client (kabin; prod'da cihazlar varsayılan olarak gerçek)
cd apps/pharmed-client
flutter build windows --release -t lib/main_prod.dart --dart-define=API_BASE_URL=https://localhost:8443 --dart-define=HARDWARE=real --dart-define=APP_VERSION=v0.4.1

# pharmed-manager
cd apps/pharmed-manager
flutter build windows --release -t lib/main_prod.dart --dart-define=API_BASE_URL=https://localhost:8443 --dart-define=APP_VERSION=v0.4.1

# pharmed-hw-test (donanım test uygulaması)
cd apps/pharmed-hw-test
flutter build windows --release -t lib/main_prod.dart --dart-define=API_BASE_URL=https://localhost:8443 --dart-define=APP_VERSION=v0.4.1

# pharmed-hbys-sim (HBYS simülatörü, test aracı)
cd apps/pharmed-hbys-sim
flutter build windows --release -t lib/main_prod.dart --dart-define=API_BASE_URL=https://localhost:8443 --dart-define=APP_VERSION=v0.4.1
```

Çıktı her uygulamada `build/windows/x64/runner/Release/` — klasörün tamamı dağıtılır. Agena'ya giden normal build için aynı komutlardan `API_BASE_URL`'yi çıkarmak yeterlidir.

## Derleme ayarları (`--dart-define`)

Hepsi derleme zamanında verilir: `flutter run|build … --dart-define=AD=değer`. Verilmeyen ayar varsayılan değerini alır.

**Sunucu (client, manager, hw-test, hbys-sim)**

| Ayar | Varsayılan | Ne yapar |
| --- | --- | --- |
| `API_BASE_URL` | — (`https://agena.novusyazilim.com`) | Kurumun backend sunucusu (kök adres, ör. `https://10.0.0.5:8443`); uygulama sonuna `/api` ekler. Bkz. [Kuruma özel sunucu ile build](#kuruma-özel-sunucu-ile-build) |

**Genel (client)**

| Ayar | Varsayılan | Ne yapar |
| --- | --- | --- |
| `HOSPITAL_UTC_OFFSET_MINUTES` | `180` | Hastane saat dilimi (dakika, UTC'ye göre). Tarih filtreleri ("Bugün" vb.) cihaz saatiyle değil, sunucu saati + bu farkla hesaplanır; veritabanı tarihleri bu saatle tutulur |
| `APP_VERSION` | `dev` | Loglarda ve log panelinde görünen sürüm. CI otomatik verir |
| `LOG_UPLOAD_ENABLED` | `true` | Logların backend'e (`POST /api/FrontendLog/batch`) gönderimi. Kapatmak için `false` |
| `RECORDING_UPLOAD_ENABLED` | `true` | Kamera kayıtlarının backend'e yüklenmesi |

**Donanım (client)**

| Ayar | Varsayılan | Ne yapar |
| --- | --- | --- |
| `HARDWARE` | `prod`'da `real`, diğerlerinde `mock` | Cihaz servisleri: `mock` = sahte (bilgisayarda test), `real` = gerçek kabin donanımı |
| `PHARMED_DEVICE_ID`, `PHARMED_DEVICE_NAME` | — | Test cihazı kimliğini sabitler (yalnızca `HARDWARE=mock` ve `prod` dışı; bkz. [test cihazı](#bilgisayarda-birden-çok-kabin-test-cihazı)) |
| `FINGERPRINT_MOCK` | `false` | Okuyucusuz makinede sahte parmak izi okuyucu |
| `FINGERPRINT_VENDOR` | `auto` | `secugen` / `suprema` ile tek üreticiye sabitler |
| `SECUGEN_DLL_PATH`, `SECUGEN_LIVENESS`, `SECUGEN_SMART_CAPTURE`, `SECUGEN_AREA_QUALITY`, `SECUGEN_FAKE_LEVEL` | — / `true` / `true` / `50` / `0` | SecuGen ayarları |
| `BIOMINI_DLL_PATH`, `BIOMINI_CAPTURE_MODE`, `BIOMINI_LFD_LEVEL`, `BIOMINI_SECURITY_LEVEL` | — / `device` / `3` / `0` | Suprema BioMini ayarları |
| `PRINTER_MOCK` | `false` | Fişleri yazıcı yerine PNG olarak kaydeder |
| `RFID_REAL` | `false` | `HARDWARE=mock` iken yalnızca RFID okuyucuyu gerçek yapar (mobil kabini bilgisayarda gerçek okuyucuyla test etmek için). `HARDWARE=real`'de etkisiz |
| `RFID_RSSI_CLASSIFY` | `true` | Mobil kabin işlemlerinde kapalı çekmece taramalarında etiketin kabinin içinde mi yanında mı olduğu RSSI ile ayrılır (#428). Sahada yanlış karar verirse `false` ile kapatılır; o zaman yalnızca backend kabin listesi ve okundu/okunmadı bilgisi kullanılır |
| `PHARMED_KEYBOARD` | `true` | Client: metin alanlarında Pharmed ekran klavyesi (Windows dokunmatik klavyesinin yerine, #506). Fiziksel klavyeli geliştirici makinesinde `false` |
| `FFMPEG_PATH` | — | ffmpeg yolu (verilmezse paketteki `ffmpeg\ffmpeg.exe`, sonra `PATH`) |
| `CAMERA_HOST`, `CAMERA_USER`, `CAMERA_PASSWORD`, `CAMERA_CHANNEL` | — / `admin` / — / `101` | Varsayılan kamera bağlantısı (kameralar kabin dizayn ekranından da tanımlanır) |

Yeni bir ayar eklendiğinde bu tabloya da eklenir.

## GitHub Actions

### Windows Build (`.github/workflows/windows-build.yml`)

client, manager ve/veya donanım test uygulaması için Windows build'i alır ve zip olarak yayınlar.

**Ne zaman çalışır**

| Tetikleyici | Ne derlenir | Çıktı nereye gider |
| --- | --- | --- |
| Elle: Actions → "Windows Build" → Run workflow | Seçilen dal, uygulama (`client` / `manager` / `hw-test` / `hbys-sim` / `both` = client + manager / `all` = client + manager + hw-test), flavor (`dev` / `prod` / `mock`) ve client için cihaz (`both` / `pc` / `kabin`) | Çalıştırma sayfasının altındaki **Artifacts** (14 gün saklanır) |
| Release yayınlanınca (`release: published`) | Release etiketinin kodu, **dev** flavor: client `pc` + client `kabin` + manager + hw-test (HBYS simülatörü release'e girmez, yalnızca elle seçilir) | Artifacts + release'e zip olarak eklenir |

Aynı dal ve uygulama için yeni bir çalıştırma başlarsa eskisi iptal edilir.

**Adımlar**

1. `plan` (Ubuntu): release'te önce etiket biçimini ve pubspec sürümüyle uyumunu denetler (`tool/release/check_version.py`), sonra açık `safety` etiketli issue'lara bakar; release'te varsa iş akışı burada düşer, elle çalıştırmada yalnızca uyarı verir (bkz. [Geliştirme akışı](#geliştirme-akışı)). Sonra seçime göre derlenecek paket listesini üretir (client `pc` / `kabin`, manager, hw-test, hbys-sim).
2. `build` (Windows, paket başına paralel):
    1. Flutter 3.38.6 kurulur (cache'li).
    2. Kökte `flutter pub get`, ardından `packages/pharmed_data`'da `build_runner`.
    3. (hw-test ve hbys-sim hariç) media_kit'in ANGLE ve libmpv arşivleri, eklentinin kendi `CMakeLists.txt`'inden okunan adres ve MD5 ile önceden indirilip cache'lenir (geçici ağ hatalarında tekrar dener).
    4. (manager ve hbys-sim hariç) ffmpeg arşivi cache'ten geri yüklenir; yoksa CMake indirir ve SHA-256 doğrular.
    5. `flutter build windows --release -t lib/main_<flavor>.dart --build-name=<pubspec sürümü> --build-number=<çalıştırma no> --dart-define=APP_VERSION=<sürüm>`; client'ta ayrıca `--dart-define=HARDWARE=mock|real`. Sürüm: release'te etiket (ör. `v0.4.1`), elle çalıştırmada `<dal>-<kısa commit>`.
    6. Paket klasöründe VC++ runtime DLL'leri (`vcruntime140.dll`, `vcruntime140_1.dll`, `msvcp140.dll`) var mı kontrol edilir; eksikse build kırılır.
    7. (manager ve hbys-sim hariç) Pakette `ffmpeg/ffmpeg.exe` var mı ve çalışıyor mu kontrol edilir; yoksa build kırılır.
    8. `build/windows/x64/runner/Release/` zip'lenir. Ad: `<uygulama>-<YYYYMMDD-HHMM>-<etiket ya da dal-commit>-<flavor>[-pc|-kabin]-windows.zip` (saat Türkiye saati).
    9. Zip artifact olarak, release'te ayrıca release'e yüklenir.

### Release Notes (`.github/workflows/release-notes.yml`)

Release yayınlanınca (ya da elle, etiket vererek) önceki etiketten bu yana `dev`'e birleşen PR'ları ve kapattıkları issue'ları release gövdesine ekler (`tool/release/release_notes.py`). Tekrar çalıştırılırsa kendi bölümünü yeniler, elle yazılan notlara dokunmaz. Yerelde önizleme: `python3 tool/release/release_notes.py v0.4.1` (gh CLI gerekir).

### Log Panel Package (`.github/workflows/log-panel-package.yml`)

Log panelinin kapalı kurum ağları için taşınabilir Windows paketini üretir (bkz. [Log paneli](#log-paneli)).

**Tetikleme**

- **Elle:** Actions → *Log Panel Package* → *Run workflow* → branch.
- **PR:** log panelini (`apps/pharmed-log-panel/**`) ya da iş akışını değiştiren PR'larda paket derlenir; run'ın artifact'ından indirilebilir.
- **Release:** *Publish release* edildiğinde paket release'e de eklenir.

**Adımlar** (Ubuntu)

1. Node 22 ile `npm ci`, `VITE_API_SAME_ORIGIN=true npm run build`.
2. Caddy'nin Windows sürümü (`CADDY_VERSION`, iş akışında sabit) GitHub release'inden indirilir, release'in checksums dosyasıyla SHA-512 doğrulanır.
3. `PharMed-LogPaneli/` klasörü: `www/` (derlenmiş panel), `caddy.exe`, `apps/pharmed-log-panel/paket/` içeriği (`baslat.bat`, `Caddyfile`, `ayarlar.txt`, `BENIOKU.txt`), `SURUM.txt`, `CADDY-LICENSE.txt`.
4. Zip adı: `pharmed-log-panel-<YYYYMMDD-HHMM>-<etiket ya da dal-commit>-windows.zip`; artifact olarak, release'te ayrıca release'e yüklenir.

### Tests (`.github/workflows/tests.yml`)

Dart kodu değişen PR'larda katman kuralı, yasak kalıp, format, analiz ve birim testlerini çalıştırır.

**Tetikleme**

- **PR:** `packages/**`, `apps/pharmed-client/**`, `apps/pharmed-manager/**`, `apps/pharmed-hw-test/**`, `apps/pharmed-hbys-sim/**`, kök `pubspec.yaml` / `pubspec.lock` / `analysis_options.yaml`, `tool/ci/**`, `tool/compliance/**`, `docs/soup.md` ya da iş akışı değişince.
- **Elle:** Actions → *Tests* → *Run workflow* → branch. Elle çalıştırmada PR'a özel adımlar (yasak kalıp, format) atlanır.

**Adımlar** (Ubuntu, Flutter 3.38.6)

0. **SOUP listesi** (`tool/compliance/soup_report.py --check`): `pubspec.lock`'taki doğrudan bağımlılıklar `docs/soup.md` ile uyuşmuyorsa iş düşer. Bağımlılık ekleyince/yükseltince `python3 tool/compliance/soup_report.py` çalıştırılıp dosya commit edilir; yeni bir risk varsa elle yazılan risk tablosuna satır eklenir (IEC 62304 §8.1.2, #355).
1. **Katman kuralı** (`tool/ci/check_layer_deps.py`): hedef yön `utils ← core ← data / hardware ← ui ← uygulamalar`. Kurala aykırı yeni bir `package:` importu işi düşürür. Bugünkü ihlaller `tool/ci/layer_deps_allowlist.txt`'tedir; bu liste yalnızca küçülür. Bir ihlali giderince satırını silin (silinmezse uyarı verilir). Yerelde: `python3 tool/ci/check_layer_deps.py`.
2. **Yasak kalıplar** (yalnızca PR, `tool/ci/check_forbidden_patterns.py <taban>`): PR'ın **eklediği** satırlarda `lib/` altında `print(`, her yerde `GEÇİCİ` ve `badCertificateCallback` işi düşürür. Mevcut kod etkilenmez.
3. `flutter pub get` (workspace) ve `pharmed_data`'da `build_runner`.
4. **Format** (yalnızca PR): değişen `.dart` dosyaları `dart format` ile denetlenir. Satır genişliği 120 (kök ve uygulama `analysis_options.yaml` → `formatter.page_width`). Repo henüz toptan formatlanmadığı için şimdilik yalnızca **uyarı** verir.
5. `flutter analyze --no-fatal-infos --no-fatal-warnings`: `pharmed_utils`, `pharmed_core`, `pharmed_data`, `pharmed_ui`, `pharmed_hardware`, client, manager, hw-test, hbys-sim. Yalnızca **hatalar** işi düşürür; derleme hatası Windows build'den önce burada görünür. Paketlerin lint kuralları kökteki `analysis_options.yaml`'dadır (`avoid_print`, `empty_catches`, `unawaited_futures` …).
6. `apps/pharmed-client`'ta `flutter test` (cihaz gerektirmeyen testler: sahte kamera, okuyucu, yazıcı). Şablondan kalan `test/widget_test.dart` ve `main`'i olmayan (yorum satırına alınmış) test dosyaları atlanır.
7. `packages/pharmed_hardware`'de `flutter test` (seri port komut kuyruğu ve yanıt eşleştirme gibi cihazsız testler).
8. `packages/pharmed_ui`'da `flutter test` (ortak bileşenlerin widget testleri: buton, durum göstergeleri…).
9. **İzlenebilirlik raporu** (`tool/compliance/trace_report.py`): kod ve testlerdeki `SWREQ-*` / `HAZ-*` etiketlerinden gereksinim → kod → test eşlemesi (`trace.md`, `trace.csv`). Özeti iş sayfasında, tamamı **swreq-trace** artefaktında (90 gün). Bir testin hangi gereksinimi doğruladığı test dosyasının başına `// [SWREQ-…]` yazılarak belirtilir. Yerelde: `python3 tool/compliance/trace_report.py`.

CI'da macOS build'i **yoktur**; yerelde alınır.

## Log paneli

```bash
cd apps/pharmed-log-panel
npm install
npm run dev                                       # http://localhost:5173 — sahte veri
npm run build                                     # dist/ — statik dosyalar
VITE_API_BASE_URL=https://agena.novusyazilim.com npm run dev      # gerçek backend, Vite proxy üzerinden
VITE_API_BASE_URL=https://agena.novusyazilim.com npm run build    # gerçek backend'e bağlı build
```

`VITE_API_BASE_URL` verilmezse panel sahte veriyle çalışır; verilirse yönetici girişi ister (`/api/Login/login`) ve `FrontendLog` / `BackendLog` servislerinden okur. Değer `/api` olmadan sunucu kökü olmalı. `npm run dev` istekleri Vite proxy ile backend'e iletir, bu yüzden geliştirmede CORS gerekmez (`VITE_API_PROXY=false` ile kapatılır); yayınlanan `dist/` için backend'de CORS açık olmalı. `dist/` herhangi bir statik sunucudan (IIS sanal dizini dahil) yayınlanır; yönlendirme hash tabanlı olduğu için sunucuda ek ayar gerekmez. Loglar ekranındaki **Dışa aktar**, filtreye uyan en yeni N kaydı JSON/CSV/NDJSON olarak indirir; JSON/NDJSON'da kayıt ayrıntıları (context, hata, stack) da alınır. Ekranlar, kullanılan servisler ve teşhis kataloğu: `apps/pharmed-log-panel/README.md`.

**Kapalı kurum ağı: taşınabilir paket.** Backend'e yalnızca kurum ağından erişilebiliyorsa panel, o ağdaki bir Windows bilgisayarda kurulumsuz çalışan paketle açılır. Paket [Log Panel Package](#log-panel-package-githubworkflowslog-panel-packageyml) iş akışıyla üretilir. Klasör kopyalanır, `baslat.bat` çalıştırılır, tarayıcıda `http://127.0.0.1:8080` açılır. Sunucu adresi (ör. `agena.novusyazilim.com`, `https://192.168.13.34:8443`) giriş ekranında girilir ve hatırlanır; derlemeye gömülmediği için aynı paket her kurumda kullanılır. Yanındaki yerel sunucu (Caddy) istekleri seçilen backend'e iletir: backend'de CORS gerekmez, sertifika doğrulaması açıktır (sertifika Windows'ta güvenilir olmalı, client/manager'daki gibi). Ayrıntılar: `apps/pharmed-log-panel/README.md` → *Taşınabilir paket*.

## Cihazdaki yerel veri (#346)

client ve manager yerel depolarını (Hive: ayarlar, kabin tanımı önbelleği, kamera listesi, oturum) **ayrı** klasörlerde tutar. Aynı makinede ikisi birlikte açık olabilir.

| Uygulama | Windows | macOS |
| --- | --- | --- |
| client | `%LOCALAPPDATA%\PharMed\hive\client` | `~/Library/Application Support/PharMed/hive/client` |
| manager | `%LOCALAPPDATA%\PharMed\hive\manager` | `~/Library/Application Support/PharMed/hive/manager` |

- Eski sürümler Hive'ı kullanıcının **Belgeler** klasöründe, iki uygulama için ortak tutuyordu. İlk açılışta eski konumdaki ayar ve önbellek kutuları yeni klasöre **kopyalanır**; eski dosyalar diğer uygulama henüz güncellenmemiş olabileceği için yerinde bırakılır.
- **Token ve kullanıcı kutuları** (`*_auth_token`, `*_auth_user`) taşınmaz, eski konumdan silinir. Yeni konumda AES ile şifrelenir. Anahtar dosyanın yanında değil, işletim sisteminin güvenli deposundadır (Windows Kimlik Bilgisi Yöneticisi, macOS Keychain). Bu yüzden güncellemeden sonra kullanıcılar **bir kez yeniden giriş yapar**.
- Güvenli depo okunamazsa uygulama açılır, oturum şifresiz saklanır ve ERROR loglanır (`storage.secure_key_unavailable`).
- hw-test, client'ın kabin tanımını önce yeni klasörde, yoksa Belgeler'de arar (salt okunur kopya).
- Bilgisayar test sürümünde seçili test cihazının deposu değişmedi: `<veri kökü>/dev-devices/<profil>/hive`.

### Önbellek politikası (#347)

Ortak kurallar `packages/pharmed_data/lib/src/cache/cache_policy.dart` içinde (`readThrough`, `MemoryCache`, `CacheTtl`).

| Veri | Politika |
| --- | --- |
| Stok, order, hasta (işlem verisi) | Önbellek yok, her zaman ağdan |
| Kabin geometrisi (slot, göz, mobil çekmece) | 10 dk taze; sonra ağdan yenilenir |
| Çekmece tip/konfigürasyonları | 24 sa taze; sonra ağdan yenilenir |

- Ağ yoksa bayat kopya kullanılır ve WARN loglanır (`cache.stale_used`, kopyanın yaşıyla). Kopya da yoksa ağ hatası döner. `forceRefresh` bayata düşmez.
- Manager'da kabin dizaynı değişirse kiosk en geç 10 dk içinde yeni geometriyi alır. Bunu anında yapmak için backend'den dizayn sürümü bekleniyor.
- Zaman damgaları sunucu saatiyle tutulur. Önbellek biçimi değişince `CabinLocalDataSource.schemaVersion` artırılır; eski kayıtlar ilk açılışta silinir. Bozuk kayıt cache-miss sayılır.

## Cihazdaki loglar

Uygulamalar `MedLogger` kayıtlarını cihazda günlük dosyalara yazar, 14 gün saklanır: client `pharmed-client-YYYY-MM-DD.log`, manager `pharmed-manager-…`, hw-test `pharmed-hw-test-…` (#352). Klasör üçü için ortak (`pharmedLogDirectory`, pharmed_data).

| Platform | Klasör |
| --- | --- |
| Windows | `%LOCALAPPDATA%\PharMed\logs` |
| macOS | `~/Library/Logs/PharMed` (sandbox'ta container içi, bkz. macOS bölümü) |

client'ta klasöre **Ayarlar → Debug → Uygulama logları → Klasörü aç** ile ulaşılır.

**İşlem referansı ve korelasyon (#343):** Her kabin işlemi (master ekranlarda kuyruk başlarken, mobil kabinde çekmece açılırken, iade çekmecesi boşaltmada) bir akış kimliği (`flowId`) başlatır; işlem bitene ya da ekran kapanana kadar yazılan her kayıt bunu taşır ve backend'e `correlationId` olarak gider. Kullanıcıya gösterilen kabin işlemi hatalarının altında kısa hali (**Hata referansı: 7C1E2F9A**) görünür; log panelinde bu referansla aranır. Her HTTP isteği `X-Request-Id` (16 hex, logdaki `req`) ve işlem sürerken `X-Flow-Id` başlıklarını taşır. Ayrıntı: `MedLogger.beginFlow` (`packages/pharmed_ui/lib/src/logging/med_logger.dart`).

**Tekrar koruması (#348):** Stok değiştiren istekler (`idempotent: true`) ayrıca `Idempotency-Key` taşır; aynı akışta aynı istek aynı anahtarla gider, yoldayken ikinci kez gönderilmez (`net.duplicate_suppressed`). Zaman aşımında `net.mutation_outcome_unknown` WARN yazılır. Sunucu sözleşmesi: `docs/backend/idempotency.md`.

**Birim ve olay kodu:** `unit` alanı yalnızca `LogUnit` sabitlerinden gelir (`LogUnit.serial`, `LogUnit.cabin`, `LogUnit.net` …; serbest metin ya da sınıf adı yazılmaz). Kayıtlara dil bağımsız bir olay kodu eklenebilir: `MedLogger.warn(…, event: 'serial.queue_timeout')`. Olay kodu context'te `event` olarak durur; WARN/ERROR'da `errorType` yoksa backend'e `errorType` olarak gider, böylece panel sorunları mesaj metninden bağımsız gruplar. Kullanıcıya gösterilen her kabin işlemi hatası `cabin.<tür>.<neden>` koduyla loglanır. Olay kodları kademeli eklenir; şu an ağ (`net.*`), seri port (`serial.*`), işlem akışı (`flow.begin`/`flow.end`) ve kabin işlemi hataları (`cabin.*`) kodludur.

**Hata kodu (#351):** Her `AppException` dil bağımsız bir `code` (`net.timeout`, `service.server_error`, `service.rejected`, `rule.<kural>`, `printer.<neden>` …), bir `category` (`user` / `rule` / `infra` / `hardware` / `bug` — hatayı kim düzeltir), `retryable` ve `params` taşır. `message` çevrilmiş metindir ve yalnızca kullanıcıya gösterilir; loglarda `errorCode` ve `category` alanlarıyla gruplanır (panelde ayrıntıda "Hata kodu"). Ağ hataları isteğin `req` kimliğini de taşır. Boş `catch` yazılmaz: en az log ya da `// Bilinçli: <gerekçe>` yorumu (CI yeni eklenenleri yakalar).

Log politikası: işlem yapan istekler (POST/PUT/DELETE), hatalı istekler, 5 sn'yi aşan yanıtlar, uygulama kuralı redleri ve yakalanmamış hatalar yazılır.

**Kişisel veri (KVKK, #345):** Hiçbir log kaydına — debug adımları, istek/yanıt gövdeleri ve hata metinleri dahil — hasta ya da personel kimliği açık metin girmez (`LogPrivacy`, `packages/pharmed_ui/lib/src/logging/log_privacy.dart`). Üç kural uygulanır:
1. Soyad, TC kimlik no, doğum tarihi, anne/baba adı, telefon, e-posta, protokol no, sicil no, kilo/boy, parola, token gibi alanlar her zaman `***` olur.
2. Kişiye ait bir nesnede (soyad, TC no, doğum tarihi gibi alanı olan map) ad ve adres alanları da maskelenir. İlaç adı, istasyon adı ve kart adresi gibi teşhis bilgisi açık kalır.
3. Herhangi bir metinde geçen geçerli TC kimlik numarası (kontrol haneleri tutan 11 hane) ve e-posta adresi maskelenir.

Oturum bağlamında kullanıcının adı tutulmaz, yalnızca `userId` tutulur. Panel adı kendi yetkili kullanıcı listesinden çözer. Yeni bir kişisel veri alanı eklendiğinde `LogPrivacy.personalKeys`'e eklenir. Başarılı okuma istekleri yazılmaz; son 100 adım bellekte tutulur ve bir WARN/ERROR yazıldığında son 60 sn'nin (süren bir işlem varsa işlem başından beri) adımları kaydın altına "önceki adımlar" olarak eklenir. Tampon boşaltılmaz; art arda gelen hatalar da bağlamıyla yazılır.

**Donanım trafiği (#344):** Seri port (RS485) ve RFID okuyucuyla konuşulan son 200'er çerçeve (TX, RX, zaman aşımı, atılan yanıt, port olayları) yalnızca bellekte tutulur (`HardwareTrafficLog`, `packages/pharmed_hardware/lib/src/diagnostics/`). Donanım birimlerinin (`serial`, `cabin`, `rfid`, `trayLock`, `sensor`, kabin tarama/dizayn) WARN/ERROR kayıtlarına son 2 dakikanın kanal başına en fazla 30 çerçevesi `hw` alanı olarak eklenir; log panelinde kayıt detayında *Donanım trafiği* bölümünde görünür. Normal akışta dosyaya ya da sunucuya trafik yazılmaz. Ayrıntı: `packages/pharmed_data/lib/src/network/network_log_interceptor.dart`.

client ve manager'da INFO/WARN/ERROR kayıtları diskte bir kuyruğa da yazılır (client `<veri kökü>/log-outbox`, manager `<veri kökü>/log-outbox-manager`) ve arka planda `POST /api/FrontendLog/batch` ile backend'e gönderilir (`packages/pharmed_ui/lib/src/logging/shipping/`; `device.application` = `client` / `manager`). İki uygulamada da yakalanmamış Flutter/async hataları ERROR olarak yazılır. hw-test yalnızca dosyaya yazar. Gönderim oturumdaki Bearer token ile yapılır; backend kullanıcı ve istasyonu token'dan alır, bu yüzden giriş yapılmamışken kayıtlar kuyrukta bekler. Backend'in kabul ettiği/yinelenen saydığı kayıtlar kuyruktan silinir, reddettikleri tekrar gönderilmez. `LOG_UPLOAD_ENABLED=false` ile kapatılabilir.

## Donanım dokümanları

| Doküman | İçerik |
| --- | --- |
| [`docs/hardware/rs485-protokol.md`](docs/hardware/rs485-protokol.md) | Kabin kartları (yönetim, çekmece, kübik) RS485 komutları, checksum, cevap kodları, çoklu kabin kuralları |
| [`docs/hardware/tray-lock-protokol.md`](docs/hardware/tray-lock-protokol.md) | Serum avadanlık kilit kartı ve Al-Ver kartı protokolü v1.r1 (`<iSS:PHHX>`, göz maskesi), durum makinesi (`s:00`–`s:03`), cevap kodları, sahada görülenler |

## Ekran ve uygunluk dokümanları

| Doküman | İçerik |
| --- | --- |
| [`docs/screens/README.md`](docs/screens/README.md) | Client ve manager ekran envanteri (`SCR-*` kimlikleri), ekran dokümanları ve şablonu |
| [`docs/compliance/swreq-standardi.md`](docs/compliance/swreq-standardi.md) | SWREQ / SCR / TC kimlik şeması, kodda ve testte kullanım (IEC 62304 izlenebilirlik) |
| [`docs/compliance/swreq-esleme.md`](docs/compliance/swreq-esleme.md) | Koddaki eski SWREQ öneklerinin yeni modüllere eşlemesi |
| [`docs/compliance/risk-kaydi.md`](docs/compliance/risk-kaydi.md) | HAZ / RCM kaydı (taslak) |
| [`docs/compliance/cmn-gereksinimleri.md`](docs/compliance/cmn-gereksinimleri.md) | Ortak altyapı gereksinimleri (`SWREQ-CMN-*`): ağ, oturum, depo, log, hata, seri port, RFID, şahit, ölçü birimi; RCM → gereksinim izlenebilirliği |
| [`docs/compliance/teknik-degerlendirme-2026-12.md`](docs/compliance/teknik-degerlendirme-2026-12.md) | 2 Aralık 2026 teknik değerlendirmesi: bulguların ve yol haritası maddelerinin durumu |
| [`docs/admin-panel/konsept.md`](docs/admin-panel/konsept.md) | Kurum yönetim paneli (Kontrol Merkezi) ve parametrik özellikler konsepti |
| [`docs/admin-panel/parametre-katalogu.md`](docs/admin-panel/parametre-katalogu.md) | Kurum özellik (`feature.*`) ve parametre (`param.*`) kataloğu |

Bir ekranın davranışı değiştiğinde ekran dokümanı aynı PR'da güncellenir.

## Geliştirme akışı

**Dallar:** tek uzun ömürlü dal `dev` (korumalı, PR ile güncellenir, squash merge). İş dalları birleşince silinir. `main` Eylül 2026'dan beri kullanılmıyor; yeni iş gitmez.

**Sürüm ve saha build'i (#349)**

Sahaya giden her build bir etiketten çıkar; etiketsiz build sahaya gönderilmez. Böylece sahadaki sürümün hangi commit olduğu her zaman bellidir (IEC 62304 §8).

1. Sürüm numarasının tek kaynağı uygulamaların pubspec'idir: `apps/pharmed-client`, `apps/pharmed-manager`, `apps/pharmed-hw-test` hepsi aynı `version: X.Y.Z+N`. Yeni sürümde üçü birlikte, bir PR ile artırılır. Kontrol: `python3 tool/release/check_version.py`.
2. `dev`'deki commit etiketlenir: QA adayı `vX.Y.Z-rc.N`, sahaya giden `vX.Y.Z`. Etiketin X.Y.Z'si pubspec ile aynı olmalı.
3. GitHub'da bu etiketle release yayınlanır (*Publish release*; QA adayı için *pre-release* işaretlenir).
4. Otomatik olarak:
    - **Windows Build** etiketi ve pubspec'i karşılaştırır, açık `safety` issue'su varsa düşer, paketleri üretip release'e ekler. Exe dosya sürümü pubspec sürümü + çalıştırma numarası, uygulamadaki `APP_VERSION` etiketin kendisidir.
    - **Release Notes** önceki etiketten bu yana birleşen PR'ları ve kapattıkları issue'ları (önce `safety` olanlar) release gövdesine ekler. Yalnızca PR açıklamasında `Closes #N` / `Refs #N` ile anılan ve kapanmış issue'lar listelenir. Elle: Actions → "Release Notes" → etiket.

**Bir iş için:**

1. GitHub issue açılır. Etiketler: `type:*` (bug / feature / docs…), `scope:*` (client / manager / core / data / hardware…), gerekirse `area:*`, ayrıca bir `priority:*` ve gerekiyorsa `safety` (aşağıya bakın).
2. Dal: `<tür>/<issue-no>-<kısa-açıklama>`, örn. `fix/107-census-default-selection`, `feature/111-operation-failure-logging`.
3. Commit mesajı İngilizce ve kısa; gövdede `Refs #<issue-no>`.
4. `dev`'e PR açılır; açıklamada `Refs #<issue-no>`.
5. Davranışı, build'i ya da ayarları değiştiren her PR, ilgili README'yi de günceller.

**Mimari kararlar:** `docs/adr/` altında. Client'ta yeni ekranlar `ChangeNotifier` + `ApiRequestMixin` ile yazılır ([ADR 0001](docs/adr/0001-client-ekran-state-yonetimi.md)).

**Öncelik ve `safety` etiketi**

| Etiket | Anlamı |
| --- | --- |
| `priority:p0` | Bir sonraki saha build'inden önce kapanmalı. |
| `priority:p1` | Önümüzdeki 4–6 hafta. |
| `priority:p2` | Planlı iyileştirme. |
| `safety` | Hasta güvenliğini doğrudan etkileyebilecek hata ya da risk kontrolünün başarısız olması: yanlış göz/çekmece açılması, miadı geçmiş ya da yanlış ilacın verilmesi, yanlış hastaya işlem, stok miktarının yanlış kaydı gibi. |

- Bir issue `safety` ise aynı zamanda `priority:p0` olur.
- **Açık `safety` issue'su varken sahaya giden build ya da release alınmaz.** İstisna gerekiyorsa gerekçe ve geçici önlem ilgili issue'ya yazılır, release notunda belirtilir.
- `safety` issue'sunu kapatan PR'ın açıklamasında düzeltmenin sahada nasıl doğrulanacağı yazılır.
- Release'te (*Publish release*) Windows Build iş akışı açık `safety` issue'su olup olmadığına bakar; varsa build başlamadan düşer.
- Yeni bir hata bildirildiğinde ilk soru: "Bu hata yanlış ilacı, yanlış miktarı ya da yanlış hastayı etkileyebilir mi?" Cevap evetse `safety` eklenir.
