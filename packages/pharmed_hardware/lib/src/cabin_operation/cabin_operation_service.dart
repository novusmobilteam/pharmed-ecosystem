// [SWREQ-HW-001] [IEC 62304 §5.5]
// Kabin operasyon servisi — gerçek implementasyon.
//
// DESTEKLENEN KABİN TİPLERİ:
//   Master kabin → openMasterDrawer / openMasterCubicDrawer /
//                  openMasterSerumDrawer / streamMasterDrawerStatus /
//                  streamMasterSerumDrawerStatus
//   Mobil kabin  → openMobileDrawer / getMobileDrawerStatus /
//                  streamMobileDrawerStatus
//
// RS485 YARÍ-DUBLEKS NOTLARI:
//   • TX sırasında RX dinlenemez (half-duplex)
//   • Her TX sonrası kısa gecikme bırakılır
//   • Echo filtreleme ISerialCommunicationService katmanında yapılır
//
// Sınıf: Class B

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';


class CabinOperationService implements ICabinOperationService {
  /// [readSavedComPort]: hedef port verilmediğinde kullanılacak kayıtlı COM portunu
  /// döner (client'ta uygulama ayarlarından okunur).
  CabinOperationService({
    required ISerialCommunicationService serialService,
    required Future<String?> Function() readSavedComPort,
  }) : _serialService = serialService,
       _readSavedComPort = readSavedComPort;

  final ISerialCommunicationService _serialService;
  final Future<String?> Function() _readSavedComPort;
  ManagementCard? _cachedManager;
  Future<ManagementCard?>? _inFlightScan;

  /// Bu bağlantıda satır seçimi bırakılmamış yönetim kartı adresleri.
  /// `T`/`Z` komutları adres taşımadığından, satırı seçili kalan HER kart komutu
  /// kendi kontrol kartına iletir (bkz. docs/hardware/rs485-protokol.md). Başka bir
  /// kartta satır seçmeden önce bunların seçimi `00` ile bırakılır.
  final Set<int> _managersWithSelection = {};

  /// Hat işlemlerini (satır seç + komut) sıraya koyan kuyruğun sonu.
  ///
  /// Seri servis tek bir komutu kilitler, ama "satır seç → komut gönder" ikilisini
  /// kilitlemez. Sensör okuması (Ya49/Ya50 + Ya00) ile mobil çekmece komutları
  /// (Ya26 + T) arasına girince satır seçimi bozuluyor, açma komutu boşa gidiyor
  /// ve yanıtlar karışabiliyordu. Bkz. [_lineTransaction].
  Future<void> _lineTail = Future<void>.value();

  /// Akü okumasında ham yanıt periyodik loglanır (her N okumada bir).
  static const int _batteryRawLogEvery = 30;
  int _batteryReadCount = 0;

  // ── Sabitler ──────────────────────────────────────────────────────────────

  /// Serum kartını slave moda alan satır adresi.
  /// Bu değerle yönetim kartına komut gönderildiğinde
  /// serum kartı T komutlarını dinlemeye başlar.
  static const int _serumSlaveRow = 26;

  /// Serum kartı komutlarında drawer değeri her zaman 0'dır.
  /// Serum kartında drawer kavramı yoktur; port tek adres boyutudur.
  static const int _serumDrawer = 0;

  /// Sensör polling aralığı — ısı/nem ve akü yavaş değişen büyüklükler.
  static const _sensorInterval = Duration(seconds: 10);

  /// Akü voltajı yumuşatma penceresi (LiFePO4 platosunda titremeyi azaltır).
  final _recentVolts = <double>[];

  /// Kübik `S` komutu yanıt kodları.
  static const String _rawCubicOpen = 'ac';
  static const String _rawCubicClosed = 'kp';

  /// Master kart slave karttan 250ms içinde yanıt alamadı.
  static const String _rawCubicSlaveTimeout = 'hz';
  static const String _rawCubicDrawerNotOpen = 'ht';
  static const String _rawCubicChecksumError = 'nc';
  static const String _rawCubicInvalidCommand = 'no';

  @override
  void triggerManualClose() {}

  @override
  void triggerManualLidClose() {}

  @override
  Future<ManagementCard?> getOrScanManager({String? targetPort}) async {
    // Cache'de manager varsa ve bağlantı hâlâ ayakta ise, taramadan dön
    if (_cachedManager != null && _serialService.isConnected) {
      return _cachedManager;
    }

    // Zaten devam eden bir tarama varsa ONU bekle — ikinci bir bağlantı açma.
    // Dashboard'da birden fazla widget (kabin durumu + sensör) aynı anda
    // çağırdığında port çakışmasını (errno 5) önler.
    final existing = _inFlightScan;
    if (existing != null) {
      return existing;
    }

    final scan = _doScan(targetPort);
    _inFlightScan = scan;
    try {
      return await scan;
    } finally {
      _inFlightScan = null;
    }
  }

