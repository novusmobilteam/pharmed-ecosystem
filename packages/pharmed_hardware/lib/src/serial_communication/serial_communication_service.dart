// [SWREQ-HW-SER-001] [IEC 62304 §5.5]
// Seri port haberleşme servisi — gerçek implementasyon.
//
// ÖZELLİKLER:
//   - FIFO komut kuyruğu ([SerialCommandQueue]): komutlar geliş sırasıyla tek
//     tek çalışır; süren komut asla kesilmez, sırada çok bekleyen çağıran
//     kendisi hata alır (#340)
//   - Yanıt-komut aile denetimi ([SerialResponseMatcher]): geç gelen yanıt
//     sonraki komutun yanıtı sanılmaz (#340)
//   - Otomatik fallback port taraması
//   - Protokol bitiş karakteri tespiti (-, ,, ;, ] ve kilit kartı için \)
//   - Buffer biriktirme ile parçalı veri desteği
//
// HATA YÖNETİMİ:
//   - Port handle leak koruması: dispose her zaman çalışır
//   - Doğru temizleme sırası: subscription → reader → port → null
//   - Hatalı işlem sonrası reconnect güvenlidir
//   - OS handle'ı serbest bırakmak için dispose zinciri garantili
//
// OTOMATİK KURTARMA (boşta kalınca iletişim kopması):
//   libserialport'un SerialPortReader isolate'i ilk okuma hatasında
//   (sp_input_waiting < 0 — ör. Windows USB askıya alma sonrası) hatayı
//   gönderip döngüden ÇIKAR ve bir daha veri okumaz. Port OS'ta açık
//   kaldığından isConnected true döner, üst katmanlar yeniden bağlanmaz ve
//   her komut zaman aşımına düşer. Bu yüzden:
//     • Okuyucu hata/kapanış verirse "ölü" işaretlenir.
//     • Uzun süre hiç bayt gelmeden art arda yanıtsız komutlar "sessiz hat"
//       sayılır.
//   Her iki durumda da bir sonraki komut öncesi aynı porta şeffafça yeniden
//   bağlanılır. Bilinçli disconnect() sonrası kurtarma yapılmaz.
//
// Sınıf: Class B

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';
// pharmed_core'un TimeoutException'ı (AppException) dart:async'inkini gölgeler —
// gizlenmezse aşağıdaki `on TimeoutException` yanıt zaman aşımını YAKALAMAZ.
import 'package:pharmed_core/pharmed_core.dart' hide TimeoutException;
import 'package:pharmed_ui/pharmed_ui.dart';

import '../diagnostics/hardware_traffic_log.dart';
import 'serial_command_queue.dart';
import 'serial_response_matcher.dart';

class SerialCommunicationService implements ISerialCommunicationService {
  SerialPort? _port;
  SerialPortReader? _reader;
  StreamSubscription<Uint8List>? _subscription;

  /// Hattaki komutları sırayla çalıştırır (eski `_isBusy` bayrağının yerine).
  final SerialCommandQueue _queue = SerialCommandQueue();

  /// Bir komutun sırada en fazla bekleyeceği süre. Tek komut en kötü
  /// durumda ~5,5 sn sürer (2,5 sn timeout × 2 deneme); birkaç komut
  /// sıraya girebileceği için pay bırakıldı.
  static const _queueWaitTimeout = Duration(seconds: 15);

  /// Şu an hatta olan komut — gelen yanıtın bu komuta ait olup olmadığını
  /// denetlemek için.
  String? _activeCommand;

  /// Son gönderimin anı — yanıt süresini trafik kaydına yazmak için.
  final Stopwatch _txWatch = Stopwatch();

  /// Son çerçeveler (#344) — hata kaydına `hw` olarak eklenir.
  HardwareTrafficLog get _traffic => HardwareTrafficLog.instance;

  void _trace(HardwareFrameKind kind, String payload, {Duration? elapsed, String? note}) =>
      _traffic.add(HardwareChannel.serial, kind, payload, target: _port?.name ?? _portName, elapsed: elapsed, note: note);

  Completer<String?>? _completer;
  final StringBuffer _buffer = StringBuffer();

