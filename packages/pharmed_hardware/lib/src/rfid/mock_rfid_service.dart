import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Sahte RFID okuyucu (HARDWARE=mock / RFID_REAL=false).
///
/// Gerçek TCP bağlantısı kurmaz. Okuyucunun "gördüğü" etiketler [tags]
/// listesidir (EPC → RSSI); geliştirme panelinden etiket eklenip çıkarılarak
/// kabine ilaç konması / kabinden ilaç alınması taklit edilir. Başlangıçta boştur.
class MockRfidService implements IRfidService {
  /// Kabin içindeki etiketin RSSI'ı (antene yakın, güçlü).
  static const insideRssi = -50;

  bool _connected = false;

  /// Okuyucunun gördüğü etiketler: EPC → RSSI. Değişiklik sonraki okumalara yansır.
  final ValueNotifier<Map<String, int>> tags = ValueNotifier(const {});

  /// Etiketi kabine koyar (varsa RSSI'ını günceller).
  void putTag(String epc, {int rssi = insideRssi}) => tags.value = Map.unmodifiable({...tags.value, epc: rssi});

  /// Etiketi kabinden çıkarır.
  void removeTag(String epc) {
    if (!tags.value.containsKey(epc)) return;
    tags.value = Map.unmodifiable(Map.of(tags.value)..remove(epc));
  }

  /// Etiket listesini topluca değiştirir.
  void setTags(Map<String, int> value) => tags.value = Map.unmodifiable(value);

  List<RfidTag> get _currentTags => [
    for (final MapEntry(key: epc, value: rssi) in tags.value.entries) RfidTag(epc: epc, rssi: rssi, antenna: 1),
  ];

  @override
  bool get isConnected => _connected;

  @override
  Future<Result<void>> connect(String host, int port) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _connected = true;
    return const Result.ok(null);
  }

  @override
  Future<void> disconnect() async {
    await stopInventory();
    _connected = false;
  }

  Future<Result<List<RfidTag>>> scan() async {
    if (!_connected) {
      return Result.error(ServiceException(message: contextlessL10n().hw_rfid_mockNotConnectedError, statusCode: 503));
    }
    // Gerçek scan süresini simüle et
    await Future.delayed(const Duration(seconds: 2));
    return Result.ok(_currentTags);
  }

  @override
  Future<Result<void>> setPower(int dbm) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<RfidReaderInfo>> testConnection({required String ip, required int port}) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return const Result.ok(RfidReaderInfo(firmwareVersion: '3.2', readerType: 1, maxPower: 30, currentPower: 22));
  }

  StreamController<RfidTag>? _inventory;
  Timer? _inventoryTimer;

  /// Real-time mode taklidi: [tags] her 500 ms'de bir yeniden okunur.
  /// Gerçek okuyucudaki 3 sn'lik kayıp zaman aşımına takılmasın diye
  /// etiketler sürekli tazelenir; [tags] değişirse (etiket eklendi/çıkarıldı)
  /// sonraki okumalara yansır.
  @override
  Stream<RfidTag> startInventory() {
    if (!_connected) {
      throw StateError('startInventory: bağlı değil. Önce connect() çağırın.');
    }
    if (_inventory != null) {
      throw StateError('startInventory: zaten aktif. Önce stopInventory() çağırın.');
    }
    final controller = StreamController<RfidTag>();
    _inventory = controller;
    void emitAll() {
      if (controller.isClosed) return;
      for (final tag in _currentTags) {
        controller.add(tag);
      }
    }

    controller.onListen = () {
      emitAll();
      _inventoryTimer = Timer.periodic(const Duration(milliseconds: 500), (_) => emitAll());
    };
    return controller.stream;
  }

  @override
  Future<Result<void>> stopInventory() async {
    _inventoryTimer?.cancel();
    _inventoryTimer = null;
    final controller = _inventory;
    _inventory = null;
    // Dinleyici yoksa close() future'u tamamlanmaz — beklenmez.
    unawaited(controller?.close());
    return const Result.ok(null);
  }
}
