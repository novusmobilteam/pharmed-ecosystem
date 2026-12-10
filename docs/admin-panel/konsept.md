# Kurum Yönetim Paneli ve Parametrik Özellikler — Konsept

- **Durum:** Fikir / konsept (#485). Henüz uygulama kararı yok, kod yazılmadı.
- **Çalışma adı:** *PharMed Kontrol Merkezi*. Yalnızca bizim ekibin kullanacağı, kurumlara verilen PharMed kurulumlarının yapılandırmasını yöneten iç panel.
- **İlgili:** [`parametre-katalogu.md`](parametre-katalogu.md), ekran dokümanlarının §10 bölümleri, [`../compliance/swreq-standardi.md`](../compliance/swreq-standardi.md) (`CMN-CONFIG` modülü), [`../compliance/risk-kaydi.md`](../compliance/risk-kaydi.md) (HAZ-A8).

---

## 1. Problem

PharMed birden çok kuruma veriliyor ve bir kurumda olan özellik başka kurumda olmayabilir: mobil kabin, serum kabini, Al-Ver, parmak izi, kamera kaydı, order'sız alım, yönlendirme gibi. Bugün bir kurumun "neyi kullandığı" **altı farklı yerde dağınık** duruyor ve hiçbirinin anlamı "bu kurumda bu özellik var" değil:

| Bugünkü yer | Örnek | Kim değiştirir | Sorun |
|---|---|---|---|
| Derleme ayarı (`--dart-define`) | `API_BASE_URL`, `RFID_RSSI_CLASSIFY`, `HOSPITAL_UTC_OFFSET_MINUTES`, `RECORDING_UPLOAD_ENABLED` | Biz, build sırasında | Değiştirmek yeni build ister; kurumda hangi değerle çalışıldığı build kaydından bulunur |
| Sistem parametresi (backend `SystemParameter`, manager Ayarlar) | `MiadDate`, `CollectOrderTime`, `WasteDescrutionTime`, `ManageCard` | Kurum yöneticisi | Ürün özelliği ile kurum tercihi ayrışmıyor; değişiklik izi yok |
| İstasyon tanımı (manager) | `drugStatus` (order'lı/order'sız), `canCreateEmergencyPatient` | Kurum yöneticisi | Kurumda hiç olmaması gereken bir özellik istasyon bazında açılabiliyor |
| Rol yetkisi / menü ağacı (backend) | Hangi menünün görüneceği | Kurum yöneticisi | Kurumun lisansında olmayan ekran, rol yetkisiyle açılabiliyor |
| Kullanıcı bayrakları (manager) | `canCollectOverdueMedication`, `isNotOrdered` | Kurum yöneticisi | Aynı sorun |
| Cihaz yerel ayarı (client) | Yazıcı, kamera, RFID gücü | Saha ekibi | Merkezde görünmüyor |

Sonuçları:
- "X kurumunda şu tarihte hangi özellikler açıktı?" sorusuna tek yerden cevap verilemiyor (hesap verebilirlik).
- Bir özelliği kurumdan kaldırmak için kod dalı veya build açmak gerekiyor.
- Hangi özellik kombinasyonunun test edildiği belli değil (IEC 62304 §8, konfigürasyon yönetimi).

## 2. Hedef

1. Kurumlar arası her farklılık **adı olan bir anahtar** olsun (`feature.*` / `param.*`), tek bir katalogda tanımlansın.
2. Bir kurumun yapılandırması **sürümlü, imzalı, denetlenebilir** tek bir paket olsun.
3. Ekranlar özellikleri **tek bir okuma noktasından** sorsun. "Bu kurumda var mı?" kararı kod dalına veya build'e değil, pakete bağlı olsun.
4. Kurum yöneticisinin değiştirebildiği tercihler ile yalnızca bizim değiştirebildiğimiz ürün kapsamı **ayrı** olsun.
5. Her parametre değerinin hangi gereksinimleri ve testleri etkilediği bilinsin.

## 3. Katman modeli

Bir özelliğin bir kullanıcı için etkin olup olmadığı yukarıdan aşağı katmanlarla belirlenir. **Üst katman kapalıysa alt katman açamaz.**

| Katman | Ne | Kim yönetir | Nerede | Örnek |
|---|---|---|---|---|
| **K0 Derleme** | Yalnızca teknik ortam | Biz (CI) | `--dart-define` | Sunucu adresi, mock donanım |
| **K1 Kurum kapsamı** (`feature.*`) | Kurumda **olan** modüller | **Yalnızca biz** | Kontrol Merkezi → imzalı paket | `feature.cabin.mobile`, `feature.intake.redirect` |
| **K2 Kurum politikası** (`param.*`) | Kurumun çalışma kuralları | Biz; "kurum değiştirebilir" işaretliler kurum yöneticisi | Paket (varsayılan) + manager (izinliyse) | `param.refill.perCellMiad`, `param.waste.windowHours` |
| **K3 İstasyon / kabin** | İstasyon ve kabin özellikleri | Kurum yöneticisi | Manager → istasyon / kabin dizaynı | `drugStatus`, rafın Al-Ver ayarı |
| **K4 Rol** | Menü ve işlem yetkisi | Kurum yöneticisi | Manager → Rol / Yetkilendirme | Menü ağacı |
| **K5 Kullanıcı** | Kişiye özel yetki | Kurum yöneticisi | Manager → Kullanıcı | `canCollectOverdueMedication` |
| **K6 Veri bayrakları** | İlaç ve malzeme özellikleri | Kurum yöneticisi | Manager → İlaç | `isQrCode`, şahit, sayım tipi |

**Etkinlik kuralı:**

```
etkin(özellik, kullanıcı) =
    K1[feature] açık
  ∧ K1'deki tüm bağımlılıkları açık          (ör. Al-Ver → kilit → serum → master)
  ∧ (K3 kuralı varsa) istasyon/kabin izin veriyor
  ∧ (K4) rol menü/işlem yetkisi var
  ∧ (K5 kuralı varsa) kullanıcı bayrağı açık
```

Bu sayede bugünkü K3–K5 ayarları **değişmeden** korunur, üstlerine bir K1 kapısı eklenir. Örneğin `canCollectOverdueMedication` kullanıcı bayrağı yalnızca `feature.intake.overdue` açık bir kurumda anlam taşır. Kapalı kurumda manager bu alanı hiç göstermez.

### 3.1 Kapalı özellik nasıl görünür

| Yer | Davranış |
|---|---|
| Backend menü ağacı | Kapalı modülün menüleri ağaçtan **düşer**. Rol yetkisi olsa bile gelmez. |
| Client / manager | Ekranlar özelliği `FeatureGate` ile ayrıca kontrol eder (savunma derinliği). Kapalı özellikle ilgili buton, segment veya alan **hiç çizilmez**; pasif gösterilmez. |
| Backend API | Kapalı modülün yazma uçları `403 FEATURE_DISABLED` döner, log'a düşer (HAZ-004). |
| Manager tanım ekranları | Kapalı özelliğe ait alanlar gizlenir (ör. serum kapalıysa kabin dizaynında serum kartı seçeneği yok). |

### 3.2 Klinik güvenlik kuralları

- Bir paket **işlem ortasında** etkili olmaz. Kabin işlemleri yapılandırmayı **kuyruk başlarken** okur ve kuyruk boyunca sabit tutar. Bugün SKT modu (`MiadDate`) bu şekilde okunuyor; aynı desen genelleştirilir.
- Lisans süresi dolması veya paket doğrulanamaması **hastaya ilaç verme akışlarını kapatmaz** (alım, acil hasta). Bu durumda son geçerli paketle devam edilir, dashboard'da ve manager'da kalıcı uyarı gösterilir, log'a yazılır.
- Güvenlikle ilgili bir kontrolü kapatan parametreler (ör. şahit, karekod zorunluluğu) katalogda **"yüksek risk"** olarak işaretlenir. Bu parametreler kurum yöneticisine açılmaz; değiştirmek için gerekçe ve ikinci onay gerekir (§5.4).

## 4. Dağıtım mimarisi

Kurum sistemleri **kapalı ağda** çalışıyor; bizim makinelerimiz kurum sunucusuna erişemiyor. Log paneli de bu yüzden kurum içinde çalışan bir paket olarak tasarlanmıştı. Bu yüzden ana yol **çevrimdışı, imzalı paket**tir.

```
┌──────────────────────┐   imzalı paket (.pmcfg)   ┌───────────────────────────┐
│ Kontrol Merkezi      │ ───────────────────────▶ │ Kurum backend'i            │
│ (bizde)              │   USB / e-posta / saha    │  - imzayı doğrular         │
│  - katalog           │                           │  - saklar, geçmişi tutar   │
│  - kurum profilleri  │                           │  - GET /api/Configuration/ │
│  - imzalama anahtarı │                           │        effective           │
└──────────────────────┘                           └─────────────┬─────────────┘
                                                                 │
                                    ┌────────────────────────────┼───────────────┐
                                    ▼                            ▼               ▼
                              pharmed-manager            pharmed-client     pharmed-hw-test
                              (yükleme sayfası,          (önbellek +        (kurum profili
                               salt-okunur görünüm)       FeatureGate)       bilgisi)
```

### 4.1 Paket

```json
{
  "schema": 1,
  "institutionId": "kurum-007",
  "institutionName": "Örnek Devlet Hastanesi",
  "packageVersion": 12,
  "issuedAt": "2026-12-10T09:00:00Z",
  "validFrom": "2026-12-10",
  "validUntil": "2027-12-31",
  "appVersionRange": ">=1.8.0 <2.0.0",
  "catalogVersion": "2026.12.1",
  "features": { "feature.cabin.mobile": false, "feature.intake.redirect": true },
  "params": { "param.refill.perCellMiad": true, "param.waste.windowHours": 24 },
  "institutionEditable": ["param.refill.perCellMiad", "param.waste.windowHours"],
  "reason": "Sözleşme ek-2: serum kabini eklendi",
  "issuedBy": "feyzullah",
  "signature": "ed25519:…"
}
```

- İmza **Ed25519**, özel anahtar yalnızca Kontrol Merkezinde. Backend ve uygulamalar yalnızca açık anahtarı taşır.
- `appVersionRange`: paket, katalogda olmayan bir anahtarı bilmeyen eski bir uygulamaya yüklenemez.
- Pakette olmayan anahtar katalogdaki **varsayılan** değeri alır. Varsayılanlar katalogla birlikte sürümlenir.

### 4.2 Kurum tarafı

- Manager'da **"Kurum Yapılandırması"** sayfası (yetkili rol): paketi yükleme, etkin değerleri salt okunur görme, paket geçmişi ve iki paket arasındaki fark.
- `institutionEditable` listesindeki parametreler manager'ın mevcut Ayarlar ekranında düzenlenebilir. Kurumun yaptığı değişiklik paketi değiştirmez, üstüne yazılır ve **denetim kaydına** düşer (kim, ne zaman, eski/yeni değer, gerekçe).
- Client açılışta `effective` yapılandırmayı çeker, yerel önbelleğe yazar (son geçerli). Dashboard'un periyodik isteklerine bir sürüm numarası eklenir, değişince yeniden çekilir.
- **İlk kurulum:** setup wizard etkin yapılandırmayı çekemezse kurulum tamamlanmaz. Yapılandırması bilinmeyen bir kabin işlem yapmamalıdır.

### 4.3 Çevrimiçi mod (ileride)

Ağına erişilebilen kurumlarda Kontrol Merkezi paketi doğrudan gönderebilir ve kurumun etkin yapılandırmasını, sürümünü ve son paket zamanını okuyabilir. Paket biçimi aynı kalır, değişen yalnızca taşıma yoludur.

## 5. Kontrol Merkezi — ekranlar (konsept)

| Ekran | İçerik |
|---|---|
| **Kurumlar** | Liste: kurum, şehir, sunucu adresi, uygulama sürümü (bildirilen), etkin paket sürümü, paket geçerlilik sonu, son paket tarihi. Filtre: süresi yaklaşan, eski sürümde kalan. |
| **Kurum detayı** | Kimlik ve iletişim, sözleşme/lisans notları, istasyon ve kabin envanteri (sahadan bildirilen), kurulu uygulamalar (client, manager, hw-test, log panel) ve sürümleri. |
| **Kurum yapılandırması** | Modül ağacı (K1) + parametreler (K2). Her satırda: katalog varsayılanı, kurum değeri, fark vurgusu, "kurum değiştirebilir" anahtarı. Bağımlılık ihlali anında uyarılır: Al-Ver açılıp kilit kapalıysa kaydedilmez. |
| **Etki önizleme** | Taslak paketin değiştirdiği her anahtar için etkilenen **ekranlar** (`SCR-…`), **gereksinimler** (`SWREQ-…`) ve bu kombinasyon için çalıştırılması gereken **test kümesi** (`TC-…`). Veri ekran dokümanlarının §10 bölümünden gelir. |
| **Paket oluştur** | Gerekçe (zorunlu), geçerlilik tarihleri, sürüm aralığı → doğrulama → imzala → `.pmcfg` indir. Yüksek riskli değişiklikte ikinci kişi onayı. |
| **Paket geçmişi** | Kurum başına tüm paketler, iki paket arasındaki fark, kim ve neden imzaladı. |
| **Profil şablonları** | Hazır başlangıç profilleri ("Yalnızca master kabin", "Master + mobil + serum", "Pilot kurum"). Yeni kurum şablondan başlar. |
| **Katalog** | Repodaki parametre kataloğunun salt okunur görünümü: anahtar, tip, varsayılan, bağımlılık, risk, ilk eklendiği sürüm. Katalog **panelde düzenlenmez**; tek kaynak repodur, uygulama sürümüyle birlikte değişir. |
| **Denetim kaydı** | Kontrol Merkezindeki tüm işlemler: giriş, paket imzalama, şablon değişikliği. |

Panelin kendisi log paneli gibi masaüstünde veya iç ağda çalışan bir web uygulaması olabilir. Erişimi yalnızca bizim ekiptedir ve iki faktörlü giriş gerekir.

## 6. Uygunluk (IEC 62304 / ISO 14971)

- **Konfigürasyon öğesi:** Kurum paketi, o kurumdaki kurulumun konfigürasyon kaydının parçasıdır (§8.1). Paket sürümü, uygulama sürümüyle birlikte sürüm notlarına ve saha kurulum kaydına yazılır.
- **Doğrulanmış değer aralığı:** Her `param.*` için katalogda izin verilen aralık vardır (ör. `param.waste.windowHours` 1–72). Aralık dışı değer paketlenemez.
- **Test matrisi:**
  - Her `feature.*` için açık ve kapalı durumları, etkilediği ekranların W/I testlerinde koşulur (test adı değeri taşır, bkz. SWREQ standardı §5).
  - Her `param.*` için varsayılan değer ve iki uç değer test edilir.
  - Bağımlı özellik çiftleri için ikili (pairwise) kombinasyon kümesi kullanılır. Tüm kombinasyonlar değil, her değer çiftinin en az bir kez birlikte göründüğü minimum küme.
  - Kontrol Merkezi bir kurum paketi için "bu kombinasyon hangi test koşusunda doğrulandı" bilgisini gösterir. Doğrulanmamış bir kombinasyon için uyarı verir.
- **Risk:** HAZ-A8 (yanlış/uyumsuz konfigürasyon). Kontrol ölçüleri: bağımlılık doğrulaması, imza, sürüm aralığı, işlem ortasında değişmeme, yüksek riskli parametrelerde çift onay, denetim kaydı.
- **Gereksinimler:** Bu mekanizma `CMN-CONFIG` modülünde gereksinim olarak yazılacaktır. Örneğin: "Sistem, imzası doğrulanamayan bir yapılandırma paketini uygulamamalıdır".

## 7. Kodda nasıl görünecek (fikir)

```dart
// pharmed_core — katalogdan üretilen anahtarlar
enum FeatureKey { cabinMobile('feature.cabin.mobile'), intakeRedirect('feature.intake.redirect'), … }

abstract interface class IInstitutionConfig {
  bool isEnabled(FeatureKey key);            // K1 + bağımlılıklar
  T param<T>(ParamKey<T> key);               // K2 (kurum değeri ?? katalog varsayılanı)
  int get version;
}
```

- **client:** `institutionConfigProvider` (Riverpod, DI). Ekran bileşeni `FeatureGate(feature: FeatureKey.intakeRedirect, child: …)`. Notifier'lar yapılandırmayı **kuyruk/işlem başında** okur.
- **manager:** Provider ile aynı arayüz. Tanım ekranlarında kapalı özelliğin alanları gizlenir.
- **Menü:** Backend ağacı zaten filtreli gelir. Client ve manager ayrıca `MenuItem.route → FeatureKey` eşlemesiyle ikinci kez filtreler.
- **Testler:** `FakeInstitutionConfig` ile her TC kendi kombinasyonunu kurar.
- **Katalog:** Bugün Markdown. Uygulama aşamasında makine okunur bir dosyaya (`docs/admin-panel/katalog.yaml`) taşınır. `FeatureKey`/`ParamKey`, Kontrol Merkezi'nin katalog ekranı ve dokümandaki tablo bu dosyadan üretilir.

## 8. Yol haritası (öneri)

| Aşama | İş | Bağımlılık |
|---|---|---|
| 0 | Katalog: ekran dokümanlarının §10 bölümleriyle doldurulur (Parti 2–4) | — |
| 1 | Backend: yapılandırma tablosu, paket doğrulama, `GET /api/Configuration/effective`, kapalı modülde menü filtresi ve `403 FEATURE_DISABLED` | Backend ekibi |
| 2 | Client + manager: `IInstitutionConfig`, `FeatureGate`, önbellek; mevcut `SystemParameter`'ların `param.*`'a eşlenmesi (backend anahtarları değişmeden) | Aşama 1 |
| 3 | Kontrol Merkezi MVP: kurumlar, yapılandırma, paket oluştur/imzala, geçmiş | Aşama 1 |
| 4 | Manager "Kurum Yapılandırması" sayfası (yükle / görüntüle / fark) | Aşama 1, 3 |
| 5 | Etki önizleme ve test matrisi entegrasyonu (izlenebilirlik raporundan beslenir) | Testler yazıldıkça |
| 6 | Çevrimiçi senkron (ağı erişilebilen kurumlar) | İhtiyaç olursa |

## 9. Açık sorular

1. Paket imzalama anahtarı kimde, nasıl yedeklenir, kaç kişi imzalayabilir?
2. Lisans süresi dolduğunda klinik olmayan özellikler (raporlar, kamera) kapanmalı mı, yoksa yalnızca uyarı mı verilmeli?
3. Kurum yöneticisi hangi parametreleri değiştirebilmeli? Bugün `SystemParameter`'ların hepsi kurumda değiştirilebiliyor.
4. Yapılandırma backend'de kurum veritabanında mı tutulacak, yoksa ayrı bir dosya olarak mı?
5. hw-test uygulaması kurum paketini okumalı mı? Örneğin kurumda olmayan bir donanımın testi gizlenebilir.
6. Menü ağacının kurum filtresi backend'de mi yapılacak (önerilen), yoksa yalnızca istemcide mi?
