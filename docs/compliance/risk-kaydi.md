# Risk Kaydı (HAZ / RCM) — Taslak

- **Durum:** TASLAK (#485). Bu dosya ISO 14971 risk yönetim dosyasının **yerine geçmez**. Koddaki `HAZ-*` etiketlerinin anlamını tek yerde toplamak ve ekran dokümanlarının bunlara bağlanabilmesi için açıldı. Şiddet, olasılık ve kabul edilebilirlik değerlendirmesi risk yönetimi sürecinde yapılmalı ve buraya işlenmelidir.
- **Kural:** HAZ ve RCM numaraları asla yeniden kullanılmaz.

## 1. Kodda anılan tehlikeler (kullanımdan çıkarıldı)

| HAZ | Tehlike (çıkarım) | Kodda nerede | Durum |
|---|---|---|---|
| HAZ-001 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-002 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-003 | Yanlış/bozuk veri gösterimi (hatalı DTO→domain dönüşümü, yanlış stok rengi/özet) | `MappingException`, kabin özet görünümü, KPI kartı | Çıkarım |
| HAZ-004 | Hatanın/yetkisiz erişimin sessiz geçmesi, denetim izinin kaybolması | `ApiRequestMixin` (client+manager), servis seçimi, navigasyon kilidi | Çıkarım |
| HAZ-005 | — | Kodda anılmıyor | Risk dosyasından doğrulanmalı |
| HAZ-006 | Kabin işlemi yarıda bırakılarak başka ekrana geçilmesi (açık çekmece, kaydedilmemiş stok) | `NavigationLockNotifier` | Çıkarım |
| HAZ-007 | Eski (stale) önbellek verisinin güncelmiş gibi gösterilmesi | `MedStaleBanner`, `MedStatBox`, önbellek politikası | Çıkarım |
| HAZ-008 | Sınır değerde (0/boş) ekranın çökmesi veya yanlış oran göstermesi | `MedRingChart` | Çıkarım |
| HAZ-009 | Oturumun açık kalması, başka kişinin oturumla işlem yapması | Oturum zaman aşımı (client + manager) | Çıkarım |

## 2. Aday tehlikeler (ekran dokümantasyonu sırasında belirlendi)

Bu tehlikeler ekran dokümanlarında risk alanı doldurulurken ihtiyaç duyuldu. Numara verilmeden önce risk yönetimi tarafından değerlendirilmelidir. Dokümanlarda `HAZ-A1` gibi geçici kimlikle anılırlar.

| Geçici | Aday tehlike | İlgili ekranlar |
|---|---|---|
| HAZ-A1 | Yanlış hastaya ilaç verilmesi (yanlış hasta seçimi, başka hastanın ilacının alınması) | Alım (master/mobil), mobil dolum |
| HAZ-A2 | Yanlış ilaç / yanlış miktar alınması | Alım, iade, Al-Ver |
| HAZ-A3 | Miadı geçmiş ilacın kabine konması veya hastaya verilmesi | Dolum, sayım, alım |
| HAZ-A4 | Kayıtlı stok ile fiziksel stoğun ayrışması (kayıtsız çıkarma/koyma) | Tüm kabin işlemleri, RFID uzlaştırma |
| HAZ-A5 | Çift kayıt (aynı stok hareketinin iki kez işlenmesi) | Tüm stok değiştiren servisler (idempotency) |
| HAZ-A6 | Çekmece/kapak açık kalması, yetkisiz erişim | Master/mobil çekmece oturumu |
| HAZ-A7 | Şahit gerektiren işlemin şahitsiz yapılması | Alım, fire/imha |
| HAZ-A8 | Kurum konfigürasyonunun yanlış/uyumsuz olması (açık olmaması gereken özelliğin açık olması, bağımlı parametrenin eksik olması) | Tüm parametrik ekranlar, admin panel |
| HAZ-A9 | Karekod izlenebilirliğinin kaybolması | Alım, iade, okutulmayan karekodlar |

## 3. Risk kontrol ölçüleri (RCM)

Henüz tanımlanmadı. Ekran dokümanlarındaki gereksinimler, uyguladıkları kontrol ölçüsüne `RCM-NNN` ile bağlanacak.
