// packages/pharmed_hardware/lib/src/rfid/rfid_service.dart
//
// [SWREQ-CLI-RFID-001] [IEC 62304 §5.5]
// UHF RFID okuyucu (UHFEx10) için stream-based implementasyon. Bağlantı
// katmanı TCP (Ethernet sürümü) ya da RS232 (seri sürüm) olabilir; protokol
// ikisinde aynıdır — bkz. rfid_transport.dart.
//
// Protokol:
//   CRC-16/MCRF4XX (poly=0x1021, init=0xFFFF, reflected, LSB-first)
//   Paket: [Len][Addr=0x00][CMD][Data...][CRC_LSB][CRC_MSB]
//   Len = data_len + 4
//
// Çalışma modları:
//   - Answer Mode (default)  → host komutla okutur, cevap döner
//   - Real-time Mode (0x76)  → cihaz otomatik tag yayınlar (reCmd 0xEE)
//
// Akış:
//   connect / connectSerial → Answer Mode (defensive)
//   startInventory → Real-time Mode + stream
//   stopInventory  → Answer Mode + stream sonlandır
//   disconnect     → stopInventory + close
//
// Sınıf: Class B

import 'dart:async';
import 'dart:typed_data';

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../diagnostics/hardware_traffic_log.dart';
import 'rfid_transport.dart';

class RfidService implements IRfidService {
  static const _connectTimeoutSeconds = 5;
  static const _commandResponseTimeoutSeconds = 3;

  // ── Komut kodları (UHFEx10 protokolü) ──────────────────────────────────
  static const int _cmdGetReaderInformation = 0x21;
  static const int _cmdSetPower = 0x2F;
  static const int _cmdSetWorkingMode = 0x76;
  static const int _reCmdRealtimeTag = 0xEE;
  static const int _statusRealtimeTagOk = 0x00;
  static const int _statusRealtimeHeartbeat = 0x28;

  // ── Working mode değerleri ─────────────────────────────────────────────
  static const int _modeAnswer = 0x00;
  static const int _modeRealtime = 0x01;

  static const int _cmdSetWorkingAntenna = 0x3F;

  // ── Anten maskeleri (Format 1, 0x3f) ───────────────────────────────────
  // bit0=Ant1, bit1=Ant2, bit2=Ant3, bit3=Ant4
  // bit7=0 → ayar power-off'ta korunur (kalıcı)
  // DİKKAT: Etkinleştirilen portta fiziksel anten yoksa okuyucu komutun
  //         TAMAMINI 0xF9 ile reddeder (kısmi kabul yok).
  // ignore: unused_field
  static const int _antennaMask2 = 0x03; // Ant1 + Ant2 (mevcut test)
  static const int _antennaMask4 = 0x0F; // Ant1..Ant4 (saha cihazı)
  static const int _statusAntennaCheckFailure = 0xF9;

  RfidTransport? _transport;
  StreamSubscription<List<int>>? _transportSub;

  /// Bağlantı sırasında tespit edilen bağlı anten maskesi (bit0 = Ant1 …
  /// bit3 = Ant4). null → henüz tespit edilmedi / bağlı değil; 0 → hiç anten
  /// yok. Arayüze eklenmedi (manager'ın kendi uygulaması var); saha test
  /// uygulaması bu sınıf üzerinden okur.
  int? _connectedAntennaMask;

  int? get connectedAntennaMask => _connectedAntennaMask;

  /// Bağlı anten numaraları (1–4), küçükten büyüğe. Tespit edilmediyse boş.
  List<int> get connectedAntennas => [
    for (var bit = 0; bit < 4; bit++)
      if ((_connectedAntennaMask ?? 0) & (1 << bit) != 0) bit + 1,
  ];

  /// Bağlantıdan gelen ham byte'ları biriktiren buffer.
  final BytesBuilder _rxBuffer = BytesBuilder(copy: false);

  /// Aktif inventory için stream controller (single-subscription).
  StreamController<RfidTag>? _inventoryController;

  /// Bekleyen senkron komut tamamlayıcısı (Answer Mode'da cevap bekleyen).
  Completer<Uint8List>? _pendingCommandCompleter;