  /// Asıl tarama mantığı — tek seferde bir tane çalışır.
  Future<ManagementCard?> _doScan(String? targetPort) async {
    final preferredPort = targetPort ?? await _readSavedComPort();

    if (preferredPort == null) {
      MedLogger.error(unit: LogUnit.cabin, swreq: 'SWREQ-CABIN-OP-003', message: 'COM port bilinmiyor — cache boş');
      return null;
    }

    final manager = await _tryConnectAndScan(preferredPort);
    if (manager != null) return manager;

    MedLogger.error(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CABIN-OP-003',
      message: 'Yönetim kartı bulunamadı',
      context: {'port': preferredPort},
    );
    return null;
  }

  Future<ManagementCard?> _tryConnectAndScan(String port) async {
    try {
      if (_serialService.isConnected) {
        await _serialService.disconnect();
      }

      _cachedManager = null;

      await _serialService.connectToPort(port);
      _managersWithSelection.clear();
      await _releaseAllSelections();
      final found = await scanManagementCard();

      if (found != null) {
        _cachedManager = found;
        return found;
      }
    } catch (e) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CABIN-OP-003',
        message: 'Port denemesi başarısız',
        context: {'port': port, 'error': e.toString()},
      );
    }
    return null;
  }

  @override
  Future<ManagementCard?> scanManagementCard({String? targetPort, int? targetAddressIndex}) async {
    debugPrint('🔍 Yönetim kartı aranıyor...');

    // Warmup — hattı uyandır
    for (int w = 0; w < 2; w++) {
      try {
        await _serialService.sendAndReceive(
          CommandBuilder.buildManagementCommand(addressIndex: 1, row: 0),
          timeout: const Duration(milliseconds: 800),
        );
      } catch (_) {
        // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // Hedef adres belirtilmişse: SADECE o adresi dene, çoklu-adres taramasına düşme.
    // Çoklu kabin senaryosunda "önce A'yı dene, sonra hepsini tara" mantığı yanlış
    // kabini bulabilir — burada hangi kabini arayacağımızı zaten biliyoruz.
    if (targetAddressIndex != null) {
      String? lastResponse;
      String? lastError;
      for (int attempt = 0; attempt < 4; attempt++) {
        try {
          final response = await _serialService.sendAndReceive(
            CommandBuilder.buildManagementCommand(addressIndex: targetAddressIndex, row: 0),
            timeout: const Duration(milliseconds: 800),
          );
          debugPrint(response);
          lastResponse = response;
          if (response != null && response.trim() == '+ok-') {
            MedLogger.info(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-CABIN-OP-003',
              message: 'Yönetim kartı bulundu (hedef adres)',
              context: {'adres': targetAddressIndex, 'deneme': attempt + 1},
            );
            return ManagementCard(addressIndex: targetAddressIndex);
          }
        } catch (e) {
          lastError = e.toString();
        }
        await Future.delayed(const Duration(milliseconds: 150));
      }

      // Teşhis: hatta hangi adreslerin cevap verdiğini kaydet. Kart yanlış adreste mi
      // (ör. fabrika varsayılanı A), hiç mi yok — loglardan ayırt edilebilsin.
      // Davranış değişmez: kabin yalnızca hedef adreste kabul edilir.
      final responders = await _probeResponsiveAddresses(exclude: targetAddressIndex);

      MedLogger.error(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CABIN-OP-003',
        message: 'Hedef adreste yönetim kartı bulunamadı',
        context: {
          'adres': targetAddressIndex,
          'adresHarf': ManagementCard(addressIndex: targetAddressIndex).addressChar.toUpperCase(),
          'sonYanit': lastResponse?.trim(),
          'sonHata': lastError,
          'yanitVerenAdresler': responders
              .map((i) => '$i/${ManagementCard(addressIndex: i).addressChar.toUpperCase()}')
              .toList(),
        },
      );
      return null;
    }

    // 1. ÖNCE adres 1'i (A) birkaç kez dene — yeni cihazların varsayılanı
    for (int attempt = 0; attempt < 4; attempt++) {
      try {
        final response = await _serialService.sendAndReceive(
          CommandBuilder.buildManagementCommand(addressIndex: 1, row: 0),
          timeout: const Duration(milliseconds: 800),
        );
        debugPrint(response);
        if (response != null && response.trim() == '+ok-') {
          MedLogger.info(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CABIN-OP-003',
            message: 'Yönetim kartı bulundu (varsayılan A)',
            context: {'adres': 1, 'deneme': attempt + 1},
          );
          return ManagementCard(addressIndex: 1);
        }
      } catch (_) {
        // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
      }
      await Future.delayed(const Duration(milliseconds: 150));
    }

    // 2. A bulunamadıysa — diğer adresleri tara (eski/farklı cihazlar için)
    MedLogger.warn(unit: LogUnit.cabin, swreq: 'SWREQ-CABIN-OP-003', message: 'Adres A bulunamadı, tam tarama yapılıyor');

    for (int i = 2; i <= 16; i++) {
      for (int attempt = 0; attempt < 2; attempt++) {
        try {
          final response = await _serialService.sendAndReceive(
            CommandBuilder.buildManagementCommand(addressIndex: i, row: 0),
            timeout: const Duration(milliseconds: 800),
          );
          if (response != null && response.trim() == '+ok-') {
            MedLogger.info(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-CABIN-OP-003',
              message: 'Yönetim kartı bulundu',
              context: {'adres': i, 'deneme': attempt + 1},
            );
            return ManagementCard(addressIndex: i);
          }
        } catch (_) {
          // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
        }
        await Future.delayed(const Duration(milliseconds: 80));
      }
    }
    return null;
  }

  /// 1-16 arası adresleri birer kez yoklar, `+ok-` dönenleri listeler (yalnız teşhis amaçlı).
  Future<List<int>> _probeResponsiveAddresses({int? exclude}) async {
    final found = <int>[];
    for (int i = 1; i <= 16; i++) {
      if (i == exclude) continue;
      try {
        final response = await _serialService.sendAndReceive(
          CommandBuilder.buildManagementCommand(addressIndex: i, row: 0),
          timeout: const Duration(milliseconds: 250),
        );
        if (response != null && response.trim() == '+ok-') found.add(i);
      } catch (_) {
        // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
      }
      await Future.delayed(const Duration(milliseconds: 80));
    }
    return found;
  }

  @override
  Future<List<ControlCard>> discoverControlCards(ManagementCard manager, {CabinType? expectedType}) async {
    final List<ControlCard> foundCards = [];
    debugPrint('🔍 Kontrol kartları taranıyor (Yönetici: ${manager.addressChar})...');

    // [#189] T komutları adres taşımaz: başka bir kabinin kartında satır seçili
    // kalmışsa (ör. B'deki serum kartı satır 26'da) o kart da cevap verir ve
    // boş satırlar ".250" ile dolar. Önceki oturumdan / başka uygulamadan kalan
    // seçimler bu bağlantıda bilinmediği için taramadan önce hattaki TÜM
    // yönetim kartlarında seçim bırakılır.
    await _releaseAllSelections();
    _managersWithSelection.clear();

    for (int row = 1; row <= 26; row++) {
      // Satır seçimi — 2 deneme (donanım gecikmesi toleransı)
      bool isRowSelected = false;
      for (int attempt = 0; attempt < 2; attempt++) {
        if (await _selectRow(manager.addressIndex, row)) {
          isRowSelected = true;
          break;
        }
        await Future.delayed(const Duration(milliseconds: 50));
      }

      if (!isRowSelected) {
        debugPrint('⚠️ Satır $row seçilemedi, atlanıyor.');
        continue;
      }

      // Kart tipi sorgusu — 3 deneme
      final typeCommand = CommandBuilder.buildDrawerCommand(action: DeviceAction.type, port: 1, drawer: 1);

      for (int attempt = 0; attempt < 3; attempt++) {
        try {
          final typeResponse = await _serialService.sendAndReceive(
            typeCommand,
            timeout: const Duration(milliseconds: 250),
          );

          if (typeResponse != null && typeResponse.startsWith('.') && typeResponse.endsWith(',')) {
            debugPrint('✅ Satır $row: Kart bulundu → $typeResponse (deneme: ${attempt + 1})');
            foundCards.add(ControlCard(rowAddress: row, rawTypeResponse: typeResponse));
            break;
          }
        } catch (_) {
          // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
        }

        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    // Tarama son seçili satırı (ör. 26) açık bırakmasın — aksi halde sonraki T
    // komutları bu kabinin kartına da gider.
    await _selectRow(manager.addressIndex, 0);

    debugPrint('📊 Toplam ${foundCards.length} kontrol kartı bulundu.');
    return foundCards;
  }

  @override
  Future<void> openMobileDrawer({required ManagementCard manager, required int port}) =>
      _lineTransaction(() => _openMobileDrawer(manager: manager, port: port));

  Future<void> _openMobileDrawer({required ManagementCard manager, required int port}) async {
    final isSelected = await _selectRow(manager.addressIndex, _serumSlaveRow);
    if (!isSelected) {
      throw SerialPortException(message: contextlessL10n().hw_cabinOps_serumSlaveModeError);
    }
    await Future.delayed(const Duration(milliseconds: 150));

    final command = CommandBuilder.buildDrawerCommand(action: DeviceAction.open, port: port, drawer: _serumDrawer);

    String? response;
    for (int attempt = 0; attempt < 2; attempt++) {
      response = await _serialService.sendAndReceive(command, timeout: const Duration(milliseconds: 2500));
      if (response != null && (response.contains('.ok') || response.contains(DeviceConstants.responseOk))) {
        debugPrint('✅ Port $port açıldı (deneme ${attempt + 1}).');
        return;
      }
      if (response != null && response.contains('.no')) {
        throw SerialPortException(message: contextlessL10n().hw_cabinOps_solenoidMissingError(port));
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }

    throw SerialPortException(message: contextlessL10n().hw_cabinOps_portOpenFailedError(port, response ?? ''));
  }

  @override
  Future<DrawerPhysicalStatus> getMobileDrawerStatus({required ManagementCard manager, required int port}) =>
      _lineTransaction(() => _getMobileDrawerStatus(manager: manager, port: port));

  Future<DrawerPhysicalStatus> _getMobileDrawerStatus({required ManagementCard manager, required int port}) async {
    final isSelected = await _selectRow(manager.addressIndex, _serumSlaveRow);
    if (!isSelected) return DrawerPhysicalStatus.unknown;

    final statusCommand = CommandBuilder.buildDrawerCommand(
      action: DeviceAction.status,
      port: port,
      drawer: _serumDrawer,
    );

    try {
      final response = await _serialService.sendAndReceive(statusCommand, timeout: const Duration(milliseconds: 500));
      return _parseMobileDrawerStatus(response);
    } catch (_) {
      return DrawerPhysicalStatus.unknown;
    }
  }

  @override
  Stream<DrawerPhysicalStatus> streamMobileDrawerStatus({required ManagementCard manager, required int port}) async* {
    final statusCommand = CommandBuilder.buildDrawerCommand(
      action: DeviceAction.status,
      port: port,
      drawer: _serumDrawer,
    );

    while (true) {
      try {
        // Her döngüde slave mod seçimi (RS485 bus durumu değişmiş olabilir).
        // Seçim + durum sorgusu tek işlem: arada sensör okuması seçimi bozmasın.
        final (isSelected, response) = await _lineTransaction<(bool, String?)>(() async {
          final selected = await _selectRow(manager.addressIndex, _serumSlaveRow);
          if (!selected) return (false, null);
          return (true, await _serialService.sendAndReceive(statusCommand));
        });

        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-CABIN-OP-003',
          message: 'Status poll',
          context: {'slaveSelected': isSelected, 'port': port},
        );

        if (!isSelected) {
          yield DrawerPhysicalStatus.unknown;
          await Future.delayed(DeviceConstants.statusPollingInterval);
          continue;
        }

        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-CABIN-OP-003',
          message: 'Status RAW',
          context: {'cmd': statusCommand, 'response': response},
        );
        yield _parseMobileDrawerStatus(response);
      } catch (e) {
        MedLogger.warn(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-CABIN-OP-003',
          message: 'Status poll exception',
          context: {'error': e.toString()},
        );
        yield DrawerPhysicalStatus.unknown;
      }

      await Future.delayed(DeviceConstants.statusPollingInterval);
    }
  }

  @override
  Future<void> openMasterDrawer({
    required ManagementCard manager,
    required int row,
    required int port,
    required int drawer,
  }) async {
    final command = CommandBuilder.buildDrawerCommand(action: DeviceAction.open, port: port, drawer: drawer);

    final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: command);

    if (response == null || !response.contains(DeviceConstants.responseOk)) {
      throw SerialPortException(
        message: contextlessL10n().hw_cabinOps_masterDrawerOpenFailedError(row, port, drawer, response ?? ''),
      );
    }
  }

  @override
  Future<void> openMasterCubicDrawer({
    required ManagementCard manager,
    required int row,
    required int port,
    required int lidIndex,
  }) async {
    final command = CommandBuilder.buildCubicCommand(action: DeviceAction.open, port: port, row: lidIndex);
    final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: command);

    final failure = _parseCubicOpenFailure(response);
    if (failure != null) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CABIN-OP-003',
        message: 'Kübik kapak açılamadı',
        context: {'row': row, 'port': port, 'lidIndex': lidIndex, 'failure': failure.name, 'response': response},
      );
      throw CubicLidException(failure, detail: response);
    }

    // Kübik mekanik hareket için bekleme
    await Future.delayed(const Duration(milliseconds: 150));
  }

  @override
  Stream<DrawerPhysicalStatus> streamMasterDrawerStatus({
    required ManagementCard manager,
    required int row,
    required int port,
    required int drawer,
  }) async* {
    final statusCommand = CommandBuilder.buildDrawerCommand(action: DeviceAction.status, port: port, drawer: drawer);

    const maxConsecutiveFailures = 6;
    int consecutiveFailures = 0;

    while (true) {
      try {
        final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: statusCommand);
        final status = _parseMasterDrawerStatus(response);

        if (status == DrawerPhysicalStatus.unknown) {
          consecutiveFailures++;
          if (consecutiveFailures >= maxConsecutiveFailures) {
            MedLogger.warn(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-CABIN-OP-003',
              message: 'Durum sorgusu art arda $consecutiveFailures kez basarisiz - timeoutError',
              context: {'row': row, 'port': port, 'drawer': drawer},
            );
            yield DrawerPhysicalStatus.timeoutError;
            consecutiveFailures = 0;
          } else {
            yield status;
          }
        } else {
          consecutiveFailures = 0;
          yield status;
        }
      } catch (_) {
        consecutiveFailures++;
        if (consecutiveFailures >= maxConsecutiveFailures) {
          yield DrawerPhysicalStatus.timeoutError;
          consecutiveFailures = 0;
        } else {
          yield DrawerPhysicalStatus.unknown;
        }
      }

      await Future.delayed(DeviceConstants.statusPollingInterval);
    }
  }

  @override
  Future<void> openMasterSerumDrawer({
    required ManagementCard manager,
    required int row,
    int port = DeviceConstants.masterLockPort,
  }) async {
    // Serum: drawer=0 sabit. Master içindeki serum gözü port 1, bağımsız serum
    // kabininde kapak N → port N (#193).
    final command = CommandBuilder.buildDrawerCommand(action: DeviceAction.open, port: port, drawer: 0);

    final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: command);

    final success =
        response != null &&
        (response.contains(DeviceConstants.responseOk) || response.contains('.ok') || response.contains('h3'));

    if (!success) {
      throw SerialPortException(message: contextlessL10n().hw_cabinOps_masterSerumOpenFailedError(row, response ?? ''));
    }
  }

  @override
  Stream<DrawerPhysicalStatus> streamMasterSerumDrawerStatus({
    required ManagementCard manager,
    required int row,
    int port = DeviceConstants.masterLockPort,
  }) async* {
    // Serum: drawer=0 sabit; port açma ile aynı kapak portu (#193).
    final statusCommand = CommandBuilder.buildDrawerCommand(action: DeviceAction.status, port: port, drawer: 0);

    while (true) {
      try {
        final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: statusCommand);
        yield _parseMasterSerumStatus(response);
      } catch (_) {
        yield DrawerPhysicalStatus.unknown;
      }

      await Future.delayed(DeviceConstants.statusPollingInterval);
    }
  }

  @override
  Future<String?> sendRawCommand({
    required ManagementCard manager,
    required int targetRow,
    required String commandPayload,
  }) => _lineTransaction(() async {
    final isSelected = await _selectRow(manager.addressIndex, targetRow);
    if (!isSelected) return null;

    return await _serialService.sendAndReceive(commandPayload);
  });

  // ════════════════════════════════════════════════════════════════
  // PRIVATE — YARDIMCILAR
  // ════════════════════════════════════════════════════════════════

  /// [body]'yi hattı kullanan diğer işlemlerle sırayla (iç içe girmeden) çalıştırır.
  ///
  /// YENİDEN GİRİLEMEZ: [body] içinden [_lineTransaction] ile sarılmış başka
  /// bir public metot çağrılmamalıdır (kilitlenir). İç yardımcılar
  /// ([_selectRow], [_releaseRow]) sarılmamıştır, serbestçe çağrılabilir.
  Future<T> _lineTransaction<T>(Future<T> Function() body) {
    final previous = _lineTail;
    final done = Completer<void>();
    _lineTail = done.future;
    return previous.then((_) => body()).whenComplete(done.complete);
  }

  /// Yönetim kartı üzerinden belirtilen satırı seçer.
  ///
  /// RS485 bus'ta birden fazla kart olabileceğinden her komut öncesinde
  /// hangi kartın dinleyeceği bu komutla belirlenir.
  ///
  /// Returns: true → seçim başarılı, false → yanıt yok veya hata.
  Future<bool> _selectRow(int managerAddress, int rowToSelect) async {
    if (rowToSelect != 0) {
      await _releaseOtherSelections(exceptManager: managerAddress);
    }

    final command = CommandBuilder.buildManagementCommand(addressIndex: managerAddress, row: rowToSelect);
    final responses = <String>[];

    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        final response = await _serialService.sendAndReceive(
          command,
          timeout: const Duration(milliseconds: 800), // 500 → 800
        );
        if (response != null && response.contains('ok')) {
          if (rowToSelect == 0) {
            _managersWithSelection.remove(managerAddress);
          } else {
            _managersWithSelection.add(managerAddress);
          }
          return true;
        }
        responses.add(response?.trim() ?? '(cevap yok)');
      } catch (e) {
        responses.add('hata: $e');
        debugPrint('⚠️ Satır seçme denemesi ${attempt + 1} başarısız: $e');
      }
      // Kart başka bir satırda (ör. sensör satırı 49/50) kalmışsa yeni seçimi
      // reddedebilir: seçimi bırakıp (00) tekrar dene (#178).
      if (rowToSelect != 0 && attempt == 0) await _releaseRow(managerAddress);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    MedLogger.warn(
      unit: LogUnit.cabin,
      swreq: 'SWREQ-CABIN-OP-003',
      message: 'Yönetim kartında satır seçilemedi',
      context: {
        'adres': ManagementCard(addressIndex: managerAddress).addressChar,
        'satir': rowToSelect,
        'cevaplar': responses,
      },
    );
    return false;
  }

  /// Kartın satır seçimini bırakır (00). Cevap beklenir ama sonucu önemsenmez —
  /// yalnızca sonraki seçimin önünü açmak için.
  Future<void> _releaseRow(int managerAddress) async {
    try {
      await _serialService.sendAndReceive(
        CommandBuilder.buildManagementCommand(addressIndex: managerAddress, row: 0),
        timeout: const Duration(milliseconds: 500),
      );
    } catch (_) {
      // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
    }
    _managersWithSelection.remove(managerAddress);
  }

  /// [exceptManager] dışındaki, satırı seçili kalmış kartların seçimini bırakır.
  Future<void> _releaseOtherSelections({required int exceptManager}) async {
    final others = _managersWithSelection.where((a) => a != exceptManager).toList();
    for (final address in others) {
      final released = await _selectRow(address, 0);
      if (!released) {
        // Cevap yoksa kart hatta olmayabilir; tekrar tekrar denememek için listeden çıkar.
        _managersWithSelection.remove(address);
        MedLogger.warn(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-CABIN-OP-003',
          message: 'Yönetim kartında satır seçimi bırakılamadı',
          context: {'adres': address, 'hedefAdres': exceptManager},
        );
      }
    }
  }

  /// Bağlantı açıldığında tüm adreslerde (a-p) seçimi bırakır. Önceki bir oturumdan
  /// (uygulama yeniden başlamış olabilir) seçili kalan kabin kartlarını temizler.
  /// Hatta olmayan adresler cevap vermez; protokoldeki azami cevap süresi (250 ms) kadar beklenir.
  Future<void> _releaseAllSelections() async {
    for (int address = 1; address <= 16; address++) {
      try {
        await _serialService.sendAndReceive(
          CommandBuilder.buildManagementCommand(addressIndex: address, row: 0),
          timeout: const Duration(milliseconds: 250),
        );
      } catch (_) {
        // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
      }
    }
  }

  /// Yönetim kartından akü voltajı okur (row 49).
  @override
  Future<double?> readBatteryVoltage({required ManagementCard manager}) => _lineTransaction(() async {
    final command = CommandBuilder.buildManagementCommand(
      addressIndex: manager.addressIndex,
      row: CommandBuilder.rowBatteryLevel,
    );

    try {
      await _releaseLeftoverSelection(manager.addressIndex);
      final response = await _serialService.sendAndReceive(command, timeout: const Duration(milliseconds: 1000));
      final volts = CabinSensorParser.parseBattery(response);
      _batteryReadCount++;
      if (volts == null) {
        MedLogger.warn(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-HW-SENSOR-001',
          message: 'Akü yanıtı çözülemedi',
          context: {'adres': manager.addressChar, 'cmd': command, 'response': response},
        );
      } else if (_batteryReadCount == 1 || _batteryReadCount % _batteryRawLogEvery == 0) {
        // Sahada yanlış akü yüzdesinin kaynağını görmek için ham yanıt.
        MedLogger.info(
          unit: LogUnit.cabin,
          swreq: 'SWREQ-HW-SENSOR-001',
          message: 'Akü ham okuma',
          context: {
            'adres': manager.addressChar,
            'response': response,
            'volt': volts,
            'yuzde': BatteryLevelConverter.toPercent(volts).toStringAsFixed(0),
          },
        );
      }
      return volts;
    } catch (e) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-HW-SENSOR-001',
        message: 'Akü voltajı okunamadı',
        context: {'error': e.toString()},
      );
      return null;
    } finally {
      // Sensör satırı (49) seçili kalmasın — kart sonraki satır seçimini reddedebiliyor (#178).
      await _releaseRow(manager.addressIndex);
    }
  });

  /// Yönetim kartından ısı/nem okur (row 50).
  ///
  /// Bu satır [_selectRow] KULLANMAZ — komutun kendisi veriyi döner ve
  /// yanıtta 'ok' bulunmaz, bu yüzden _selectRow burada çalışmaz.
  @override
  Future<({double temperature, double humidity})?> readTempHumidity({required ManagementCard manager}) =>
      _lineTransaction(() async {
        final command = CommandBuilder.buildManagementCommand(
          addressIndex: manager.addressIndex,
          row: CommandBuilder.rowTempHumidity,
        );

        try {
          await _releaseLeftoverSelection(manager.addressIndex);
          final response = await _serialService.sendAndReceive(command, timeout: const Duration(milliseconds: 1000));
          final result = CabinSensorParser.parseTempHumidity(response);
          if (result == null) {
            MedLogger.warn(
              unit: LogUnit.cabin,
              swreq: 'SWREQ-HW-SENSOR-001',
              message: 'Isı/nem yanıtı çözülemedi',
              context: {'adres': manager.addressChar, 'cmd': command, 'response': response},
            );
          }
          return result;
        } catch (e) {
          MedLogger.warn(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-HW-SENSOR-001',
            message: 'Isı/nem okunamadı',
            context: {'error': e.toString()},
          );
          return null;
        } finally {
          // Sensör satırı (50) seçili kalmasın (#178).
          await _releaseRow(manager.addressIndex);
        }
      });

  /// Sensör satırı seçilmeden önce, kartta başka bir satır (ör. mobil çekmece
  /// sonrası slave satırı 26) seçili kaldıysa bırakır. Seçili satır varken kart
  /// sensör satırını reddedebiliyor ya da yanıt o satırdaki karttan gelebiliyor.
  Future<void> _releaseLeftoverSelection(int managerAddress) async {
    if (_managersWithSelection.isEmpty) return;
    await _releaseOtherSelections(exceptManager: managerAddress);
    if (_managersWithSelection.contains(managerAddress)) await _releaseRow(managerAddress);
  }

  /// Isı, nem ve akü değerlerini periyodik yayınlar.
  ///
  /// Tek seri hat paylaşıldığı için iki sensör aynı döngüde sırayla okunur.
  /// Okuma başarısızsa ilgili alan null döner; stream kapanmaz.
  @override
  Stream<CabinSensorReading> streamCabinSensors({
    required ManagementCard manager,
    Duration? interval = _sensorInterval,
  }) async* {
    while (true) {
      final th = await readTempHumidity(manager: manager);
      await Future.delayed(const Duration(milliseconds: 200)); // hat nefes alsın
      final volts = await readBatteryVoltage(manager: manager);

      double? smoothed;
      if (volts != null) {
        _recentVolts.add(volts);
        if (_recentVolts.length > 5) _recentVolts.removeAt(0);
        smoothed = _recentVolts.reduce((a, b) => a + b) / _recentVolts.length;
      }

      yield CabinSensorReading(
        timestamp: DateTime.now(),
        temperature: th?.temperature,
        humidity: th?.humidity,
        batteryVolts: smoothed,
      );

      await Future.delayed(interval ?? _sensorInterval);
    }
  }

  @override
  Future<CubicLidStatus> getMasterCubicLidStatus({
    required ManagementCard manager,
    required int row,
    required int port,
    required int lidIndex,
  }) async {
    final command = CommandBuilder.buildCubicCommand(action: DeviceAction.status, port: port, row: lidIndex);

    try {
      final response = await sendRawCommand(manager: manager, targetRow: row, commandPayload: command);
      return _parseMasterCubicLidStatus(response, row: row, port: port, lidIndex: lidIndex);
    } catch (e) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CABIN-OP-003',
        message: 'Kübik kapak durum sorgusu exception',
        context: {'row': row, 'port': port, 'lidIndex': lidIndex, 'error': e.toString()},
      );
      return CubicLidStatus.unknown;
    }
  }

  @override
  Stream<CubicLidStatus> streamMasterCubicLidStatus({
    required ManagementCard manager,
    required int row,
    required int port,
    required int lidIndex,
  }) async* {
    const maxConsecutiveFailures = 6;
    int consecutiveFailures = 0;

    while (true) {
      final status = await getMasterCubicLidStatus(manager: manager, row: row, port: port, lidIndex: lidIndex);

      if (status == CubicLidStatus.unknown) {
        consecutiveFailures++;
        if (consecutiveFailures >= maxConsecutiveFailures) {
          MedLogger.warn(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-CABIN-OP-003',
            message: 'Kübik kapak durum sorgusu art arda $consecutiveFailures kez basarisiz - timeoutError',
            context: {'row': row, 'port': port, 'lidIndex': lidIndex},
          );
          yield CubicLidStatus.timeoutError;
          consecutiveFailures = 0;
        } else {
          yield CubicLidStatus.unknown;
        }
      } else {
        consecutiveFailures = 0;
        yield status;
      }

      await Future.delayed(DeviceConstants.statusPollingInterval);
    }
  }

  /// Mobil kabin (serum kartı) yanıt parser.
  ///
  /// h3 → açık (fullyOpen)
  /// h4 → kapatıldı (locked)
  /// h0 → kilitlendi (locked)
  DrawerPhysicalStatus _parseMobileDrawerStatus(String? response) {
    if (response == null) return DrawerPhysicalStatus.unknown;
    if (response.contains('h3')) return DrawerPhysicalStatus.fullyOpen;
    if (response.contains('h4')) return DrawerPhysicalStatus.locked;
    if (response.contains('h0')) return DrawerPhysicalStatus.locked;
    // Kilit açık, çekmece henüz çekilmedi. Kullanım: çekilmeden geri kilitlenme tespiti.
    if (response.contains('h1')) return DrawerPhysicalStatus.waitingPull;
    return DrawerPhysicalStatus.unknown;
  }

  /// Master kabin standart çekmece yanıt parser.
  DrawerPhysicalStatus _parseMasterDrawerStatus(String? response) {
    if (response == null) return DrawerPhysicalStatus.unknown;

    if (response.contains(DeviceConstants.rawFullyOpen) || response.contains(DeviceConstants.rawGeneralOpen)) {
      return DrawerPhysicalStatus.fullyOpen;
    }
    if (response.contains(DeviceConstants.rawLocked) ||
        response.contains(DeviceConstants.rawClosed) ||
        response.contains(DeviceConstants.rawGeneralClosed)) {
      return DrawerPhysicalStatus.locked;
    }
    if (response.contains(DeviceConstants.rawUnlockedWaiting)) {
      return DrawerPhysicalStatus.waitingPull;
    }
    if (response.contains(DeviceConstants.rawHalfOpen)) {
      return DrawerPhysicalStatus.halfOpen;
    }

    return DrawerPhysicalStatus.unknown;
  }

  /// Master kabin serum çekmece yanıt parser.
  ///
  /// h3 → açık (fullyOpen)
  /// h4 → kapatıldı (locked)
  /// h1 → çekilmeyi bekliyor (waitingPull)
  DrawerPhysicalStatus _parseMasterSerumStatus(String? response) {
    if (response == null) return DrawerPhysicalStatus.unknown;
    if (response.contains('h3')) return DrawerPhysicalStatus.fullyOpen;
    if (response.contains('h4')) return DrawerPhysicalStatus.locked;
    if (response.contains('h1')) return DrawerPhysicalStatus.waitingPull;
    if (response.contains(DeviceConstants.rawFullyOpen)) {
      return DrawerPhysicalStatus.fullyOpen;
    }
    if (response.contains(DeviceConstants.rawLocked)) {
      return DrawerPhysicalStatus.locked;
    }
    return DrawerPhysicalStatus.unknown;
  }

  /// Master kabin kübik kapak yanıt parser.
  ///
  /// ac → açık (open)
  /// kp → kapalı (closed)
  /// hz → slave kart yanıt vermedi (unknown, ayrıca loglanır)
  /// nc/no/null → unknown
  CubicLidStatus _parseMasterCubicLidStatus(
    String? response, {
    required int row,
    required int port,
    required int lidIndex,
  }) {
    if (response == null) return CubicLidStatus.unknown;
    if (response.contains(_rawCubicOpen)) return CubicLidStatus.open;
    if (response.contains(_rawCubicClosed)) return CubicLidStatus.closed;

    if (response.contains(_rawCubicSlaveTimeout)) {
      MedLogger.warn(
        unit: LogUnit.cabin,
        swreq: 'SWREQ-CABIN-OP-003',
        message: 'Kübik slave kart yanıt vermedi (hz)',
        context: {'row': row, 'port': port, 'lidIndex': lidIndex},
      );
    }
    return CubicLidStatus.unknown;
  }

  /// Kübik `O` komutu yanıtını değerlendirir. Başarılıysa null döner.
  ///
  /// Sıra önemli: `hz`/`ht` önce kontrol edilir, `ok` en son — hata kodu
  /// ile birlikte beklenmedik bir 'ok' parçası gelirse başarı sayılmasın.
  CubicLidFailure? _parseCubicOpenFailure(String? response) {
    if (response == null) return CubicLidFailure.noResponse;
    if (response.contains(_rawCubicDrawerNotOpen)) return CubicLidFailure.drawerNotOpen;
    if (response.contains(_rawCubicSlaveTimeout)) return CubicLidFailure.slaveNoResponse;
    if (response.contains(_rawCubicChecksumError) || response.contains(_rawCubicInvalidCommand)) {
      return CubicLidFailure.protocolError;
    }
    if (response.contains(DeviceConstants.responseOk)) return null;
    return CubicLidFailure.protocolError;
  }
}