  /// Son gönderilen komutun byte'ları — echo filtresi için.
  Uint8List? _lastSentBytes;

  // ── Otomatik kurtarma durumu ─────────────────────────────────────────────

  /// Son başarılı bağlantının port adı. null → bilinçli disconnect / hiç bağlanılmadı;
  /// bu durumda otomatik kurtarma yapılmaz.
  String? _portName;

  /// Okuyucu isolate'i hata verip durdu mu (bkz. dosya başı notu).
  bool _readerDead = false;

  /// Art arda yanıtsız (tüm denemeleri zaman aşımına düşen) komut sayısı.
  int _consecutiveSilentCommands = 0;

  /// Hattan son bayt alınan an (echo dahil — okuyucunun canlı olduğunu gösterir).
  DateTime _lastRxAt = DateTime.now();

  /// Devam eden kurtarma — eşzamanlı çağıranlar aynısını bekler.
  Future<void>? _recovery;

  /// Sessiz hat eşikleri. Hatta olmayan adreslerin taranması da yanıtsız
  /// komut üretir; ikisi birlikte sağlanmadan kurtarmaya girilmez.
  static const _silentCommandThreshold = 5;
  static const _silenceWindow = Duration(seconds: 30);

  /// Başarısız kurtarma sonrası yeni denemeye kadar beklenecek süre — port yokken
  /// durum polling'i her komutta portu açmaya çalışıp hattı boğmasın.
  static const _recoveryBackoff = Duration(seconds: 3);
  DateTime? _lastFailedRecoveryAt;

  // RS485 timing sabitleri — Python scriptiyle eşleşir
  static const _rs485DelayBeforeTxMs = 1;
  static const _rs485DelayAfterTxMs = 5;
  // Yeni kabinde true olacak
  final bool _manualRts = true;

  /// Baud rate'e göre bir byte'ın hattan çıkma süresi (µs).
  /// 9600 baud, 8N1 → 10 bit/byte → ~1041 µs/byte
  static const _baudRate = 9600;
  static const _bitsPerByte = 10; // 1 start + 8 data + 1 stop

  /// Verilen byte sayısının hattan tamamen çıkması için gereken süre.
  /// Güvenlik payı olarak %50 ekleniyor (sürücü gecikmesi, jitter).
  Duration _txDrainTime(int byteCount) {
    final micros = (byteCount * _bitsPerByte * 1000000) ~/ _baudRate;
    return Duration(microseconds: (micros * 1.5).round() + 2000); // +2ms taban
  }

  @override
  bool get isConnected => _port?.isOpen ?? false;

  String get connectedPortName => _port?.name ?? contextlessL10n().core_serialPortDisconnectedLabel;

  @override
  List<String> getAvailablePorts() {
    final activePorts = <String>[];
    try {
      final allPorts = SerialPort.availablePorts;
      for (final name in allPorts) {
        SerialPort? port;
        try {
          port = SerialPort(name);
          if (port.description != null || port.vendorId != null) {
            activePorts.add(name);
          }
        } catch (e) {
          debugPrint('Port tarama hatası ($name): $e');
        } finally {
          port?.dispose();
        }
      }
    } catch (e) {
      debugPrint('Port listesi alınamadı: $e');
    }
    return activePorts;
  }

  @override
  Future<void> connectToPort(String portName, {Function(String message)? onStatusChanged}) async {
    // MedLogger.info(
    //   unit: LogUnit.serial,
    //   swreq: 'SWREQ-HW-SER-002',
    //   message: 'Bağlanma denemesi',
    //   context: {'istenen': portName},
    // );

    // Yeni bir bağlantı isteği: başarısız olursa eski porta otomatik dönülmesin.
    _portName = null;
    await _forceCleanup();
    await _reclaimStalePort(portName);

    try {
      onStatusChanged?.call(contextlessL10n().core_serialConnectingStatus(portName));
      await _attemptConnection(portName);
      onStatusChanged?.call(contextlessL10n().core_serialConnectSuccessStatus(portName));
      // MedLogger.info(
      //   unit: LogUnit.serial,
      //   swreq: 'SWREQ-HW-SER-002',
      //   message: 'Bağlantı başarılı',
      //   context: {'port': portName},
      // );
    } catch (e) {
      // MedLogger.error(
      //   unit: LogUnit.serial,
      //   swreq: 'SWREQ-HW-SER-002',
      //   message: 'Bağlantı başarısız',
      //   context: {'port': portName, 'error': e.toString()},
      // );
      throw SerialPortException(message: contextlessL10n().hw_serial_connectFailedDetailedError(portName));
    }
  }