  @override
  bool get isConnected => _transport != null;

  /// Bağlı okuyucunun tanımı (`192.168.1.190:6000`, `COM4 @ 57600`); bağlı değilse null.
  String? get connectionDescription => _transport?.description;

  bool get _inventoryActive => _inventoryController != null;

  @override
  Future<Result<void>> connect(String host, int port) => _connectWith(
    () => TcpRfidTransport.connect(host, port, timeout: const Duration(seconds: _connectTimeoutSeconds)),
  );

  /// [SWREQ-CLI-RFID-005] RS232 sürümüne seri port üzerinden bağlanır. Protokol
  /// ve sonraki akış (Answer Mode, anten tespiti) [connect] ile aynıdır.
  Future<Result<void>> connectSerial(String portName, {int baudRate = SerialRfidTransport.defaultBaudRate}) =>
      _connectWith(() async => SerialRfidTransport.open(portName, baudRate: baudRate));

  Future<Result<void>> _connectWith(Future<RfidTransport> Function() open) async {
    if (_transport != null) return const Result.ok(null);

    final RfidTransport transport;
    try {
      transport = await open();
    } on RfidTransportException catch (e) {
      MedLogger.error(
        unit: LogUnit.rfid,
        swreq: 'SWREQ-CLI-RFID-001',
        message: 'RFID bağlantı hatası',
        context: {'error': e.message},
      );
      return Result.error(
        ServiceException(message: contextlessL10n().hw_rfid_connectFailedError(e.message), statusCode: 503),
      );
    }

    _transport = transport;
    _transportSub = transport.data.listen(
      _handleIncomingData,
      onError: _handleTransportError,
      onDone: _handleTransportDone,
    );

    MedLogger.info(
      unit: LogUnit.rfid,
      swreq: 'SWREQ-CLI-RFID-001',
      message: 'RFID okuyucuya bağlanıldı',
      context: {'target': transport.description},
    );

    await Future.delayed(const Duration(milliseconds: 200)); // reader'ın hazırlanması için
    final modeResult = await _setWorkingMode(_modeAnswer);
    modeResult.when(
      ok: (_) {},
      error: (e) {
        MedLogger.warn(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-001',
          message: 'Defensive Answer Mode set başarısız (devam ediliyor)',
          context: {'error': e.toString()},
        );
      },
    );

    // Çalışma antenlerini ayarla. Bağlı port belirsizse adaptive kullanılır.
    final antResult = await _setWorkingAntennaAdaptive(_antennaMask4); // ← 4 anten için _antennaMask4
    antResult.when(
      ok: (mask) => _connectedAntennaMask = mask,
      error: (e) {
        _connectedAntennaMask = 0;
        MedLogger.warn(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-001',
          message: 'Anten ayarı başarısız (devam ediliyor)',
          context: {'error': e.toString()},
        );
      },
    );

    return const Result.ok(null);
  }

  @override
  Future<void> disconnect() async {
    final controller = _inventoryController;
    _inventoryController = null;
    await controller?.close();

    await _transportSub?.cancel();
    _transportSub = null;

    await _transport?.close();
    _transport = null;

    _rxBuffer.clear();
    _pendingCommandCompleter = null;
    _connectedAntennaMask = null;

    // Okuyucunun bağlantıyı temizlemesi için kısa bekleme (TCP stack / seri port).
    await Future.delayed(const Duration(milliseconds: 300));

    MedLogger.info(unit: LogUnit.rfid, swreq: 'SWREQ-CLI-RFID-001', message: 'RFID bağlantısı kapatıldı');
  }

