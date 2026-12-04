// [SWREQ-HW-TRAY-001] [IEC 62304 §5.5]
// Serum kabini avadanlık kilit kartı protokolü — saf (I/O'suz) komut üretimi
// ve yanıt ayrıştırma. Eski `:Y`/`:T` protokolünden (CommandBuilder) TAMAMEN
// ayrıdır; checksum yoktur.
//
//   Komut  (PC → kart):  <iSS:PHHX>   SS = cihaz ID (01-99), P = port (1-8;
//                        k/x'te 0), HH = Al-Ver göz maskesi (hex; yalnızca
//                        `o`'da anlamlı, diğerlerinde 00), X = komut
//   Yanıt  (kart → PC):  /xxxx\
//
// Protokol v1.r1 (Aralık 2026, #403). Eski `<iXX:YZ>` çerçevesi artık
// kullanılmaz. Kart açılışta çerçevesiz `master_on id:XX` satırı gönderir;
// [parse] yalnızca `/…\` çerçevesine baktığı için bu satır yok sayılır.
//
// Protokol dokümanı: docs/hardware/tray-lock-protokol.md
//
// Yeni firmware (Kasım 2026, #277): yerine itilen avadanlık `s:03`'te
// (itildi, close bekleniyor) kalır; port `c` (CLOSE) ile kapatılır → `s:00`
// (işlem yok, close tamam). Kart üreticisinin AlverTest v1.0 uygulamasıyla
// aynı anlamlar.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

/// Kilit kartı komut karakterleri.
enum TrayLockAction {
  /// Seçilen portun kilidini açar, DİĞER tüm portları kilitler.
  /// Yalnızca IDLE'da çalışır → STATE_UNLOCKED. Maskedeki Al-Ver gözleri
  /// yanıp söner; avadanlık çekilince sabit yanar ve ortak sayaç sayar.
  open('o'),

  /// CLOSE: UNLOCKED'da (henüz çekilmemişken) açmayı iptal eder; yeni
  /// firmware'de PUSHED'da (`s:03`, yerine itildi) portu kapatır. İkisinde de
  /// → IDLE (`s:00`). Çekiliyken (STATE_OPEN) çalışmaz (`noo5`).
  cancel('c'),

  /// Portun durumunu sorgular.
  status('s'),

  /// Aktif işlemin Al-Ver sayacını okur (00-99). Sayaç `o` ve çekme anında
  /// sıfırlanır, itmede silinir.
  keypadValue('t'),

  /// Tüm kilitleri enerjiler (hepsini sabitler). STATE_OPEN'da çalışmaz → IDLE.
  lockAll('k'),

  /// Tüm kilitleri enerjisiz yapar (hepsini serbest bırakır). STATE_OPEN'da çalışmaz → IDLE.
  unlockAll('x');

  const TrayLockAction(this.code);

  final String code;

  /// Port parametresi anlamsız olan (tüm kartı etkileyen) komutlar.
  bool get isCardWide => this == lockAll || this == unlockAll;
}

/// `s` komutunun döndürdüğü port durumu.
enum TrayLockStatus {
  /// `/s:01\` — kilit açıldı, avadanlık henüz çekilmedi.
  unlocked,

  /// `/s:02\` — avadanlık çekildi, göz aktif (+/- yapılabilir).
  pulled,

  /// `/s:03\` — avadanlık yerine itildi, close (`c`) bekleniyor (yeni
  /// firmware, #277). Eski firmware'de `s:03` boşta anlamına geliyordu.
  pushed,

  /// `/s:00\` — işlem yok, close tamam (boşta).
  idle,
}

/// Ayrıştırılmış kart yanıtı.
sealed class TrayLockResponse {
  const TrayLockResponse();
}

final class TrayLockOk extends TrayLockResponse {
  const TrayLockOk();
}

final class TrayLockStatusResponse extends TrayLockResponse {
  const TrayLockStatusResponse(this.status);
  final TrayLockStatus status;
}

final class TrayLockKeypadResponse extends TrayLockResponse {
  const TrayLockKeypadResponse(this.value);
  final int value;
}

final class TrayLockErrorResponse extends TrayLockResponse {
  const TrayLockErrorResponse(this.failure);
  final TrayLockFailure failure;
}

abstract final class TrayLockProtocol {
  static const int minDeviceId = 1;
  static const int maxDeviceId = 99;
  static const int minPort = 1;
  static const int maxPort = 8;

  /// Kart geneli komutlarda (k/x) port alanına yazılan değer.
  static const int cardWidePort = 0;

  /// Al-Ver göz maskesi sınırları (bit0 = göz 1 … bit7 = göz 8).
  static const int minMask = 0x00;
  static const int maxMask = 0xFF;