  Future<void> _attemptConnection(String portName) async {
    await _forceCleanup();

    // MedLogger.info(
    //   unit: LogUnit.serial,
    //   swreq: 'SWREQ-HW-SER-002',
    //   message: 'Port nesnesi oluşturuluyor',
    //   context: {'port': portName},
    // );

    SerialPort? port;
    try {
      port = SerialPort(portName);

      final config = SerialPortConfig()
        ..baudRate = 9600
        ..bits = 8
        ..parity = SerialPortParity.none
        ..stopBits = 1
        ..dtr = 0
        ..rts = 1
        ..xonXoff = 0;

      port.config = config;
    } catch (e) {
      port?.dispose();
      throw SerialPortException(message: contextlessL10n().hw_serial_portConfigFailedError(portName, e.toString()));
    }

    if (!port.openReadWrite()) {
      final lastError = SerialPort.lastError;
      port.dispose();
      final l10n = contextlessL10n();
      final suffix = lastError != null
          ? l10n.hw_serial_systemErrorSuffix(lastError.toString())
          : l10n.hw_serial_portInUseSuffix;
      throw SerialPortException(message: '${l10n.core_serialPortOpenFailedError(portName)} $suffix');
    }

    _port = port;

    try {
      _port!.flush(SerialPortBuffer.input);
      _port!.flush(SerialPortBuffer.output);
    } catch (_) {
      // Bilinçli: Tampon temizleme en iyi çaba; port kapalıysa sonraki yazma hatayı bildirir.
    }

    _portName = portName;
    _readerDead = false;
    _consecutiveSilentCommands = 0;
    _lastRxAt = DateTime.now();

    _reader = SerialPortReader(_port!);
    _subscription = _reader?.stream.listen(
      _onDataReceived,
      onError: (Object e) {
        // libserialport okuyucu isolate'i hatadan sonra durur — bir daha veri gelmez.
        _readerDead = true;
        _trace(HardwareFrameKind.event, 'okuyucu hata: $e');
        MedLogger.warn(
          unit: LogUnit.serial,
          swreq: 'SWREQ-HW-SER-002',
          message: 'Port okuyucu hata verdi — sonraki komutta yeniden bağlanılacak',
          event: 'serial.reader_error',
          context: {'port': portName, 'error': e.toString()},
        );
        _cancelPendingCompleter(contextlessL10n().hw_serial_readErrorWithDetail(e.toString()));
      },
      onDone: () {
        _readerDead = true;
      },
    );

    _trace(HardwareFrameKind.event, 'port açıldı');

    // Converter settle — kısalttım (500 → 300), yavaş PC'de toplam bağlanma süresini düşürür
    await Future.delayed(const Duration(milliseconds: 300));

    // RS485 wakeup — ilk TX kaybına karşı
    try {
      _port!.flush(SerialPortBuffer.input);
      _port!.flush(SerialPortBuffer.output);
      _port!.write(Uint8List.fromList([0x00]));
      _port!.flush(SerialPortBuffer.output);
      await Future.delayed(const Duration(milliseconds: 100));
      _port!.flush(SerialPortBuffer.input);
    } catch (e) {
      debugPrint('⚠️ RS485 wakeup hatası: $e');
    }
  }