  @override
  Stream<RfidTag> startInventory() {
    if (_transport == null) {
      throw StateError('startInventory: bağlı değil. Önce connect() çağırın.');
    }
    if (_inventoryActive) {
      throw StateError('startInventory: zaten aktif. Önce stopInventory() çağırın.');
    }

    final controller = StreamController<RfidTag>(
      onListen: () async {
        // Listener bağlandı — şimdi cihaza Real-time mode komutu gönder
        final result = await _setWorkingMode(_modeRealtime);
        result.when(
          ok: (_) {
            MedLogger.info(
              unit: LogUnit.rfid,
              swreq: 'SWREQ-CLI-RFID-002',
              message: 'Inventory başladı (Real-time mode)',
            );
          },
          error: (e) {
            // Mode değişimi başarısızsa stream'i hata ile sonlandır
            _inventoryController?.addError(e);
            _inventoryController?.close();
            _inventoryController = null;
          },
        );
      },
      onCancel: () async {
        // Listener iptal etti — Answer Mode'a geri al
        await _setWorkingMode(_modeAnswer);
        _inventoryController = null;
        MedLogger.info(unit: LogUnit.rfid, swreq: 'SWREQ-CLI-RFID-002', message: 'Inventory durdu (Answer mode)');
      },
    );

    _inventoryController = controller;
    return controller.stream;
  }

  @override
  Future<Result<void>> stopInventory() async {
    if (!_inventoryActive) return const Result.ok(null);

    final controller = _inventoryController!;
    _inventoryController = null;

    // Mode'u Answer'a al
    final result = await _setWorkingMode(_modeAnswer);

    // Stream'i kapat (listener'a done event gider)
    await controller.close();

    return result;
  }

  @override
  Future<Result<RfidReaderInfo>> testConnection({required String ip, required int port}) => _testWith(
    () => TcpRfidTransport.connect(ip, port, timeout: const Duration(seconds: _connectTimeoutSeconds)),
    unreachable: (m) => contextlessL10n().hw_rfid_unreachableError(m),
  );

  /// [SWREQ-CLI-RFID-005] RS232 bağlantı testi: portu ayrı açar, okuyucu
  /// bilgisini ister, kapatır. Kalıcı bağlantı açıksa aynı port kullanılamaz.
  Future<Result<RfidReaderInfo>> testSerialConnection(
    String portName, {
    int baudRate = SerialRfidTransport.defaultBaudRate,
  }) => _testWith(
    () async => SerialRfidTransport.open(portName, baudRate: baudRate),
    unreachable: (m) => contextlessL10n().hw_rfid_connectFailedError(m),
  );

  Future<Result<RfidReaderInfo>> _testWith(
    Future<RfidTransport> Function() open, {
    required String Function(String message) unreachable,
  }) async {
    RfidTransport? transport;
    StreamSubscription<List<int>>? sub;
    try {
      transport = await open();

      // Yanıt parça parça gelebilir (seri portta tipik) — tam çerçeve
      // ([Len] + Len bayt) birikene kadar topla.
      final completer = Completer<Uint8List>();
      final buffer = BytesBuilder(copy: false);
      sub = transport.data.listen(
        (chunk) {
          buffer.add(chunk);
          final bytes = buffer.toBytes();
          if (bytes.isNotEmpty && bytes.length >= bytes[0] + 1 && !completer.isCompleted) {
            completer.complete(Uint8List.sublistView(bytes, 0, bytes[0] + 1));
          }
        },
        onError: (Object e) {
          if (!completer.isCompleted) completer.completeError(e);
        },
      );

      transport.write(_buildPacket(_cmdGetReaderInformation, []));

      final resp = await completer.future.timeout(const Duration(seconds: _commandResponseTimeoutSeconds));

      if (resp.length < 9) {
        return Result.error(ServiceException(message: contextlessL10n().hw_rfid_invalidResponseError, statusCode: 502));
      }

      final info = RfidReaderInfo(
        firmwareVersion: '${resp[4]}.${resp[5]}',
        readerType: resp[6],
        maxPower: resp[7],
        currentPower: resp[8],
      );

      MedLogger.info(
        unit: LogUnit.rfid,
        swreq: 'SWREQ-CLI-RFID-003',
        message: 'RFID bağlantı testi başarılı',
        context: {'target': transport.description, 'fw': info.firmwareVersion},
      );

      return Result.ok(info);
    } on RfidTransportException catch (e) {
      return Result.error(ServiceException(message: unreachable(e.message), statusCode: 503));
    } on TimeoutException {
      return Result.error(ServiceException(message: contextlessL10n().hw_rfid_testTimeoutError, statusCode: 408));
    } finally {
      await sub?.cancel();
      await transport?.close();
    }
  }