  /// Avadanlığın kapladığı alanların Al-Ver maskesi: [firstArea]'dan
  /// başlayıp [areaSize] göz. Göz numarası FİZİKSEL alan numarasıdır (sağdan
  /// sola 1-8), port numarası DEĞİL. Örn. 5. alandan başlayan 4 alanlık
  /// avadanlık → gözler 5-8 → `0xF0`.
  static int maskFor({required int firstArea, required int areaSize}) {
    if (firstArea < minPort || firstArea > maxPort) {
      throw ArgumentError.value(firstArea, 'firstArea', 'must be $minPort-$maxPort');
    }
    if (areaSize < 1 || firstArea + areaSize - 1 > maxPort) {
      throw ArgumentError.value(areaSize, 'areaSize', 'must fit in areas $firstArea-$maxPort');
    }
    return ((1 << areaSize) - 1) << (firstArea - 1);
  }

  /// Kartın yanıt bitiş karakteri. SerialCommunicationService bunu da
  /// "yanıt tamamlandı" olarak tanımalıdır.
  static const String responseTerminator = r'\';

  /// `<iSS:PHHX>` komutunu üretir. Geçersiz parametrede [ArgumentError].
  ///
  /// [mask] yalnızca [TrayLockAction.open] için zorunludur ve 0'dan büyük
  /// olmalıdır (Al-Ver kartı 00 maskeyi reddeder). Diğer komutlarda yok
  /// sayılır ve `00` yazılır.
  static String build({required int deviceId, required TrayLockAction action, int? port, int? mask}) {
    if (deviceId < minDeviceId || deviceId > maxDeviceId) {
      throw ArgumentError.value(deviceId, 'deviceId', 'must be $minDeviceId-$maxDeviceId');
    }
    final p = action.isCardWide ? cardWidePort : port;
    if (p == null) throw ArgumentError.notNull('port');
    if (!action.isCardWide && (p < minPort || p > maxPort)) {
      throw ArgumentError.value(p, 'port', 'must be $minPort-$maxPort');
    }
    final int hh;
    if (action == TrayLockAction.open) {
      if (mask == null) throw ArgumentError.notNull('mask');
      if (mask <= minMask || mask > maxMask) {
        throw ArgumentError.value(mask, 'mask', 'must be 0x01-0xFF');
      }
      hh = mask;
    } else {
      hh = minMask;
    }
    final id = deviceId.toString().padLeft(2, '0');
    final hex = hh.toRadixString(16).toUpperCase().padLeft(2, '0');
    return '<i$id:$p$hex${action.code}>';
  }

  /// Ham yanıtı ayrıştırır. Yanıt yoksa [TrayLockFailure.noResponse],
  /// tanınmıyorsa [TrayLockFailure.protocolError] döner.
  ///
  /// Kart yanıtın başına/sonuna gürültü ekleyebileceği için `/…\` çerçevesi
  /// metnin içinde aranır.
  static TrayLockResponse parse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const TrayLockErrorResponse(TrayLockFailure.noResponse);

    final match = RegExp(r'/([^/\\]+)\\').firstMatch(raw);
    if (match == null) return const TrayLockErrorResponse(TrayLockFailure.protocolError);
    final body = match.group(1)!;

    switch (body) {
      case 'okkk':
        return const TrayLockOk();
      case 'noo1':
        return const TrayLockErrorResponse(TrayLockFailure.invalidDeviceId);
      case 'noo2':
        return const TrayLockErrorResponse(TrayLockFailure.trayOpen);
      case 'noo3':
        return const TrayLockErrorResponse(TrayLockFailure.invalidPort);
      case 'noo4':
        return const TrayLockErrorResponse(TrayLockFailure.busy);
      case 'noo5':
        return const TrayLockErrorResponse(TrayLockFailure.alreadyPulled);
      case 'noo6':
        return const TrayLockErrorResponse(TrayLockFailure.unknownCommand);
      case 'noo7':
        return const TrayLockErrorResponse(TrayLockFailure.invalidMask);
      case 's:01':
        return const TrayLockStatusResponse(TrayLockStatus.unlocked);
      case 's:02':
        return const TrayLockStatusResponse(TrayLockStatus.pulled);
      case 's:03':
        return const TrayLockStatusResponse(TrayLockStatus.pushed);
      case 's:00':
        return const TrayLockStatusResponse(TrayLockStatus.idle);
    }

    final keypad = RegExp(r'^t:(\d{2})$').firstMatch(body);
    if (keypad != null) return TrayLockKeypadResponse(int.parse(keypad.group(1)!));

    // Dokümante edilmemiş genel hata (`/nooo\`) dahil.
    return const TrayLockErrorResponse(TrayLockFailure.protocolError);
  }
}
