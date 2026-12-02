# ffmpeg (kamera kaydı)

pharmed-client operasyon kayıtlarını ve kamera bağlantı testini, pharmed-hw-test kamera testini `ffmpeg.exe` ile yapar. ffmpeg ayrı bir süreç olarak çalıştırılır: RTSP akışı yeniden kodlanmadan MP4'e yazılır ve test için tek kare JPEG alınır.

| | |
|---|---|
| Kaynak | [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds), etiket `autobuild-2026-11-30-12-45` |
| Dosya | `ffmpeg-n8.1.3-1018-g945159fc5b-win64-lgpl-8.1.zip` (FFmpeg 8.1.3 dalı, win64, **LGPL**, statik) |
| SHA-256 (zip) | `a38f0e8a61686838186ac51e7b81afe3e23a5950b5e9346b38114689da8e02bc` |
| Lisans | LGPL v3 (derlemedeki bazı kütüphaneler nedeniyle; bkz. `LICENSE.txt`). GPL bileşenleri (x264 vb.) içermez. Kayıt yeniden kodlama yapmadığı için gerekmez. |
| Pakette | `<exe klasörü>/ffmpeg/ffmpeg.exe`, `LICENSE.txt`, `SURUM.txt` |

## Nasıl pakete giriyor

`ffmpeg.cmake`, client ve hw-test'in `windows/CMakeLists.txt` dosyalarından çağrılır:

1. İlk configure'da zip indirilir (~170 MB) ve SHA-256 doğrulanır. Zip build klasöründe (`build/windows/x64/`) kalır, sonraki derlemelerde tekrar indirilmez. `flutter clean` silerse yeniden indirilir.
2. Zip'ten yalnızca `bin/ffmpeg.exe` ve `LICENSE.txt` çıkarılır.
3. Install adımında exe'nin yanına, `ffmpeg/` klasörüne kopyalanır. Bu hem `flutter run` (Debug) hem release build için geçerlidir.

İndirme başarısız olursa build durmaz, uyarı verir. CI'da paket kontrol adımı `ffmpeg/ffmpeg.exe` yoksa build'i kırar. İndirmeden derlemek için ortam değişkeni `PHARMED_SKIP_FFMPEG=1` kullanılır; bu durumda kamera kaydı çalışmaz.

Uygulama ffmpeg'i şu sırayla arar (`resolveFfmpegPath`): `--dart-define=FFMPEG_PATH`, pakette `ffmpeg/ffmpeg.exe`, son olarak `PATH`.

## Sürüm yükseltme

BtbN her ayın son derlemesini 2 yıl saklar; günlük derlemeler 14 gün sonra silinir. Bu yüzden **ayın son günü** etiketlerinden biri seçilir.

1. `https://github.com/BtbN/FFmpeg-Builds/releases/download/<etiket>/checksums.sha256` dosyasından `win64-lgpl-<dal>.zip` satırı (shared olmayan) alınır.
2. `ffmpeg.cmake` içindeki `PHARMED_FFMPEG_TAG`, `PHARMED_FFMPEG_NAME` ve `PHARMED_FFMPEG_SHA256` güncellenir; bu README'deki tablo da güncellenir.
3. Sahada kayıt + kamera kurulumu (bağlantı testi) denenir. SOUP kaydı güncellenir.