  @override
  Future<Result<void>> setPower(int dbm) async {
    if (_inventoryActive) {
      return Result.error(
        ServiceException(message: contextlessL10n().hw_rfid_powerChangeBlockedError, statusCode: 409),
      );
    }
    final result = await _sendCommandAndWait(_cmdSetPower, [dbm]);
    return result.when(
      ok: (_) {
        MedLogger.info(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-004',
          message: 'RF güç ayarlandı',
          context: {'dbm': dbm},
        );
        return const Result.ok(null);
      },
      error: (e) => Result.error(e),
    );
  }

  Future<Result<void>> _setWorkingMode(int mode) async {
    final result = await _sendCommandAndWait(_cmdSetWorkingMode, [mode]);
    return result.when(
      ok: (resp) {
        // Cevap status byte'ı kontrol et (response: [Len][Adr][0x76][Status]...)
        if (resp.length >= 4 && resp[3] != 0x00) {
          return Result.error(
            ServiceException(
              message: contextlessL10n().hw_rfid_setModeRejectedError(resp[3].toRadixString(16)),
              statusCode: 502,
            ),
          );
        }
        return const Result.ok(null);
      },
      error: (e) => Result.error(e),
    );
  }

  /// Bağlı antenleri yeniden tespit eder ve yalnızca onları etkinleştirir
  /// (bağlantıdaki adaptive akışın aynısı). Answer Mode'da, envanter
  /// çalışmıyorken çağrılmalı. Dönen değer bağlı anten maskesidir.
  Future<Result<int>> detectAntennas() async {
    if (_transport == null) {
      return Result.error(ServiceException(message: contextlessL10n().hw_rfid_notConnectedError, statusCode: 503));
    }
    final result = await _setWorkingAntennaAdaptive(_antennaMask4);
    _connectedAntennaMask = result.when(ok: (mask) => mask, error: (_) => 0);
    return result;
  }

  Future<Result<void>> _setWorkingAntenna(int mask) async {
    final result = await _sendCommandAndWait(_cmdSetWorkingAntenna, [mask]);
    return result.when(
      ok: (resp) {
        if (resp.length >= 4 && resp[3] != 0x00) {
          final status = resp[3];
          final l10n = contextlessL10n();
          final hint = status == _statusAntennaCheckFailure ? l10n.hw_rfid_antennaConnFailedHint : '';
          return Result.error(
            ServiceException(
              message: '${l10n.hw_rfid_setAntennaRejectedError(status.toRadixString(16))}$hint',
              statusCode: 502,
            ),
          );
        }
        MedLogger.info(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-001',
          message: 'Çalışma antenleri ayarlandı',
          context: {'mask': '0x${mask.toRadixString(16)}'},
        );
        return const Result.ok(null);
      },
      error: (e) => Result.error(e),
    );
  }

  /// İstenen maskedeki antenleri etkinleştirmeye çalışır. Okuyucu boş port
  /// nedeniyle 0xF9 dönerse, maskeyi tek tek azaltarak yalnızca bağlı
  /// portları bulup etkinleştirir. Hangi portların bağlı olduğu önceden
  /// bilinmeyen kurulumlar (manager) için.
  Future<Result<int>> _setWorkingAntennaAdaptive(int desiredMask) async {
    // Önce istenen maskeyi dene (en yaygın durum: hepsi bağlı)
    final full = await _setWorkingAntenna(desiredMask);
    final fullOk = full.when(ok: (_) => true, error: (_) => false);
    if (fullOk) return Result.ok(desiredMask);

    // 0xF9 → en az bir port boş. Bağlı portları tek tek tespit et.
    var connectedMask = 0x00;
    for (var bit = 0; bit < 4; bit++) {
      final single = 1 << bit;
      if (desiredMask & single == 0) continue; // bu portu zaten istemiyoruz

      final probe = await _setWorkingAntenna(single);
      final ok = probe.when(ok: (_) => true, error: (_) => false);
      if (ok) connectedMask |= single;
    }

    if (connectedMask == 0x00) {
      return Result.error(
        ServiceException(message: contextlessL10n().hw_rfid_noAntennaConnectedError, statusCode: 502),
      );
    }

    // Bulunan bağlı portların hepsini birlikte etkinleştir.
    final finalResult = await _setWorkingAntenna(connectedMask);
    return finalResult.when(
      ok: (_) {
        MedLogger.info(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-001',
          message: 'Bağlı antenler otomatik tespit edildi',
          context: {'mask': '0x${connectedMask.toRadixString(16)}'},
        );
        return Result.ok(connectedMask);
      },
      error: (e) => Result.error(e),
    );
  }

