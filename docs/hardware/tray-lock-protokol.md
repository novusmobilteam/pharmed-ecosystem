# Avadanlık kilit kartı ve Al-Ver kartı protokolü (v1.r1)

Serum kabinindeki elektromanyetik kilitli avadanlık raflarının kilit kartı (PC ile RS485 üzerinden konuşur) ve ona bağlı Al-Ver (`+`/`−` buton) kartının protokolü. Kodda karşılığı `packages/pharmed_core/lib/src/services/tray_lock/tray_lock_protocol.dart` (`TrayLockProtocol`: komut üretimi ve cevap ayrıştırma) dosyasıdır. Sahada hw-test'in **Serum** sayfası ve **Gelişmiş araçlar → Avadanlık kilit kartı** bölümüyle test edilir.

> Bu doküman, üreticiden gelen ham protokol notlarının (`protokol_r1.txt`, `Alver_Protokol_v1_r1.txt`) düzenlenmiş halidir. **"Uygulamada"** ve **"Sahada"** ile işaretli bölümler orijinal notlarda yoktur; kodun davranışını ve sahada görülenleri anlatır. Kabin kartlarının (`Y`/`T`/`Z`) protokolü ayrıdır: [rs485-protokol.md](rs485-protokol.md).
>
> **v1.r1 (12.2026, #403):** Komut çerçevesi `<iXX:YZ>` yerine `<iSS:PHHX>` oldu; `o` komutu Al-Ver göz maskesi taşıyor. Eski çerçeve artık kullanılmıyor. Protokolün açık maddeleri #404'te toplanıyor.

- [Kapsam ve sistem yapısı](#kapsam-ve-sistem-yapısı)
- [Komut ve cevap formatı](#komut-ve-cevap-formatı)
- [Durum makinesi](#durum-makinesi)
- [Komutlar](#komutlar)
- [Al-Ver kartı](#al-ver-kartı)
- [ID değişikliği](#id-değişikliği)
- [Uygulamada](#uygulamada)
- [Sahada görülenler](#sahada-görülenler)
- [Açık noktalar](#açık-noktalar)

## Kapsam ve sistem yapısı

Bu yapı yalnızca **master kabinin serum kabininde** bulunur; mobil kabinde yoktur. Master kabin kartları, birim doz ve kübik çekmeceler bu protokolden etkilenmez. Rafta elektromanyetik kilit yoksa kilit kartı da yoktur.

| Kart | Görevi |
| --- | --- |
| **Kilit kartı** (üretici notunda "Master") | Manyetik kilit kontrolü: 8 switch (avadanlığın çekildiğini algılar), 8 mosfet (kilitleri sürer). PC ile RS485 üzerinden konuşan karttır. Al-Ver kartını kendi UART'ından yönetir. |
| **Al-Ver kartı** (slave) | Buton paneli: 8 göz × `+`/`−` (16 tuş), 8 LED. Kilit kartına UART ile bağlıdır, PC ile doğrudan konuşmaz. |

- Bağlantı: RS485, 9600 baud, 8N1. Kabin kartlarıyla **aynı hat** kullanılır.
- Kilit mantığı: **mosfet enerjili = kilitli**, enerjisiz = serbest. Elektrik kesilince bütün avadanlıklar serbest kalır (fail-open).
- Bir kilit kartı bir rafa karşılık gelir. Avadanlıklar portlara **boşluksuz, yan yana** bağlıdır: soldan sağa ilk avadanlık port 1, ikincisi port 2… Avadanlık boyutu port atlatmaz.
- Al-Ver gözleri ise raftaki **fiziksel alanlarla** eşleşir (soldan sağa `1`–`8`). Bu yüzden port numarası ile göz numarası her zaman aynı değildir.
- Al-Ver kartı artık kabine tek başına da bağlanabiliyor. Bu senaryo şimdilik desteklenmiyor (#404).

## Komut ve cevap formatı

**PC → kilit kartı:** `<iSS:PHHX>`. Çalışma komutlarının hepsi aynı uzunluktadır.

| Alan | Anlam |
| --- | --- |
| `<` `i` | Başlangıç. |
| `SS` | Kart ID, ondalık `01`–`99`. |
| `:` | Ayırıcı. |
| `P` | Port `1`–`8`. `k` ve `x` komutlarında `0`. |
| `HH` | Hex `00`–`FF` (büyük ya da küçük harf). **Yalnızca `o`'da** Al-Ver göz maskesidir; `c`, `s`, `t`, `k`, `x`'te yalnızca çerçeve uzunluğu içindir (`00` yazılır). |
| `X` | Komut harfi: `o`, `c`, `s`, `t`, `k`, `x`. |
| `>` | Bitiş. |

Örnekler: `<i01:203o>` (port 2, gözler 1 ve 2, aç), `<i01:200s>` (port 2 durumu), `<i01:000k>` (tüm kilitler enerjili).

**Kilit kartı → PC:** `/xxxx\`. Checksum yoktur; cevapta kart ID'si ve port geçmez. Kimliği uymayan komuta cevap verilmez.

| Cevap | Anlam |
| --- | --- |
| `/okkk\` | Komut uygulandı. |
| `/noo1\` | Geçersiz ID (hangi durumda döndüğü belirsiz — #404). |
| `/noo2\` | Avadanlık dışarıda, `k` / `x` yapılamaz. |
| `/noo3\` | Port `1`–`8` dışında. |
| `/noo4\` | Sistem meşgul, yeni `o` kabul edilmez. |
| `/noo5\` | Avadanlık çekilmiş, `c` yapılamaz. |
| `/noo6\` | Bilinmeyen komut. |
| `/noo7\` | `HH` hex değil (v1.r1). |
| `/s:00\` | İşlem yok ya da close tamam. İlk enerjide de bu döner. |
| `/s:01\` | Açıldı, henüz çekilmedi. |
| `/s:02\` | Avadanlık çekildi. |
| `/s:03\` | Avadanlık itildi, close (`c`) henüz gelmedi. |
| `/t:00\` … `/t:99\` | Bu porttaki Al-Ver sayısı. |

**Açılış satırı:** Kart açılışta bir kez `master_on id:01` satırını gönderir. Bu satır `/ \` çerçevesinde değildir; `TrayLockProtocol.parse` yalnızca `/…\` çerçevesine baktığı için yok sayılır.

## Durum makinesi

Kart tek durumludur: aynı anda yalnızca bir portta işlem yürür.

```
            o (port N, maske HH)       çekme (≥50 ms)            itme                       c (close)
STATE_IDLE ──────────────────► UNLOCKED ──────────────► PULLED ─────────────► PUSHED ──────────► STATE_IDLE
  s:00                         s:01  [GHHfl]           s:02  [GHHon]          s:03  [GHHof]       s:00
     ▲                           │ c (iptal) → [GHHof]
     └───────────────────────────┘
```

Köşeli parantezdeki komutlar kilit kartının Al-Ver kartına gönderdikleridir.

- Yerine itme switch ile algılanır; kart bunu kendiliğinden bildirmez, durum `s` ile sorgulanır.
- İtilen port `s:03`'te kalır; port `c` ile kapatılana kadar yeni `o` kabul edilmez (`/noo4\`). İtmede kilit enerjisi kesilmez.
- Üretici notuna göre avadanlık yeniden çekilirse yine `[GHHon]` gider ve durum `s:02` olur. **Uygulama bu senaryoyu varsaymaz** (aşağıya bakın, #404).

## Komutlar

### `o` — kilidi aç

Örnek: `<i01:203o>` (ID 01, port 2, gözler 1–2).

- Sistem boşsa kabul edilir, değilse `/noo4\`.
- Diğer bütün kilitler enerjilenir, seçilen port serbest kalır.
- Al-Ver'e `[GHHfl]`: maskedeki LED'ler yanıp söner, butonlar kilitli, sayaç 0. → `s:01`
- Avadanlık 50 ms kesintisiz çekilirse Al-Ver'e `[GHHon]`: maskedeki LED'ler sabit yanar, maskedeki `+`/`−` tuşları tek ortak sayacı değiştirir, sayaç 0'dan başlar. Kilit 2 sn sonra enerjilenir. → `s:02`
- Avadanlık itilirse Al-Ver'e `[GHHof]`: maskedeki gözler ve tuşlar kapanır, avadanlık kilitlenir. **Sayaç korunur** — `t` itmeden sonra ve `c` sonrasında da son değeri döner; yalnızca yeni `o` sıfırlar (saha 08.12.2026, #477; üretici notundaki "sayaç silinir" sahada görülmedi). → `s:03`

### `c` — iptal / portu kapat (close)

Örnek: `<i01:200c>`.

- Avadanlık henüz çekilmemişse (`s:01`): Al-Ver'e `[GHHof]`, bu portun kilidi de enerjilenir, diğer kilitler enerjili kalır. → `s:00`
- Avadanlık itilmişse (`s:03`): kilitlere dokunulmaz, işlem kapanır. → `s:00`
- Avadanlık dışarıdaysa (`s:02`): `/noo5\`. Önce itilmesi gerekir.
- **Başka port ya da işlem yokken gelen `c` donanıma dokunmaz ve `/okkk\` döner.** Bu yüzden uygulama `c` onayını tek başına kapanış saymaz (aşağıya bakın).

### `s` — durum sorgula

Örnek: `<i01:200s>`. İlgili portun durumunu döner: `/s:00\` … `/s:03\`. Aktif işlem olmayan bir port için boşta döner (sahada doğrulanacak — #403).

### `t` — Al-Ver sayısı

Örnek: `<i01:200t>` → `/t:04\`. Aktif işlemin portundaki son Al-Ver sayısını döner (`00`–`99`).

### `k` — bütün kilitler enerjili

Örnek: `<i01:000k>`.

- Avadanlık dışarıdaysa `/noo2\`.
- Değilse sekiz kilit enerjilenir, Al-Ver'e `[G00of]`, işlem kapanır.

### `x` — bütün kilitler enerjisiz

Örnek: `<i01:000x>`.

- Avadanlık dışarıdaysa `/noo2\`.
- Değilse sekiz kilidin enerjisi kesilir, Al-Ver'e `[G00of]`, işlem kapanır.

## Al-Ver kartı

Kilit kartı ile Al-Ver kartı arasındaki UART protokolü (9600 8N1). PC bu kartla doğrudan konuşmaz; bilgi amaçlı.

**Kilit kartı → Al-Ver:** `[GHHxx]` · **Al-Ver → kilit kartı:** `(ok)`, `(no)` ya da `(00)`…`(99)`.

| Maske biti | Göz | LED | Butonlar |
| --- | --- | --- | --- |
| bit0 `0x01` | 1 | LED1 | T1 (+) T2 (−) |
| bit1 `0x02` | 2 | LED2 | T3 (+) T4 (−) |
| bit2 `0x04` | 3 | LED3 | T5 (+) T6 (−) |
| bit3 `0x08` | 4 | LED4 | T7 (+) T8 (−) |
| bit4 `0x10` | 5 | LED5 | T9 (+) T10 (−) |
| bit5 `0x20` | 6 | LED6 | T11 (+) T12 (−) |
| bit6 `0x40` | 7 | LED7 | T13 (+) T14 (−) |
| bit7 `0x80` | 8 | LED8 | T15 (+) T16 (−) |

| Komut | Davranış |
| --- | --- |
| `[GHHon]` | Maskedeki LED'ler sabit yanar, diğerleri söner. Maskedeki `+`/`−` tuşları tek sayacı ortak değiştirir. Sayaç 0, flash kapanır. |
| `[GHHfl]` | Maskedeki LED'ler 200 ms aralıkla birlikte yanıp söner. Butonlar kilitli, sayaç 0. |
| `[GHHof]` | Maskedeki gözler kapanır, kalanlar olduğu gibi sürer. Maske sıfırlanırsa sayaç da silinir. |
| `[G00of]` | Bütün gözler kapanır, sayaç silinir. |

- `00` maskesi `on` ve `fl` komutlarında `(no)` döner.
- Yeni `on` ya da `fl`, önceki seçimin yerine geçer.
- **Ortak sayaç:** seçili herhangi bir `+` 1 artırır (99'da durur), `−` 1 azaltır (0'da durur). Her değişimde güncel sayı gönderilir (`(03)`). Seçili olmayan tuşlar ve flash sırasında basılan tuşlar sayılmaz.

## ID değişikliği

`<i00;XX>` — örnek `<i00;07>` (ID'yi 07 yap). Geçerli aralık `01`–`99`.

- `i00` özel adrestir; ayırıcı `:` yerine `;`.
- **Hatta tek kart varken yapılmalıdır.** Birden fazla kart varsa hepsi aynı ID'yi alır.
- Uygulamada ID değiştirilmiyor; cevabı ve kalıcılığı #404'te açık.

## Uygulamada

- **Kod:** `TrayLockProtocol.build` komutu üretir (`o` için maske zorunlu, `01`–`FF`; diğer komutlarda `00` yazılır), `TrayLockProtocol.parse` cevabı `TrayLockOk` / `TrayLockStatusResponse` / `TrayLockKeypadResponse` / `TrayLockErrorResponse` olarak ayrıştırır.
- **Hat paylaşımı:** Kabin kartlarıyla aynı `SerialCommunicationService` ve aynı kuyruk kullanılır; ayrı port açılmaz. `SerialResponseMatcher`, `<` ile başlayan komutlara yalnızca `/…\` çerçevesini kabul eder.
- **Adres ve maske (`SerumTrayAddress`):** kart ID = raf sırası (Raf 1 en üst → `01`); port = avadanlığın raftaki **sırası** (soldan sağa, boşluksuz `1`–`n`); maske = avadanlığın kapladığı **fiziksel alanlar** (alanlar soldan sağa `1`–`8`). Boş alan rafın sağında kalır.

  | Raf (soldan sağa) | Portlar | Maskeler |
  | --- | --- | --- |
  | büyük, orta, küçük | 1, 2, 3 | `0F`, `30`, `40` |
  | orta ×4 | 1, 2, 3, 4 | `03`, `0C`, `30`, `C0` |
  | orta ×2, küçük ×4 | 1–6 | `03`, `0C`, `10`, `20`, `40`, `80` |

  Rafta Al-Ver kapalı olsa da maske gönderilir: LED'ler kullanıcıya avadanlığı gösterir, sayı yok sayılır. (12.2026 öncesinde port, avadanlığın en sağdaki alanıydı ve boyuta göre port atlanıyordu; 07.12.2026'ya kadar portlar ve gözler sağdan sola sayılıyordu.)
- **Serum akışı:** kilitler serbest → serum kapağı açılır → `k` → `o` (hedef port + maske) → çekme (`s:02`) → `+`/`−` ile sayım (`t`) → yerine itme (`s:03`) → `c` ile port kapatma (`s:00`) → sonraki avadanlık ya da kapak kapanır → `x`.
- **Tek avadanlık, tek işlem:** Aynı anda yalnızca bir avadanlık açılır. Avadanlık itildiğinde işlemi tamamlanır; uygulama aynı avadanlığın tekrar çekilmeyeceğini varsayar. Bu yüzden Al-Ver sayısı aktif avadanlığa aittir ve göz başına ayrı sayı tutulmaz.
- **Al-Ver sayısının okunması:** Sayaç ancak başka bir avadanlık açılınca (farklı maske) sıfırlanır; itmede, `c` sonrasında, `k`'de ve aynı avadanlığın yeniden açılmasında korunur (saha 08.12.2026, #479). Client, avadanlık çekiliyken (`s:02`) `t`'yi 200 ms aralıkla okur (#458; ekrandaki canlı değer). İtme (`s:03`) görülünce **`c`'den önce bir kez kesin okuma** yapar ve Al-Ver kararını bu değerle verir (00 dahil) — son basış kaçmaz (#477). Çekiliyken sıfırdan farklı bir değerden `00`'a düşüş bir sonraki okumada teyit edilir. Doğrulamada referans her açılışta 0'dır (`TrayKeypadReading.fresh`).
- **Al-Ver doğrulaması (#448, #475):** Kullanıcı planlanan adedi **tam olarak** almalı/iade etmelidir; farklı miktarla tamamlama yoktur (alım ve iade).
  - Avadanlık çekiliyken değer girilir; çekili ve 3 sn giriş yoksa gösterge yanıp söner ("itmeden önce girin").
  - İtmede (`s:03`) PC her zaman `c` gönderir (kart itmede avadanlığı kilitleyip Al-Ver'i kapatıyor — itili halde giriş yapılamıyor, saha 08.12.2026).
  - Değer eşleşiyorsa hedef tamamlanır. Eşleşmiyorsa kayıt atılmaz ve aynı avadanlık **yeniden açılır** (`o`, aynı maske). Al-Ver kartı sayacı ancak **başka bir avadanlık** açılınca sıfırlar; aynı avadanlıkta kaldığı yerden sayar (saha 08.12.2026). Bu yüzden client okumayı korur (#479): kullanıcı avadanlığı çekip değeri `+`/`−` ile beklenen adede **düzeltir**. Yeniden açmadan sonra kart değişiklik olana kadar `t:00` dönebilir; taşınan değer varken bu `00` yok sayılır, itmedeki kesin okuma (#477) her zaman geçerlidir. Gösterge, avadanlık çekilene kadar itildiğindeki değeri ve "değeri N adede düzeltin" uyarısını gösterir. Döngü doğru değer girilip itilene kadar sürer.
  - **Açık nokta (#479):** aynı kuyrukta art arda iki hedef aynı avadanlıktan gelirse ikinci hedefte sayaç öncekinden devam eder.
  - 0 ile itildiyse yeniden açılan avadanlık çekilmeden "Devam Et": açma `c` ile iptal edilir, kayıt atılmaz (servis 0 adetli alımı `PN-E0234` ile reddeder); kalem alınmamış/iade edilmemiş kalır, karekod istenmez, fişe yazılmaz.
  - Gösterge: eşleşti → yeşil, girilmiş ama farklı → kırmızı, henüz girilmedi → sarı, yeniden açıldı → kırmızı ve yanıp söner.
  - #473'teki "portu açık bekletme" denendi; kart itmede kilitlediği için kaldırıldı.
- **Close doğrulaması:** Kart başka porta giden `c`'ye de `/okkk\` döndüğü için `closePort` / `cancelUnlock`, `c` sonrası portu `s` ile sorgular. `s:00` görülmezse `TrayLockFailure.closeNotConfirmed` döner.
- **Yarım kalan işlem:** Kart aktif portu döndürmez; gerekirse portlar `1`–`8` tek tek `s` ile sorgulanarak bulunur.
- **`s` kilidin fiziksel durumunu göstermez.** Kartın o porttaki işlem durumunu gösterir. `k` ya da `x` sonrası her zaman `s:00` döner.
- **hw-test araçları:** elle komut (Al-Ver maskesi alanıyla; port değişince aynı numaralı tek göze döner, avadanlığın alanlarına göre elle düzenlenir), kart ID taraması (1–16), bütün portları sorgula, canlı durum, tek port teşhisi, çek / say / it testi. Serum sayfasındaki raf tanımlı testler maskeyi avadanlık boyutundan hesaplar.

## Sahada görülenler

| Tarih | Gözlem |
| --- | --- |
| 12.10.2026 | Mıknatıslar bağlıyken `k` ya da `o` sırasında RS485 cevapları bozulabiliyor (çöp baytlar) ve kart ~1 sn meşgul kalıyor. `o` sonrası kart `s:01`'de beklemeden ~1 sn içinde `s:03`'e dönüyordu. |
| 16.10.2026 | `o` ile hedef port serbest kaldı, diğerleri kilitlendi; **port LED'i kendiliğinden yandı**. `t` panelden `+`/`−` ile girilen değeri okudu. |
| 12.11.2026 | `k` / `x` doğru çalıştı. `o` kabul edildi (`s:01`) ama fiziksel olarak hedef açılmadı (#221). |
| 17.11.2026 | Kilit kablolaması düzeltildi; tek port açma çalışıyor. **Cevap süreleri:** `o` / `k` / `x` / `c` ≈ 600 ms, `s` / `t` ≈ 100 ms; `o`'dan hemen sonraki `s` bazen 0,6–1,1 sn. **`s:01` davranışı tutarsız:** bazı denemelerde 30 sn'den uzun sabit kaldı, bazılarında 2–4 sn sonra (≈ 0,8–1 sn süren bir cevapla) `s:03`'e döndü, bazılarında `o`'dan hemen sonra `s:03` geldi. Avadanlık çekildiği hâlde **`s:02` hiç görülmedi**. `t` her zaman `00` döndü, port LED'i yanmadı (#263). |
| 23.11.2026 | Üretici firmware'i güncelledi ve AlverTest v1.0 test uygulamasını gönderdi: itilen avadanlık `s:03`'te kalıyor, port `c` ile kapatılıyor (`s:00`). hw-test bu akışa göre güncellendi (#277); saha doğrulaması bekleniyor. |
| 24.11.2026 | Saha: `o` → `s:01` → `s:02` → itme → `s:03`'te kalıyor; `s:03`'teyken yeni `o` → `/noo4\`. `c` → `/okkk\` → `s:00`, ardından `o` tekrar çalışıyor. Port kapatma kullanıcıya bırakılmamalı: `s:03` görülünce PC `c`'yi otomatik gönderir. Otomatik kapatmalı hw-test sahada sorunsuz çalıştı (#278). |
| 04.12.2026 | Avadanlık kablolaması değişti: portlar artık avadanlık sırasıyla boşluksuz (ör. 2 orta + 4 küçük → 1–6); Al-Ver gözleri fiziksel alanlarla eşleşmeye devam ediyor (#403). |
| 04.12.2026 | Üretici protokolü v1.r1'e güncelledi (`<iSS:PHHX>`, Al-Ver göz maskesi, `noo7`, açılış satırı). Client ve hw-test v1.r1'e geçirildi (#403); saha doğrulaması bekleniyor. |
| 07.12.2026 | Saha: LED'lerin hiç yanmaması kilit kartı ↔ Al-Ver bağlantısından çıktı; bağlantı düzeltilince `t` panelden girilen değerleri okudu (2, 7, 6, 3). Portlar ve Al-Ver gözleri artık **soldan sağa** sayılıyor (en soldaki avadanlık port 1, en soldaki alan göz 1). Client ve hw-test raf görünümleri soldan sağa çiziliyor; port/maske hesabı listedeki sıradan yapıldığı için değişmedi (#436). |
| 08.12.2026 | Saha (kart test aracı): `s:03` ve `c` sonrasında `t` son değeri (`04`) dönmeye devam etti; yeni `o` sonrası `t:00`. `k` sayacı sıfırlamadı. İtmede kart avadanlığı kilitleyip Al-Ver tuşlarını kapatıyor — değer okunuyor ama değiştirilemiyor. Bu yüzden itili hâlde giriş bekleme (#473) kaldırıldı; yanlış değerde avadanlık yeniden açılıyor (#475); karar `c`'den önce okunan kesin değerle veriliyor (#477). |


## Açık noktalar

Donanım ekibine iletilecek eksikler ve sonra konuşulacak maddeler #404'te takip edilir. Özet:

- **Yanlış porta giden `c`** `/okkk\` dönüyor; yazılım `s` ile doğruluyor.
- **Aktif port sorgusu ve işlem zaman aşımı yok.** Uygulama çökerse yarım işlem ancak portlar tek tek sorgulanarak bulunur.
- **`/noo1\`** ile "kimliği uymayan komuta cevap verilmez" ifadesi çelişiyor.
- **Al-Ver hataları** (cevap yok, `(no)`) PC'ye bildirilmiyor.
- **İtme sonrası tekrar çekme:** kilit enerjisi kesilmiyor ama notta "yeniden çekilirse" senaryosu var; uygulama tekrar çekmeyi varsaymıyor.
- **Maske `00` ile `o`** gönderilirse kilit kartının davranışı tanımlı değil; uygulama `00` göndermez.
- **Bütünlük:** cevaplarda checksum, kart ID'si ve port yok. Bozulmuş bir `/t:05\` fark edilemez.
- **Güç kesintisi:** açılışta `s:00` dönüyor; o sırada dışarıda olan avadanlığın ne olacağı tanımlı değil.

**Sahada doğrulanacaklar (#403):** `s:03` sonrasında `t` ne dönüyor; aktif olmayan porta `s` ne dönüyor; `/noo1\` hangi durumda geliyor; avadanlık itildikten sonra tekrar çekilebiliyor mu.