  @override
  Future<String?> sendAndReceive(String command, {Duration? timeout, int retryCount = 1}) async {
    try {
      return await _queue.run(
        () => _sendAndReceiveInQueue(command, timeout: timeout, retryCount: retryCount),
        waitTimeout: _queueWaitTimeout,
      );
    } on SerialQueueTimeoutException catch (e) {
      // Hattaki komuta dokunulmaz; yalnızca bu komut gönderilmeden geri döner.
      MedLogger.warn(
        unit: LogUnit.serial,
        swreq: 'SWREQ-HW-SER-003',
        message: 'Komut sırada beklerken süre doldu — gönderilmedi',
        event: 'serial.queue_timeout',
        context: {'komut': command, 'beklemeMs': e.waited.inMilliseconds, 'ondekiIs': e.queuedAhead},
      );
      _trace(HardwareFrameKind.drop, command, note: 'sırada ${e.waited.inSeconds} sn bekledi, gönderilmedi');
      throw SerialPortException(message: contextlessL10n().core_serialPortBusyTimeoutError);
    }
  }

  /// Kuyrukta sırası gelmiş tek bir komutu gönderir ve yanıtını bekler.
  /// Yalnızca [_queue] içinden çağrılır; aynı anda tek örneği çalışır.
  Future<String?> _sendAndReceiveInQueue(String command, {Duration? timeout, required int retryCount}) async {
    await _recoverIfNeeded();

    if (!isConnected) {
      throw SerialPortException(message: contextlessL10n().core_serialNoConnectionError);
    }

    _completer = Completer<String?>();
    _buffer.clear();

    final bytes = Uint8List.fromList(utf8.encode(command));
    _lastSentBytes = bytes;
    _activeCommand = command;

    try {
      for (int attempt = 0; attempt <= retryCount; attempt++) {
        try {
          await Future.delayed(const Duration(milliseconds: _rs485DelayBeforeTxMs));

          // Önceki komuttan hatta kalmış (geç gelmiş) baytlar bu komutun
          // yanıtına karışmasın.
          try {
            _port!.flush(SerialPortBuffer.input);
          } catch (_) {
            // Bilinçli: Tampon temizleme en iyi çaba; port kapalıysa sonraki yazma hatayı bildirir.
          }
          _buffer.clear();

          _setTransmitMode();
          final written = _port?.write(bytes);
          _txWatch
            ..reset()
            ..start();
          _trace(HardwareFrameKind.tx, command, note: attempt > 0 ? 'deneme ${attempt + 1}/${retryCount + 1}' : null);

          if (written == null || written <= 0) {
            throw SerialPortException(message: contextlessL10n().core_serialWriteFailedError);
          }

          try {
            _port!.flush(SerialPortBuffer.output);
          } catch (e) {
            debugPrint('⚠️ Output flush hatası: $e');
          }

          await Future.delayed(_txDrainTime(bytes.length));
          _setReceiveMode();
          await Future.delayed(const Duration(milliseconds: _rs485DelayAfterTxMs));

          final effectiveTimeout = timeout ?? const Duration(milliseconds: 1000);
          final response = await _completer!.future.timeout(effectiveTimeout);
          _consecutiveSilentCommands = 0;
          _trace(HardwareFrameKind.rx, response ?? '(boş)', elapsed: _txWatch.elapsed);

          return response;
        } on TimeoutException {
          _trace(
            HardwareFrameKind.timeout,
            command,
            elapsed: _txWatch.elapsed,
            note: [
              'deneme ${attempt + 1}/${retryCount + 1}',
              if (_buffer.isNotEmpty) 'tampon=${_buffer.toString().trim()}',
            ].join(' '),
          );
          if (attempt < retryCount) {
            _buffer.clear();
            _completer = Completer<String?>();
            await Future.delayed(const Duration(milliseconds: 150));
            continue;
          }
          _consecutiveSilentCommands++;
          return null;
        }
      }
      return null;
    } finally {
      _activeCommand = null;
      _lastSentBytes = null;
      _completer = null;
      _buffer.clear();
      // Komutlar arası hat boşluğu — kuyruk bu süre boyunca bir sonrakini bekletir.
      await Future.delayed(const Duration(milliseconds: 60));
    }
  }

  void _setTransmitMode() {
    if (!_manualRts) return;
    try {
      final config = _port!.config;
      config.rts = 1;
      _port!.config = config;
    } catch (e) {
      debugPrint('⚠️ TX mode hatası: $e');
    }
  }