  Future<Result<Uint8List>> _sendCommandAndWait(int cmd, List<int> data) async {
    final transport = _transport;
    if (transport == null) {
      return Result.error(ServiceException(message: contextlessL10n().hw_rfid_notConnectedError, statusCode: 503));
    }
    if (_pendingCommandCompleter != null) {
      return Result.error(ServiceException(message: contextlessL10n().hw_rfid_commandPendingError, statusCode: 409));
    }

    final completer = Completer<Uint8List>();
    _pendingCommandCompleter = completer;
    final traffic = HardwareTrafficLog.instance;
    final watch = Stopwatch()..start();

    try {
      final packet = _buildPacket(cmd, data);
      transport.write(packet);
      traffic.addBytes(HardwareChannel.rfid, HardwareFrameKind.tx, packet, target: transport.description);

      final resp = await completer.future.timeout(const Duration(seconds: _commandResponseTimeoutSeconds));
      traffic.addBytes(
        HardwareChannel.rfid,
        HardwareFrameKind.rx,
        resp,
        target: transport.description,
        elapsed: watch.elapsed,
      );

      return Result.ok(resp);
    } on TimeoutException {
      traffic.add(
        HardwareChannel.rfid,
        HardwareFrameKind.timeout,
        'cmd=0x${cmd.toRadixString(16).padLeft(2, '0')}',
        target: transport.description,
        elapsed: watch.elapsed,
      );
      return Result.error(
        ServiceException(
          message: contextlessL10n().hw_rfid_commandTimeoutError(cmd.toRadixString(16)),
          statusCode: 408,
        ),
      );
    } catch (e) {
      return Result.error(
        ServiceException(message: contextlessL10n().hw_rfid_commandErrorWithDetail(e.toString()), statusCode: 500),
      );
    } finally {
      _pendingCommandCompleter = null;
    }
  }

  // ── Internal: Bağlantı olayları ─────────────────────────────────────────

  void _handleIncomingData(List<int> chunk) {
    _rxBuffer.add(chunk);
    _processBuffer();
  }

  void _handleTransportError(Object e, StackTrace st) {
    HardwareTrafficLog.instance.add(HardwareChannel.rfid, HardwareFrameKind.event, 'bağlantı hatası: $e');
    MedLogger.error(
      unit: LogUnit.rfid,
      swreq: 'SWREQ-CLI-RFID-001',
      message: 'RFID bağlantı hatası (okuma)',
      context: {'error': e.toString()},
    );
    _pendingCommandCompleter?.completeError(e);
    _inventoryController?.addError(e);
  }

  void _handleTransportDone() {
    HardwareTrafficLog.instance.add(HardwareChannel.rfid, HardwareFrameKind.event, 'bağlantı karşı taraftan kapatıldı');
    MedLogger.warn(
      unit: LogUnit.rfid,
      swreq: 'SWREQ-CLI-RFID-001',
      message: 'RFID bağlantısı karşı taraftan kapatıldı',
    );
    final transport = _transport;
    _transport = null;
    _transportSub = null;
    transport?.close();
    _pendingCommandCompleter?.completeError(StateError('Bağlantı kapandı'));
    _inventoryController?.close();
    _inventoryController = null;
  }

