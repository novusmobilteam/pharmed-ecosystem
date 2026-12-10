# SWREQ Adlandırma ve İzlenebilirlik Standardı

- **Durum:** Taslak (Parti 1, #485). Koddaki etiketlerin bu şemaya taşınması, testler yazılırken ayrı bir PR'da yapılır.
- **Dayanak:** IEC 62304 §5.1.1 (izlenebilirlik), §5.2 (yazılım gereksinimleri), §5.5–5.7 (birim/entegrasyon/sistem doğrulama), §8 (konfigürasyon yönetimi); ISO 14971 (risk kontrol ölçüleri).
- **Yazılım güvenlik sınıfı:** Class B.
- **Araç:** `tool/compliance/trace_report.py`. Yeni şema, aracın bugünkü regex'iyle (`SWREQ-[A-Z0-9]+(-[A-Z0-9]+)*-\d{3}`) uyumludur.

---

## 1. Neden yeni şema

Kodda bugün **196 farklı önek** ve **~570 farklı SWREQ kimliği** var. Önekler üç ayrı eksende karışmış durumda:

| Sorun | Örnek |
|---|---|
| Aynı işlev, farklı önek | `SWREQ-CLI-REFILL-*` ve `SWREQ-CLI-MREFILL-*`; `SWREQ-CABIN-OP-*`, `SWREQ-CLI-CABIN-OP-*`, `SWREQ-CORE-CABINOP-*` |
| Katman adı gereksinime girmiş | `SWREQ-DATA-INTAKE-*`, `SWREQ-CORE-INTAKE-UC-*`, `SWREQ-CLI-INTAKE-*`: aynı gereksinimin üç katmanı ayrı kimlik almış |
| Yazım hatası / tekrar | `SWREQ-DATA-HOSPITALIZATON-*` ve `SWREQ-DATA-HOSPITALIZATION-*` |
| Bileşen kimliği gereksinim gibi kullanılmış | `SWREQ-UI-ATOM-BTN-*`, `SWREQ-UI-CHIP-TIME-*` |

IEC 62304'te bir **yazılım gereksinimi işlevseldir**: sistemin ne yapması gerektiğini söyler, hangi katmanda yazıldığını söylemez. Bir gereksinim domain'de, data katmanında ve ekranda uygulanabilir. Hepsi **aynı kimliği** anmalıdır. Rapor da bu sayede "bu gereksinim nerede uygulanıyor, hangi test doğruluyor" sorusunu tek satırda cevaplar.

---

## 2. Kimlik türleri

| Tür | Biçim | Örnek | Nerede yaşar |
|---|---|---|---|
| Yazılım gereksinimi | `SWREQ-<APP>-<MOD>-<NNN>` | `SWREQ-CLI-INTAKE-014` | Ekran dokümanı §8 (tanım), kod yorumu (uygulama), test dosyası (doğrulama) |
| Ekran | `SCR-<APP>-<MOD>[-<VAR>]` | `SCR-CLI-INTAKE-MST` | Ekran dokümanı başlığı, envanter |
| Test senaryosu | `TC-<APP>-<MOD>-<T>-<NNN>` | `TC-CLI-INTAKE-W-003` | Ekran dokümanı §9, test adı/yorumu |
| Tehlike (ISO 14971) | `HAZ-<NNN>` | `HAZ-004` | Risk kaydı (bkz. §7), kod ve test yorumları |
| Risk kontrol ölçüsü | `RCM-<NNN>` | `RCM-012` | Risk kaydı; gereksinimin "Risk" alanı |
| Kurum özelliği / parametresi | `feature.<alan>.<ad>` / `param.<alan>.<ad>` | `feature.intake.redirect` | Parametre kataloğu (`docs/admin-panel/parametre-katalogu.md`) |

### 2.1 `<APP>`: uygulama

| Kod | Uygulama | Not |
|---|---|---|
| `CLI` | `apps/pharmed-client` | Kiosk |
| `MGR` | `apps/pharmed-manager` | Yönetim paneli |
| `HWT` | `apps/pharmed-hw-test` | Saha donanım testi |
| `LOG` | `apps/pharmed-log-panel` | Log izleme paneli |
| `SIM` | `apps/pharmed-hbys-sim` | Test aracı; ürün değil, Class B kapsamı dışında |
| `CMN` | Birden çok uygulamanın paylaştığı işlev | Auth, log, ağ, donanım sürücüleri, tasarım sistemi, ölçü birimi kuralları |

Paket adı (`pharmed_core`, `pharmed_data` …) **kimliğe girmez**. Paylaşılan bir paketteki kod, hangi işlevi uyguluyorsa onun kimliğini anar. Örneğin `pharmed_data` içindeki alım datasource'u `SWREQ-CLI-INTAKE-0xx` anar. İşlev gerçekten iki uygulamanın ortak davranışıysa (oturum zaman aşımı, log gönderimi) `CMN` kullanılır.

### 2.2 `<MOD>`: modül (sabit liste)

Modül kodu 2–8 büyük harf veya rakamdır. **Bu listede olmayan bir modül kodu kullanılmaz.** Yeni modül, bu tabloya satır eklenerek (PR ile) açılır.

**Client (`CLI`)**

| MOD | İşlev | MOD | İşlev |
|---|---|---|---|
| `AUTH` | Giriş, şifre, oturum | `DASH` | Ana ekran, uyarılar, app bar |
| `FP` | Parmak izi kayıt/giriş | `SVC` | Servis seçimi |
| `SETUP` | Kurulum sihirbazı, geri yükleme | `SETTINGS` | Ayarlar |
| `PRN` | Yazıcı ayarı, fiş | `CAM` | Kamera kaydı |
| `CABDES` | Kabin dizaynı | `NAV` | Navigasyon, kilit |
| `CABOP` | Ortak kabin işlem iskeleti (kuyruk, yürütme, durum katmanı, istasyon kapsamı) | `ASSIGN` | İlaç atama (master) / yatak atama (mobil) |
| `REFILL` | İlaç dolum | `RFLIST` | Dolum listesi |
| `CENSUS` | Sayım | `UNLOAD` | Boşaltma |
| `INTAKE` | Alım (order'lı, order'sız, serbest, acil, yönlendirme, muadil, zamanı geçmiş) | `REFUND` | İade |
| `WASTE` | Fire / imha (alınmış ilaç) | `DESTR` | İmha (kabin stoğu) |
| `RBOX` | İade kutusu / çekmecesi boşaltma | `FAULT` | Çekmece arıza / bakım |
| `STOCK` | Kabin stok | `EXCESS` | Kabin tutarsızlıkları (fazla stok çözümü) |
| `PATIENT` | Hasta seçimi, Hastalarım, hasta barkodu | `URGENT` | Acil hasta sonlandırma |
| `RX` | İstem inceleme, uygulanmamış reçeteler | `REDIR` | Yönlendirilmiş order'lar |
| `JOBS` | Günlük iş listesi | `EXPIRY` | Miadı yaklaşan malzemeler |
| `INV` | İstasyon envanteri | `ACTIVITY` | İlaç hareketleri |
| `MOVE` | Stok hareketleri grafikleri | `QR` | Okutulmayan karekodlar |

**Manager (`MGR`)**

| MOD | İşlev | MOD | İşlev |
|---|---|---|---|
| `AUTH` | Giriş, şifre | `DASH` | Ana ekran |
| `STATION` | İstasyon/şube/servis/depo tanımı | `FIRM` | Firma |
| `MED` | İlaç / tıbbi sarf ve tanım sözlükleri (etken madde, form, sınıf, tip, birim, malzeme tipi) | `KIT` | Kit ve kit içeriği |
| `WARN` | Uyarılar | `HOSP` | Hasta kayıt / yatış |
| `RX` | Reçete | `REFUND` | Eczane iadesi, çekmece iadesi |
| `ROLE` | Rol | `AUTHZ` | Yetkilendirme |
| `USER` | Kullanıcı | `UNAPPL` | Uygulanmamış reçeteler |
| `INCONS` | Tutarsızlıklar | `ASSIGN` | Kabin atama (avadanlık) |
| `TEMP` | Kabin sıcaklık takibi | `STSTOCK` | İstasyon stok listesi / stok verisi |
| `RFLIST` | Dolum listesi | `QR` | Okutulmayan karekodlar |
| `MAIL` | Mail tercihleri | `REDIR` | Yönlendirilmiş order'lar |
| `SETTINGS` | Genel/görünüm ayarları, sistem parametreleri | `CAM` | Kamera kayıtlarını izleme |
| `RPT` | Raporlar (alt kod ekran kimliğinde: `SCR-MGR-RPT-EXPIRED` …) | | |

**Ortak (`CMN`)**

| MOD | İşlev | MOD | İşlev |
|---|---|---|---|
| `AUTH` | Token, oturum, yetki matrisi | `NET` | API istemcisi, idempotency, hata eşleme |
| `LOG` | Yapılandırılmış log, akış, gönderim | `STORE` | Yerel veri, önbellek |
| `ERR` | Hata modeli | `DEVID` | Cihaz kimliği |
| `HW` | Seri port, yönetim/çekmece/kübik kart | `SENSOR` | Isı/nem/akü |
| `RFID` | RFID okuyucu, tarama, uzlaştırma | `TRAY` | Avadanlık kilidi, Al-Ver |
| `SCAN` | Barkod / GS1 karekod | `WITNESS` | Şahit kuralları |
| `MEDUNIT` | Birim/adet/ölçü birimi kuralları | `CABIN` | Kabin domain modeli (çekmece/göz/serum yerleşimi) |
| `UI` | Tasarım sistemi bileşenleri | `L10N` | Yerelleştirme |
| `CONFIG` | Kurum konfigürasyonu, özellik bayrakları (bkz. admin panel konsepti) | | |

### 2.3 `<VAR>`: ekran varyantı

Yalnızca **ekran kimliğinde** kullanılır, gereksinim kimliğinde **kullanılmaz**.

| VAR | Anlamı |
|---|---|
| `MST` | Master kabin (İlaç Bazlı Kabin) |
| `MOB` | Mobil kabin (Hasta Bazlı Kabin) |
| *(yok)* | Tek varyantlı ekran |

Bir gereksinim yalnızca bir varyantta geçerliyse bu, gereksinimin **Varyant** alanına yazılır (bkz. §3). Kimliği değişmez. Böylece master ve mobilde ortak olan bir kural ("SKT geçmiş tarih kabul etmez") iki kez yazılmaz.

### 2.4 `<NNN>`: sıra numarası

- Modül içinde 001'den başlar, **3 hane**. Modül 999'u aşarsa modül bölünür.
- **Bir numara asla yeniden kullanılmaz.** Silinen gereksinim dokümanda `~~SWREQ-CLI-INTAKE-012~~ (kaldırıldı, #NNN)` olarak kalır.
- Numaranın anlamı yoktur, aralık rezervasyonu yapılmaz. Gruplama dokümandaki başlıklarla yapılır.

### 2.5 `<T>`: test türü

| T | Tür | Flutter karşılığı | IEC 62304 |
|---|---|---|---|
| `U` | Birim (unit) | `test()`: notifier, use case, mapper, domain kuralı, sahte servislerle | §5.5 |
| `W` | Arayüz (widget/UI) | `testWidgets()`: ekran durumları, buton etkinliği, metinler | §5.5 / §5.6 |
| `I` | Entegrasyon | `integration_test/`: uçtan uca akış, mock donanım + mock/gerçek API | §5.6 |
| `S` | Sistem / saha | Gerçek kabinde elle yürütülen protokol (QA) | §5.7 |

---

## 3. Gereksinim kaydı (ekran dokümanındaki biçim)

Her gereksinim ekran dokümanının §8 bölümünde şu biçimde yazılır:

```markdown
#### SWREQ-CLI-INTAKE-014: Karekodlu ilaçta hedef sonrası karekod okutma
- **İfade:** Sistem, karekod zorunlu bir ilacın alım hedefi tamamlandığında, sıradaki hedefe geçmeden karekod okutma dialogunu açmalıdır. Dialog iptal edilirse okutulmayan kutular "Okutulmayan Karekodlar" kaydına düşmeli ve kuyruk devam etmelidir.
- **Varyant:** Master
- **Kaynak:** #17, Madde 31
- **Risk:** HAZ-004 / RCM-—
- **Parametre:** `feature.intake.qrMandatory`
- **Doğrulama:** T (TC-CLI-INTAKE-U-021, TC-CLI-INTAKE-W-009), S
- **Eski kimlik:** SWREQ-CLI-MINTAKE-002 (kısmen)
```

Kurallar:
1. **İfade** "Sistem … -malıdır/-melidir" kalıbıyla, **test edilebilir** yazılır. "Kullanıcı dostu", "hızlı" gibi ölçülemeyen sözcükler kullanılmaz; gerekiyorsa sayı verilir ("10 sn içinde").
2. Tek gereksinim tek davranış anlatır. "ve" ile iki davranış bağlanıyorsa ikiye bölünür (aynı akışın kaçınılmaz sonucu değilse).
3. **Doğrulama yöntemi:** `T` test, `I` inceleme, `A` analiz, `S` saha/sistem testi.
4. **Parametre** alanı, gereksinimin bir kurum özelliğine veya parametresine bağlı olup olmadığını gösterir. Bağlıysa, parametrenin her geçerli değeri için en az bir test senaryosu bulunmalıdır (bkz. admin panel konsepti §6).
5. **Eski kimlik**, yeniden etiketleme PR'ı tamamlanana kadar tutulur.

---

## 4. Koddaki kullanım

```dart
// [SWREQ-CLI-INTAKE-014] [HAZ-004] [IEC 62304 §5.5]
// Sınıf: Class B
```

- Dosya başı yorumu dosyanın **birincil** gereksinimlerini anar. Fonksiyon/sınıf üstündeki `///` yorumu, o birimin uyguladığı gereksinimi anar.
- Bir birim birden çok gereksinimi uyguluyorsa hepsi yazılır.
- Kod yorumu gereksinim **metnini tekrarlamaz**: kimlik + kısa gerekçe yeterli. Metin ekran dokümanında yaşar.

## 5. Testteki kullanım

```dart
// [SWREQ-CLI-INTAKE-014]
void main() {
  group('MasterIntakeExecutionNotifier — karekod', () {
    test('TC-CLI-INTAKE-U-021 karekodlu hedef tamamlanınca kuyruk askıya alınır', () { … });
  });
}
```

- Dosya başındaki `// [SWREQ-…]` satırı `trace_report.py` tarafından okunur (bugünkü davranış).
- Test adı `TC-…` kimliğiyle başlar. `trace_report.py` ileride `TC-*` kimliklerini de toplayacak şekilde genişletilecek (backlog).
- Parametreye bağlı gereksinimlerde test adı parametre değerini içerir: `TC-CLI-INTAKE-U-030 [feature.intake.redirect=false] Yönlendir butonu görünmez`.

## 6. Doküman yapısı

```
docs/
  compliance/
    swreq-standardi.md          ← bu dosya
    swreq-esleme.md             ← eski önek → yeni modül eşlemesi
    risk-kaydi.md               ← HAZ/RCM kaydı (taslak)
    cmn-gereksinimleri.md       ← ortak altyapı (SWREQ-CMN-*), RCM izlenebilirliği
  screens/
    README.md                   ← ekran envanteri + okuma kılavuzu
    _sablon.md                  ← ekran dokümanı şablonu
    client/<mod>[-<var>].md     ← Parti 2–3
    manager/<mod>.md            ← Parti 4
  admin-panel/
    konsept.md                  ← kurum yönetim paneli + parametrik özellikler
    parametre-katalogu.md       ← feature/param anahtarları
```

## 7. Tehlike (HAZ) ve risk kontrol ölçüsü (RCM) kimlikleri

Kodda anılan `HAZ-003…009` etiketlerinin anlamı repoda bir risk kaydında yoktu; kullanımdan çıkarılarak [`risk-kaydi.md`](risk-kaydi.md)'ye yazıldı. 2 Aralık 2026 teknik değerlendirmesinin bulguları `HAZ-010…017`, kapatılan issue'larla uygulanan önlemler `RCM-001…012` olarak eklendi ([`teknik-degerlendirme-2026-12.md`](teknik-degerlendirme-2026-12.md)). Kayıt, risk yönetimi süreciyle (ISO 14971) doğrulanmadan nihai kabul edilmemelidir.

## 8. Geçiş planı

1. **Bu PR (#485):** standart, eşleme tablosu ve şablon. Kodda değişiklik yok.
2. **Parti 2–4:** ekran dokümanlarında gereksinimler yeni kimliklerle tanımlanır, "Eski kimlik" alanı doldurulur.
3. **Yeniden etiketleme PR'ı** (testlerle birlikte): `swreq-esleme.md`'deki tabloya göre kod etiketleri toplu değiştirilir. Bir eski kimlik birden çok yeni gereksinime bölündüyse, kod satırı hangi davranışı uyguluyorsa o anılır.
4. `trace_report.py`'ye eklenecekler: (a) modül kodu listede değilse uyarı, (b) dokümanda tanımlı ama kodda anılmayan gereksinim listesi, (c) `TC-*` sayımı.
