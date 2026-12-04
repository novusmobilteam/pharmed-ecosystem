# SOUP listesi (IEC 62304 §8.1.2)

Kaynağı bilinen ama PharMed için geliştirilmemiş yazılımlar (Software Of Unknown Provenance). Sahaya giden uygulamalar: **client**, **manager**, **hw-test** (hw-test tıbbi cihaz yazılımının parçası değildir, saha test aracıdır). Log paneli (`apps/pharmed-log-panel`) tarayıcıda çalışan bir izleme aracıdır; bu listede değildir.

Bu dosyanın "Dart/Flutter paketleri" tablosu `tool/compliance/soup_report.py` ile üretilir; CI (`Tests`) güncel olmadığında düşer. Bir bağımlılık eklenince/yükseltilince script çalıştırılır, gerekiyorsa aşağıdaki risk tablosuna satır eklenir.

## Çalışma ortamı ve yerel ikili dosyalar

| SOUP | Sürüm | Nerede | Amaç | Sürüm nasıl sabit | Lisans |
| --- | --- | --- | --- | --- | --- |
| Flutter SDK / Dart | 3.38.6 / ^3.10.7 | tümü | Uygulama çatısı | CI'da `flutter-version: 3.38.6` | BSD-3 |
| ffmpeg (BtbN statik derleme) | n8.1.3, `autobuild-2026-11-30-12-45` | client, hw-test | Kamera kaydı (RTSP → MP4, yeniden kodlama yok) | `ffmpeg.cmake`: etiket + SHA-256 | LGPL v3 |
| SecuGen FDx SDK Pro (`sgfplib.dll`, `sgfpamx.dll`, `sgwsqlib.dll`) | 4.3.1 x64 | client, hw-test | Parmak izi okuyucu (U10) | Depoda, SHA-256 `third_party/secugen/README.md` | Üretici lisansı |
| BioMini SDK (`UFScanner.dll`) | 3.10.0 x64 | client, hw-test | Parmak izi okuyucu (BioMini Slim 2S) | Depoda, SHA-256 `third_party/biomini/README.md` | Üretici lisansı |
| libserialport (`flutter_libserialport` içinde) | paketle gelen | client, hw-test (manager: RFID RS232) | RS485 kabin hattı, RFID RS232 | Paket sürümü kilitli | LGPL v3 |
| libmpv + ANGLE (`media_kit_libs_windows_video`) | paketle gelen | client, manager | Kamera kaydı oynatma | Paket sürümü kilitli; arşiv MD5'i eklentinin CMake'inde | LGPL / BSD |
| VC++ çalışma zamanı (`vcruntime140*.dll`, `msvcp140.dll`) | derleme makinesindeki | client, manager, hw-test | Windows çalışma zamanı | CI paket kontrolü (eksikse build düşer) | Microsoft |

## Risk değerlendirmesi (öne çıkanlar)

