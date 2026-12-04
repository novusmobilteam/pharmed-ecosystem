// [SWREQ-HW-TRAY-001] [IEC 62304 §5.5]
// Serum kabini elektromanyetik avadanlık kilit kartı servisi.
//
// KAPSAM: yalnızca donanımla konuşan en alt katman. Hangi rafın hangi kart
// (deviceId), hangi avadanlığın hangi port olduğu bu servisin konusu DEĞİLDİR;
// çağıran taraf (oturum/orchestrator) bunları çözer.
//
// PROTOKOL: v1.r1 (#403) — bkz. TrayLockProtocol.
//
// HAT: Kart, master kabinle AYNI RS485 hattındadır. Ayrı port açılmaz;
// komutlar ISerialCommunicationService üzerinden (aynı mutex) gönderilir.
//
// HATALAR: Tüm metotlar başarısızlıkta [TrayLockException] fırlatır.
//
// İKİ İMPLEMENTASYON:
//   - TrayLockService: gerçek kart (pharmed-client)
//   - MockTrayLockService: kart durum makinesi simülasyonu (mock/dev flavor)
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

abstract interface class ITrayLockService {
  /// Kartın tüm kilitlerini enerjiler — raftaki tüm avadanlıklar sabitlenir.
  /// Bir avadanlık çekiliyken [TrayLockFailure.trayOpen].
  Future<void> lockAll({required int deviceId});

  /// Kartın tüm kilitlerini serbest bırakır.
  /// Bir avadanlık çekiliyken [TrayLockFailure.trayOpen].
  Future<void> unlockAll({required int deviceId});

  /// [port]'un kilidini açar; kart diğer tüm portları kendisi kilitler.
  /// [alverMask] Al-Ver kartında seçilecek gözlerdir (v1.r1) — bkz.
  /// [SerumTrayAddress.alverMask]. Kart meşgulse (başka port açık)
  /// [TrayLockFailure.busy].
  ///
  /// Yanıt kaybolup komut kartta uygulanmış olabileceği için, onay
  /// alınamazsa port durumu sorgulanır; port zaten açılmışsa başarılı sayılır.
  /// Kart, kapatılmamış (s:03) bir port yüzünden meşgulse o port [closePort]
  /// ile kapatılıp açma bir kez daha denenir (#279).
  Future<void> unlock({required int deviceId, required int port, required int alverMask});

  /// Henüz çekilmemiş bir açmayı iptal eder (port tekrar kilitlenir).
  /// Avadanlık çekildiyse [TrayLockFailure.alreadyPulled]. Kart kabul etse
  /// de port boşa dönmediyse [TrayLockFailure.closeNotConfirmed].
  Future<void> cancelUnlock({required int deviceId, required int port});

  /// #279: Yerine itilmiş (s:03) [port]'u kapatır (`c` / CLOSE) → kart boşa
  /// döner (s:00). Yeni firmware'de port kapatılmadan kart yeni `o` kabul
  /// etmez ([TrayLockFailure.busy]). Kart zaten boştaysa da başarılıdır.
  ///
  /// v1.r1 (#403): kart başka porta giden `c`'ye de `/okkk\` döndüğü için
  /// onay yetmez; ardından port `s` ile sorgulanır, `s:00` görülmezse
  /// [TrayLockFailure.closeNotConfirmed].
  Future<void> closePort({required int deviceId, required int port});

  /// [port]'un anlık durumu.
  Future<TrayLockStatus> getStatus({required int deviceId, required int port});

  /// Aktif işlemin Al-Ver sayacı (0-99). v1.r1'de sayaç açmada ve çekmede
  /// sıfırlanır, avadanlık itildiğinde silinir — değer yalnızca avadanlık
  /// çekiliyken (`s:02`) anlamlıdır.
  Future<int> getKeypadValue({required int deviceId, required int port});

  /// [port]'un durumunu [interval] aralıkla yayınlar; yalnızca DEĞİŞİMDE
  /// yayın yapar. Okuma hatası stream'i kapatmaz, hata olarak iletilir —
  /// dinleyen taraf ne kadar ardışık hatayı tolere edeceğine kendisi karar verir.
  Stream<TrayLockStatus> watchStatus({required int deviceId, required int port, Duration? interval});
}