  void _setReceiveMode() {
    if (!_manualRts) return;
    try {
      final config = _port!.config;
      config.rts = 0;
      _port!.config = config;
    } catch (e) {
      debugPrint('⚠️ RX mode hatası: $e');
    }
  }

  void _onDataReceived(Uint8List data) {
    // Herhangi bir bayt (echo dahil) okuyucunun canlı olduğunu gösterir.
    _lastRxAt = DateTime.now();
    _consecutiveSilentCommands = 0;

    if (_completer == null || _completer!.isCompleted) return;

    try {
      if (_lastSentBytes != null) {
        if (_isSameBytes(data, _lastSentBytes!)) {
          debugPrint('<< (echo, yoksayıldı) ${utf8.decode(data, allowMalformed: true)}');
          return;
        }
        if (_isSubBytes(data, _lastSentBytes!)) {
          debugPrint('<< (kısmi echo, yoksayıldı) ${utf8.decode(data, allowMalformed: true)}');
          return;
        }
      }

      final chunk = utf8.decode(data, allowMalformed: true);
      _buffer.write(chunk);

      final current = _buffer.toString().trim();

      if (current.endsWith('-') ||
          current.endsWith(',') ||
          current.endsWith(';') ||
          current.endsWith(']') ||
          // Serum avadanlık kilit kartı yanıtları `/…\` çerçevelidir.
          current.endsWith(TrayLockProtocol.responseTerminator)) {
        final active = _activeCommand;
        if (active != null && !SerialResponseMatcher.matches(active, current)) {
          // Başka bir komut ailesinin çerçevesi: büyük olasılıkla zaman aşımına
          // düşmüş önceki komutun geç gelen yanıtı. Bu komutun yanıtı sayılmaz.
          MedLogger.warn(
            unit: LogUnit.serial,
            swreq: 'SWREQ-HW-SER-004',
            message: 'Komutla eşleşmeyen yanıt atıldı (geç gelen yanıt olabilir)',
            event: 'serial.response_mismatch',
            context: {'komut': active, 'yanit': current},
          );
          _trace(HardwareFrameKind.drop, current, note: '(komut $active)');
          _buffer.clear();
          return;
        }
        // MedLogger.info(
        //   unit: LogUnit.serial,
        //   swreq: 'SWREQ-HW-SER-001',
        //   message: 'Yanıt tamamlandı',
        //   context: {'raw': current},
        // );
        _completer?.complete(current);
        _buffer.clear();
      } else {
        // MedLogger.info(
        //   unit: LogUnit.serial,
        //   swreq: 'SWREQ-HW-SER-001',
        //   message: 'Parçalı veri birikiyor',
        //   context: {'chunk': chunk, 'buffer': current},
        // );
      }
    } catch (e) {
      debugPrint('⚠️ Veri parse hatası: $e');
      _completer?.complete(null);
      _buffer.clear();
    }
  }

  /// İki byte dizisinin aynı olup olmadığını kontrol eder.
  bool _isSameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// [sub]'ın [full] içinde olup olmadığını kontrol eder (kısmi echo).
  bool _isSubBytes(Uint8List sub, Uint8List full) {
    if (sub.length > full.length) return false;
    outer:
    for (var i = 0; i <= full.length - sub.length; i++) {
      for (var j = 0; j < sub.length; j++) {
        if (full[i + j] != sub[j]) continue outer;
      }
      return true;
    }
    return false;
  }

  @override
  Future<void> disconnect() async {
    // Bilinçli kapanış — otomatik kurtarma bu porta geri bağlanmasın.
    _portName = null;
    await _forceCleanup();
    debugPrint('🔌 Seri port bağlantısı kapatıldı.');
  }

  bool get _isLinkSilent =>
      _consecutiveSilentCommands >= _silentCommandThreshold &&
      DateTime.now().difference(_lastRxAt) > _silenceWindow;

