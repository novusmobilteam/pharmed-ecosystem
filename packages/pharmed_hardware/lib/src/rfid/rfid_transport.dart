// packages/pharmed_hardware/lib/src/rfid/rfid_transport.dart
//
// [SWREQ-CLI-RFID-005] [IEC 62304 §5.5]
// UHFEx10 RFID okuyucu için bağlantı katmanı. Protokol (paket, CRC, mod,
// anten, güç) RfidService'te ortaktır; burada yalnız baytların nasıl
// taşındığı değişir:
//   - TcpRfidTransport    → Ethernet sürümü (ör. 192.168.1.190:6000)
//   - SerialRfidTransport → RS232 sürümü (ör. COM4 @ 57600, 8N1)
//
// Sınıf: Class B

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_libserialport/flutter_libserialport.dart';

/// Okuyucuya giden/gelen ham bayt kanalı.
abstract class RfidTransport {
  /// Rapor/log için kısa tanım (`192.168.1.190:6000`, `COM4 @ 57600`).
  String get description;

  /// Okuyucudan gelen ham baytlar. Bağlantı karşı taraftan kapanırsa done,
  /// okuma hatasında error olayı gelir.
  Stream<List<int>> get data;

  void write(Uint8List bytes);

  /// Bağlantıyı kapatır; tekrar çağrılması zararsızdır.
  Future<void> close();
}

/// Okuyucuya bağlantı açılamadı (port yok/meşgul, ağ hatası…).
class RfidTransportException implements Exception {
  const RfidTransportException(this.message);

  final String message;

  @override
  String toString() => message;
}

// ── TCP ───────────────────────────────────────────────────────────────

class TcpRfidTransport implements RfidTransport {
  TcpRfidTransport._(this._socket, this.description);

  final Socket _socket;

  @override
  final String description;

  /// [SocketException]'ı [RfidTransportException]'a çevirir.
  static Future<TcpRfidTransport> connect(String host, int port, {required Duration timeout}) async {
    try {
      final socket = await Socket.connect(host, port, timeout: timeout);
      return TcpRfidTransport._(socket, '$host:$port');
    } on SocketException catch (e) {
      throw RfidTransportException(e.message);
    }
  }

  @override
  Stream<List<int>> get data => _socket;

  @override
  void write(Uint8List bytes) => _socket.add(bytes);

  @override
  Future<void> close() async {
    // close() yerine destroy() — RST gönderir, FIN/ACK handshake beklemez.
    // Okuyucunun port'u daha hızlı serbest bırakmasını sağlar.
    _socket.destroy();
  }
}

// ── RS232 ─────────────────────────────────────────────────────────────

class SerialRfidTransport implements RfidTransport {
  SerialRfidTransport._(this._port, this._reader, this.description);

  final SerialPort _port;
  final SerialPortReader _reader;
  bool _closed = false;

  @override
  final String description;

  /// UHFEx10 RS232 sürümünün desteklediği hızlar; fabrika ayarı 57600.
  static const supportedBaudRates = [9600, 19200, 38400, 57600, 115200];
  static const defaultBaudRate = 57600;

  /// Yazma zaman aşımı. Komut paketleri birkaç bayt olduğundan 57600'de
  /// milisaniyeler sürer; süre dolarsa hat/port sorunu vardır.
  static const _writeTimeoutMs = 500;

  /// Sistemdeki seri portlar. Hata olursa boş liste.
  static List<String> availablePorts() {
    try {
      return SerialPort.availablePorts;
    } catch (_) {
      return const [];
    }
  }

  static SerialRfidTransport open(String portName, {int baudRate = defaultBaudRate}) {
    final port = SerialPort(portName);
    if (!port.openReadWrite()) {
      final error = SerialPort.lastError;
      port.dispose();
      throw RfidTransportException('$portName açılamadı${error != null ? ' ($error)' : ' (port meşgul ya da yok)'}');
    }

    try {
      final config = SerialPortConfig()
        ..baudRate = baudRate
        ..bits = 8
        ..parity = SerialPortParity.none
        ..stopBits = 1
        ..setFlowControl(SerialPortFlowControl.none);
      port.config = config;
      config.dispose();
      port.flush(SerialPortBuffer.both);
    } catch (e) {
      _release(port);
      throw RfidTransportException('$portName yapılandırılamadı ($e)');
    }

    return SerialRfidTransport._(port, SerialPortReader(port), '$portName @ $baudRate');
  }

  @override
  Stream<List<int>> get data => _reader.stream;

  @override
  void write(Uint8List bytes) {
    if (_closed) throw const RfidTransportException('Seri port kapalı');
    final written = _port.write(bytes, timeout: _writeTimeoutMs);
    if (written < bytes.length) {
      throw RfidTransportException('Seri porta yazılamadı ($written/${bytes.length} bayt)');
    }
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    // Önce okuyucu isolate'i, sonra port (SerialCommunicationService ile aynı sıra).
    try {
      _reader.close();
    } catch (_) {
      // Bilinçli: Kapatma/temizleme: kaynak zaten kapalı ya da yoksa hata önemsizdir.
    }
    _release(_port);
  }

  static void _release(SerialPort port) {
    try {
      if (port.isOpen) port.close();
    } catch (_) {
      // Bilinçli: Kapatma/temizleme: kaynak zaten kapalı ya da yoksa hata önemsizdir.
    }
    port.dispose();
  }
}