| SOUP | Bilinen risk / anomali | Etki | Kontrol |
| --- | --- | --- | --- |
| `hive` 2.2.3 / `hive_flutter` 1.1.0 | Üst akımda bakımı durdu (son sürümler 2021–2022). Dosya kilidi ve bozuk kutu durumlarında istisna. | Yerel önbellek/oturum okunamaz. | Bozuk kayıt cache-miss sayılır ve silinir; şema sürümü (#347); oturum kutuları şifreli ve okunamazsa yeniden giriş (#346). Değerlendirme aşağıda. |
| `flutter_libserialport` | USB-RS485 dönüştürücü askıya alınınca port kopabilir; yanıt eşleştirme uygulamada. | Çekmece komutu yanıtsız kalır. | FIFO komut kuyruğu ve yanıt eşleştirici (#340), USB askıya alma sonrası kurtarma (#289), zaman aşımı → kullanıcıya hata. |
| `dio` | Zaman aşımı sonrası sunucuda işlem tamamlanmış olabilir. | Çift stok hareketi. | `Idempotency-Key` + çift gönderim engeli (#348). |
| ffmpeg | Kamera akışı koparsa kayıt eksik kalır. | Denetim kaydı eksik. | Kayıt hatası loglanır (`camera.recording.*`), işlem engellenmez. |
| SecuGen / BioMini DLL | Sürücü/USB güç yönetimi okuyucuyu uyutabilir. | Parmak iziyle giriş yapılamaz. | Kurulum adımları (README'ler), kullanıcı adı/parola ile giriş yolu açık. |
| `flutter_secure_storage` | İşletim sisteminin güvenli deposu erişilemezse anahtar okunamaz. | Oturum şifresiz saklanır. | ERROR log (`storage.secure_key_unavailable`), uygulama açılır (#346). |

### hive → hive_ce değerlendirmesi

`hive_ce` (community edition) hive 2.x API'siyle uyumlu, bakımı süren çatallanmadır. Geçiş için: bağımlılık adı ve importlar değişir; kutu dosya biçimi uyumludur, mevcut veriler taşınmadan okunur. Riski düşük ama Hive kullanan her yeri etkiler (`pharmed_data`, client, manager, hw-test). Öneri: ayrı bir issue olarak, bir saha sürümü öncesinde, kurulum ve oturum akışlarının regresyon testiyle yapılması.

## Dart/Flutter paketleri (doğrudan bağımlılıklar)

<!-- soup:auto -->
| Paket | Kilitli sürüm | Kaynak | Kullanan |
| --- | --- | --- | --- |
| `collection` | 1.19.1 | hosted | client, manager |
| `crypto` | 3.0.7 | hosted | client, data, hardware |
| `cupertino_icons` | 1.0.9 | hosted | manager |
| `data_table_2` | 2.7.2 | hosted | manager |
| `device_info_plus` | 12.3.0 | hosted | manager, utils |
| `dio` | 5.9.2 | hosted | client, data, hw-test, manager |
| `equatable` | 2.0.8 | hosted | client, core, manager |
| `excel` | 4.0.6 | hosted | manager |
| `ffi` | 2.2.0 | hosted | client, hardware |
| `file_picker` | 10.3.10 | hosted | manager |
| `fl_chart` | 1.2.0 | hosted | client |
| `flutter_libserialport` | 0.6.0 | hosted | client, hardware |
| `flutter_riverpod` | 2.6.1 | hosted | client, hw-test, manager |
| `flutter_secure_storage` | 10.3.4 | hosted | client, data, manager |
| `flutter_spinkit` | 5.2.2 | hosted | manager |
| `fluttertoast` | 9.0.0 | hosted | manager |
| `freezed_annotation` | 3.1.0 | hosted | data, manager |
| `go_router` | 17.1.0 | hosted | manager |
| `google_fonts` | 7.1.0 | hosted | manager |
| `hive_flutter` | 1.1.0 | hosted | client, data, hw-test, manager |
| `intl` | 0.20.2 | hosted | client, manager, ui, utils |
| `json_annotation` | 4.11.0 | hosted | core, data |
| `logging` | 1.3.0 | hosted | manager |
| `mask_text_input_formatter` | 2.9.0 | hosted | ui |
| `media_kit` | 1.2.6 | hosted | manager |
| `media_kit_libs_video` | 1.0.7 | hosted | manager |
| `media_kit_video` | 1.3.1 | hosted | manager |
| `path` | 1.9.1 | hosted | client, data, hardware, ui |
| `path_provider` | 2.1.5 | hosted | client, hw-test, manager |
| `pdf` | 3.12.0 | hosted | hw-test, manager |
| `phosphor_flutter` | 2.1.0 | hosted | client, manager, ui |
| `pointycastle` | 3.9.1 | hosted | hardware |
| `printing` | 5.14.3 | hosted | manager |
| `provider` | 6.1.5+1 | hosted | manager |
| `share_plus` | 12.0.1 | hosted | manager |
| `shared_preferences` | 2.5.5 | hosted | manager |
| `uuid` | 4.5.3 | hosted | manager |
| `win32` | 5.15.0 | hosted | client, hardware |
| `window_manager` | 0.5.2 | hosted | client, manager |

_39 doğrudan bağımlılık. Kaynak: `pubspec.lock`, `tool/compliance/soup_report.py` üretir._
<!-- /soup:auto -->