  /// Okuyucu ölmüş, port kapanmış ya da hat uzun süredir sessizse, son bağlanılan
  /// porta yeniden bağlanır. Eşzamanlı çağıranlar aynı kurtarmayı bekler.
  Future<void> _recoverIfNeeded() async {
    final inFlight = _recovery;
    if (inFlight != null) return inFlight;

    final portName = _portName;
    if (portName == null) return;

    final portLost = !isConnected;
    final silent = _isLinkSilent;
    if (!portLost && !_readerDead && !silent) return;

    final lastFailed = _lastFailedRecoveryAt;
    if (lastFailed != null && DateTime.now().difference(lastFailed) < _recoveryBackoff) return;

    final recovery = _recover(
      portName,
      reason: portLost ? 'portKapali' : (_readerDead ? 'okuyucuDurdu' : 'hatSessiz'),
    );
    _recovery = recovery;
    try {
      await recovery;
    } finally {
      _recovery = null;
    }
  }

  Future<void> _recover(String portName, {required String reason}) async {
    // Kurtarma kuyruktaki bir komutun içinden çalışır; hatta başka komut yoktur.
    _trace(HardwareFrameKind.event, 'yeniden bağlanma ($reason)');
    MedLogger.warn(
      unit: LogUnit.serial,
      swreq: 'SWREQ-HW-SER-002',
      message: 'Seri port otomatik yeniden bağlanıyor',
      event: 'serial.recovery.start',
      context: {
        'port': portName,
        'neden': reason,
        'yanitsizKomut': _consecutiveSilentCommands,
        'sonVeriSn': DateTime.now().difference(_lastRxAt).inSeconds,
      },
    );

    try {
      // connectToPort ile aynı sıra: önce kendi handle'ımızı bırak, sonra OS'ta
      // asılı kalan handle'ı geri al, sonra yeniden aç.
      await _forceCleanup();
      await _reclaimStalePort(portName);
      await _attemptConnection(portName);
      _lastFailedRecoveryAt = null;
      MedLogger.info(
        unit: LogUnit.serial,
        swreq: 'SWREQ-HW-SER-002',
        message: 'Seri port otomatik yeniden bağlandı',
        event: 'serial.recovery.ok',
        context: {'port': portName},
      );
    } catch (e) {
      // _portName korunur: kablo/cihaz geri gelince sonraki komut yine dener.
      _lastFailedRecoveryAt = DateTime.now();
      MedLogger.error(
        unit: LogUnit.serial,
        swreq: 'SWREQ-HW-SER-002',
        message: 'Seri port otomatik yeniden bağlanamadı',
        event: 'serial.recovery.failed',
        context: {'port': portName, 'error': e.toString()},
      );
    }
  }

  Future<void> _forceCleanup() async {
    _lastSentBytes = null;
    _activeCommand = null;

    _cancelPendingCompleter(contextlessL10n().hw_serial_reconnectingStatus);

    try {
      await _subscription?.cancel();
    } catch (e) {
      debugPrint('⚠️ Subscription iptal hatası: $e');
    }
    _subscription = null;

    try {
      _reader?.close();
    } catch (e) {
      debugPrint('⚠️ Reader kapatma hatası: $e');
    }
    _reader = null;

    try {
      if (_port?.isOpen ?? false) _port?.close();
    } catch (e) {
      debugPrint('⚠️ Port kapatma hatası: $e');
    }

    try {
      _port?.dispose();
    } catch (e) {
      debugPrint('⚠️ Port dispose hatası: $e');
    }
    _port = null;

    _buffer.clear();

    await Future.delayed(const Duration(milliseconds: 200));
  }

  /// Hot restart sonrası orphan kalan OS handle'ını zorla serbest bırakır.
  /// _port null olsa bile (yeni VM instance'ı) port adı üzerinden temizler.
  Future<void> _reclaimStalePort(String portName) async {
    try {
      final stale = SerialPort(portName);
      if (stale.isOpen) {
        stale.close();
      }
      stale.dispose();
    } catch (e) {
      debugPrint('⚠️ Stale port reclaim: $e');
    }
    await Future.delayed(const Duration(milliseconds: 150));
  }

  void _cancelPendingCompleter(String reason) {
    if (_completer != null && !_completer!.isCompleted) {
      _completer!.completeError(SerialPortException(message: reason));
    }
    _completer = null;
  }
}