  /// Buffer'daki bytelardan tam frame'leri ayrıştır.
  /// Frame: [Len][Adr][Cmd][Data...][CRC_LSB][CRC_MSB]
  /// Toplam frame uzunluğu = Len + 1 (Len byte'ı kendisi sayılmaz; Len = data_len + 4)
  void _processBuffer() {
    final bytes = _rxBuffer.toBytes();
    var consumed = 0;

    while (consumed < bytes.length) {
      final remaining = bytes.length - consumed;
      if (remaining < 5) break; // En küçük frame: [Len][Adr][Cmd][CRC_LSB][CRC_MSB]

      final len = bytes[consumed];
      final frameSize = len + 1;

      if (remaining < frameSize) break; // Tam frame henüz gelmedi

      final frame = Uint8List.sublistView(bytes, consumed, consumed + frameSize);
      _dispatchFrame(frame);
      consumed += frameSize;
    }

    // Tüketilenleri buffer'dan at, kalanları yeniden yükle
    _rxBuffer.clear();
    if (consumed < bytes.length) {
      _rxBuffer.add(bytes.sublist(consumed));
    }
  }

  /// Tam bir frame geldiğinde çağrılır. Frame'in türüne göre yönlendirir:
  ///   - reCmd 0xEE → Real-time mode tag/heartbeat paketi → inventory stream
  ///   - Diğer reCmd'ler → bekleyen senkron komut cevabı
  void _dispatchFrame(Uint8List frame) {
    if (frame.length < 5) return;

    final reCmd = frame[2];

    if (reCmd == _reCmdRealtimeTag) {
      _dispatchRealtimeFrame(frame);
      return;
    }

    // Senkron cevap — bekleyen completer'a ver
    final completer = _pendingCommandCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete(frame);
    }
  }

  void _dispatchRealtimeFrame(Uint8List frame) {
    // Format: [Len][Adr][0xEE][Status][Data...][CRC_LSB][CRC_MSB]
    if (frame.length < 5) return;
    final status = frame[3];

    switch (status) {
      case _statusRealtimeTagOk:
        final tag = _parseRealtimeTag(frame);
        if (tag != null) {
          _inventoryController?.add(tag);
        }
        break;

      case _statusRealtimeHeartbeat:
        // Heartbeat — şimdilik sadece log'la
        MedLogger.info(unit: LogUnit.rfid, swreq: 'SWREQ-CLI-RFID-002', message: 'RFID heartbeat alındı (tag yok)');
        break;

      default:
        MedLogger.warn(
          unit: LogUnit.rfid,
          swreq: 'SWREQ-CLI-RFID-002',
          message: 'Real-time frame tanımsız status',
          context: {'status': '0x${status.toRadixString(16)}'},
        );
    }
  }

  /// Real-time tag paketini parse eder.
  /// Format: [Len][Adr][0xEE][0x00][Ant][LenEpc][EPC...][RSSI][CRC_LSB][CRC_MSB]
  RfidTag? _parseRealtimeTag(Uint8List frame) {
    // Minimum: 4 başlık + 1 ant + 1 lenEpc + 1+ EPC + 1 rssi + 2 CRC
    if (frame.length < 10) return null;

    final ant = frame[4];
    final lenEpc = frame[5];

    final epcStart = 6;
    final epcEnd = epcStart + lenEpc;

    // EPC + RSSI + CRC sığıyor mu?
    if (frame.length < epcEnd + 1 + 2) return null;

    final epcBytes = frame.sublist(epcStart, epcEnd);
    final epc = epcBytes.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join();

    final rawRssi = frame[epcEnd];
    final rssi = rawRssi >= 128 ? rawRssi - 256 : rawRssi;

    return RfidTag(epc: epc, rssi: rssi, antenna: ant);
  }

  // ── Yardımcı: Paket / CRC ───────────────────────────────────────────────

  Uint8List _buildPacket(int cmd, List<int> data) {
    final len = data.length + 4;
    final payload = [len, 0x00, cmd, ...data];
    final crc = _crc16(payload);
    return Uint8List.fromList([...payload, ...crc]);
  }

  /// CRC-16/MCRF4XX
  List<int> _crc16(List<int> data) {
    var crc = 0xFFFF;
    for (final b in data) {
      crc ^= b;
      for (var i = 0; i < 8; i++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0x8408 : crc >> 1;
      }
    }
    return [crc & 0xFF, (crc >> 8) & 0xFF];
  }
}
