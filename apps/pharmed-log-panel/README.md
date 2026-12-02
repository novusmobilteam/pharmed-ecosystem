# PharMed Log Paneli

Kiosklardan (pharmed-client) gelen logları ve backend'de yakalanmamış hataları izlemek, aynı hataları gruplamak ve yarıda kalan bir işlemin sebebini bulmak için web paneli.

## Çalıştırma

```bash
cd apps/pharmed-log-panel
npm install
npm run dev          # http://localhost:5173 — sahte veri
npm run build        # dist/ — statik dosyalar
```

Gerçek backend'e bağlamak için (değer `/api` olmadan sunucu kökü):

```bash
VITE_API_BASE_URL=https://agena.novusyazilim.com npm run dev
VITE_API_BASE_URL=https://agena.novusyazilim.com npm run build
```

`npm run dev` sırasında panel istekleri kendi adresine (`/api/...`) gönderir, Vite bunları `VITE_API_BASE_URL`'e iletir (`vite.config.ts`). Tarayıcı aynı kaynakla konuştuğu için CORS preflight göndermez; backend'in CORS ayarı geliştirmeyi etkilemez. Proxy'yi kapatıp doğrudan bağlanmak için `VITE_API_PROXY=false` verilir. `build` ve `preview` proxy kullanmaz.

Bu durumda panel açılışta **yönetici girişi** ister (`POST /api/Login/login`). Token tarayıcıda saklanır; süresi dolunca ya da backend 401 dönünce giriş ekranına dönülür. Yönetici olmayan hesapla giriş yapılamaz.

`dist/` klasörü herhangi bir statik sunucudan (IIS sanal dizini dahil) yayınlanabilir; yönlendirme hash tabanlı olduğu için sunucu tarafında ek ayar gerekmez. Backend farklı bir adreste olduğu için CORS'un panelin adresine açık olması gerekir (backend'in `OPTIONS` isteklerine 500 dönmemesi dahil, bkz. #283).

## Taşınabilir paket (kapalı kurum ağları)

Backend'e yalnızca kurum ağından erişilebiliyorsa (ör. `https://192.168.13.34:8443`) panel o ağdaki bir Windows bilgisayarda kurulum gerektirmeyen bir paketle çalışır: Node, IIS ya da internet gerekmez. Paket GitHub Actions'taki **Log Panel Package** iş akışıyla üretilir (Actions → *Log Panel Package* → *Run workflow*; release'te otomatik).

```
PharMed-LogPaneli/
  baslat.bat     çift tıklanınca yerel sunucuyu başlatır, tarayıcıda http://127.0.0.1:8080 açılır
  ayarlar.txt    PORT (varsayılan 8080)
  caddy.exe      yerel sunucu (Caddy, tek exe, Apache 2.0)
  Caddyfile      yerel sunucu ayarı (değiştirilmez)
  www/           VITE_API_SAME_ORIGIN=true ile derlenmiş panel
  BENIOKU.txt    kullanıcı için kurulum ve sorun giderme
```

Paketin kaynakları `paket/` klasöründedir (Windows satır sonları korunur, bkz. `paket/.gitattributes`).

**Nasıl çalışır**

- `VITE_API_SAME_ORIGIN=true` ile derlenen panelde sunucu adresi derlemeye gömülmez. Giriş ekranında **Sunucu adresi** alanı çıkar (`agena.novusyazilim.com`, `https://192.168.13.34:8443` …); şema yoksa https, port yoksa varsayılan port eklenir, `/api` atılır (`src/api/server.ts` → `normalizeServer`). Giriş başarılı olunca adres tarayıcıda hatırlanır; başka sunucuya geçmek için çıkış yapılır.
- İstekler panelin kendi adresine (`/api/...`) gider, hedef `X-PharMed-Server: https://host:port` başlığıyla bildirilir. Caddy bu başlığı doğrulayıp isteği o sunucuya iletir (`Origin`/`Referer` kaldırılır). Tarayıcı aynı kaynakla konuştuğu için backend'de CORS gerekmez.
- Sertifika doğrulaması **açıktır**; Caddy Windows'un güvenilen kök sertifikalarını kullanır. Sunucu sertifikası güvenilir değilse, adı çözülemezse ya da sunucuya ulaşılamazsa Caddy `502` + `X-PharMed-Proxy-Error` döner, panel giriş ekranında anlaşılır mesaj gösterir. IP ile bağlanılıyorsa sertifikanın SAN alanında o IP bulunmalıdır.
- Caddy yalnızca `127.0.0.1` dinler; özel başlık zorunlu olduğu için başka bir web sitesi yerel sunucuyu tarayıcı üzerinden kullanamaz. `baslat.bat` sistem proxy ortam değişkenlerini (`HTTP(S)_PROXY`) temizler; backend client/manager gibi doğrudan aranır.

**Yerelde paketi denemek** (Windows): `$env:VITE_API_SAME_ORIGIN="true"; npm run build`, ardından `dist/` → `paket/www/` olarak kopyalanır, [Caddy'nin Windows sürümü](https://github.com/caddyserver/caddy/releases) `paket/caddy.exe` olarak eklenir ve `baslat.bat` çalıştırılır (`www/` ve `caddy.exe` commit edilmez).

## Kullanılan servisler

| Servis | Panelde |
| --- | --- |
| `GET /api/FrontendLog` | Loglar, istek izi, kioskta öncesi/sonrası; ayrıca son 7 günün kayıtları (aşağıya bakın) |
| `GET /api/FrontendLog/{id}` | Kayıt detayı: bağlam, oturum, önceki adımlar, stack trace |
| `GET /api/BackendLog`, `GET /api/BackendLog/{id}` | Sunucu hataları ekranı; istemci kaydının detayındaki "Sunucu tarafı" bölümü |
| `GET /api/User`, `GET /api/Station` | Kullanıcı ve istasyon adları |

Backend'de gruplama ve istatistik servisi henüz yok. **Sorunlar, genel bakış grafikleri, en çoklar ve kiosk listesi** son 7 günün kayıtları çekilip panelde hesaplanır (`api/engine.ts`). Pencere ilk açılışta bir kez yüklenir, sonra 30 saniyede bir yalnızca yeni kayıtlar eklenir; 30.000 kaydı aşarsa ekranlarda uyarı görünür. Bu yüzden şimdilik:

- Sorun durumları (çözüldü / yok sayıldı) **yalnızca o tarayıcıda** saklanır.
- Kiosk sinyalleri backend'de saklanmadığı için "sessiz kiosk" tespiti yapılamaz; son kayıt zamanı gösterilir.
- Liste kayıtlarında oturum gelmediği için bu hesaplarda kullanıcı ve istasyon, backend'in gönderim token'ından aldığı değerlerdir. Kayıt detayında kaydın kendi oturumu gösterilir; ikisi farklıysa belirtilir.

İstemci kaydı ile sunucu hatası `operationId` üzerinden eşleşir: başarılı yazmalarda `relatedOperationId`, hata yanıtlarında yanıt gövdesindeki `operationId` kullanılır.

## Ekranlar

| Ekran | Ne için |
| --- | --- |
| Genel bakış | Seçili aralıkta hata/uyarı grafiği, en sık açık sorunlar, kural redleri, en çok hata veren ve en yavaş istekler |
| Sorunlar | Aynı `fingerprint`'e sahip hataların grupları; durum (açık / çözüldü / yok sayıldı), "geri döndü" uyarısı, teşhis kartı, sürüm/kiosk/kullanıcı/ekran dağılımı |
| Loglar | Zaman, seviye, istasyon, kiosk, kullanıcı, kural, sürüm, işlem ve metin filtreleri; histogram; canlı izleme; dışa aktarım (aşağıda). Filtreler URL'de durur — bağlantı paylaşılabilir |
| Kayıt detayı | Teşhis kartı, bağlam (iç içe JSON açılır), oturum, önceki adımlar, stack trace, ilgili sunucu hatası; işlemin izi, isteğin izi, kioskta öncesi/sonrası, sorun grubu bağlantıları |
| İşlem izi | Bir kabin işleminin (`correlationId`) baştan sona bütün kayıtları: ağ istekleri, donanım, kamera; aralarındaki sürelerle |
| Kiosklar | Sürüm, son kayıt, 24 saatlik hata/uyarı sayıları |
| Sunucu hataları | Backend'de yakalanmamış hatalar: istek, hata tipi, maskelenmiş parametreler, stack trace; aynı işlemin kiosk kayıtlarına bağlantı |


### İşlem referansı (#343)

Kiosktaki bir kabin işlemi (alım, dolum, sayım, mobil dolum…) başlarken bir akış kimliği üretilir ve işlem boyunca yazılan her kayıt bunu `correlationId` olarak taşır. Kullanıcıya gösterilen hata mesajının altında kısa hali yer alır: **Hata referansı: 7C1E2F9A**.

- Loglar ekranının arama kutusuna 8 karakterlik referans yazılırsa metin araması yerine o işlemin kayıtları süzülür (`correlationId` öneki).
- Kayıt detayındaki **İşlemin izi** bağlantısı işlemin bütün kayıtlarını sırayla gösterir (`#/trace?flow=<kimlik>`).
- Satırlarda kısa referans gri etiket olarak görünür; oturumdaki `flow` alanı işlemin adıdır.

### Donanım trafiği (#344)

Kioskta donanım kaynaklı bir uyarı/hata yazıldığında kayda son seri port ve RFID çerçeveleri (`context.hw`) eklenir. Kayıt detayında **Donanım trafiği** bölümünde satır satır gösterilir: `SER TX COM3 :Ya262;`, `SER RX COM3 +ok- 37ms`, `SER TO …` (yanıt gelmedi), `SER DROP …` (başka komutun geç yanıtı atıldı), `RFID TX/RX …` (hex).

### Dışa aktarım

Loglar → **Dışa aktar**: ekrandaki filtre ve zaman aralığına uyan en yeni **N kayıt** (en yeniden eskiye) indirilir.

- **Biçim:** JSON (varsayılan; üstte `exportedAt`, `server`, `filters`, `count`, altta `logs` dizisi), CSV (Excel) ya da NDJSON.
- **Ayrıntılar dahil** (JSON/NDJSON, varsayılan açık): backend listede `context`, oturum, hata, stack ve breadcrumbs döndürmediği için her kaydın ayrıntısı ayrıca alınır (`GET /api/FrontendLog/{id}`, 6 eşzamanlı istek). Hata incelemesi için gereklidir; en çok 5.000 kayıt. Ayrıntısız en çok 50.000 kayıt.
- İlerleme gösterilir, iptal edilebilir; hata olursa pencerede yazar. Dosya adı: `pharmed-logs-<YYYYMMDD-HHMM>-<kayıt sayısı>.<biçim>`.

## Yapı

```
src/
  auth.ts             Giriş, token saklama, oturum süresi
  api/types.ts        Panelin veri şekilleri ve LogApi arayüzü
  api/http.ts         Gerçek backend istemcisi (FrontendLog / BackendLog → panel şekilleri)
  api/engine.ts       Bellekteki kayıtlar üzerinde gruplama ve istatistik (iki kaynak da kullanır)
  api/mock.ts         Sahte veri: gerçekçi senaryolar
  api/fingerprint.ts  Hata gruplama anahtarı
  diagnosis.ts        Teşhis kataloğu: kural kodu / hata türü → ne oldu, sebep, kontrol adımları
  pages/              Ekranlar
  components/         Ortak bileşenler (tablo, grafik, JSON görünümü, teşhis kartı)
```

## Teşhis kataloğu

`diagnosis.ts` içindeki `RULES` haritası, pharmed-client'taki `MedLogger.ruleRejected(rule: …)` ve `setFailed(rule: …)` kodlarıyla birebir eşleşir. İstemciye yeni bir kural kodu eklendiğinde buraya da bir girdi eklenmeli; eklenmezse kayıt "Sınıflandırılmamış" görünür.
