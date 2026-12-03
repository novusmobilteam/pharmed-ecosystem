// pharmed-client/lib/features/printer_settings/notifier/printer_settings_notifier.dart
//
// [SWREQ-PRN-050] [SWREQ-PRN-080]
// Ayarlar › Yazıcı: kiosk yazıcı bağlantısının seçilmesi, kaydedilmesi ve
// test fişi basılması.
//
// Test fişi formdaki (henüz kaydedilmemiş olabilir) ayarla basılır; böylece
// kurulumda doğru port bulunmadan ayar kaydedilmek zorunda kalınmaz.
//
// [SWREQ-PRN-032] Kolay kurulum: kayıtlı ayar yoksa bağlantı türü USB gelir ve
// tek USB yazıcı bağlıysa kendiliğinden seçilir — kullanıcı yalnızca test fişi
// basıp kaydeder. USB yazıcı sürücü/kuyruk gerektirmez ve yalnızca USB yazıcı
// sınıfı cihazlar listelendiği için kabin portuna yanlışlıkla bayt gitmez.
// Mock yazıcı etkinse test fişi de mock'a gider (PNG önizleme).
//
// Sınıf: Class B

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import 'package:pharmed_client/core/cache/app_settings_cache.dart';
import 'package:pharmed_client/core/hardware/printer/printer.dart';
import 'package:pharmed_client/core/providers/printer_providers.dart';

import '../receipts/printer_test_receipt.dart';
import 'printer_settings_state.dart';

final printerSettingsNotifierProvider =
    NotifierProvider.autoDispose<PrinterSettingsNotifier, PrinterSettingsState>(PrinterSettingsNotifier.new);

class PrinterSettingsNotifier extends AutoDisposeNotifier<PrinterSettingsState> {
  static const _unit = LogUnit.printer;

  bool _disposed = false;

  AppSettingsCache get _settings => ref.read(appSettingsCacheProvider);
  IReceiptPrinter get _printer => ref.read(receiptPrinterProvider);

  /// Mock yazıcı etkinse PNG'lerin kaydedildiği klasör; gerçek yazıcıda null.
  String? get mockOutputDirectory => switch (_printer) {
    final MockReceiptPrinter m => m.outputDirectory,
    _ => null,
  };

  @override
  PrinterSettingsState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(_load);
    return const PrinterSettingsState();
  }

  void _emit(PrinterSettingsState next) {
    if (!_disposed) state = next;
  }

  /// Kabinin RS485 hattının portu — yazıcı listesinde gösterilmez; yanlışlıkla
  /// seçilirse ESC/POS baytları kabin kartlarına gider.
  String? _cabinPort;

  List<String> _printerPorts() {
    final cabin = _cabinPort?.trim().toUpperCase();
    return [
      for (final p in SerialPrinterTransport.availablePorts())
        if (p.trim().toUpperCase() != cabin) p,
    ];
  }

  /// Bağlı USB yazıcıların kimlikleri (aynı kimlik bir kez).
  static List<String> _usbPrinterKeys() => {for (final d in UsbPrinterTransport.discover()) d.key}.toList();

  /// Tek USB yazıcı bağlıysa onun kimliği; yoksa ya da birden fazlaysa null
  /// (birden fazlaysa kullanıcı seçer).
  static String? _singleUsb(List<String> usb) => usb.length == 1 ? usb.single : null;

  Future<void> _load() async {
    final saved = await _settings.getPrinterConfig();
    _cabinPort = await _settings.getComPort();
    final ports = _printerPorts();
    final printers = WindowsSpoolerPrinterTransport.installedPrinters();
    final usb = _usbPrinterKeys();
    final type = saved?.connectionType ?? PrinterConnectionType.usb;
    final autoSelected = saved == null ? _singleUsb(usb) : null;
    if (autoSelected != null) {
      MedLogger.info(
        unit: _unit,
        swreq: 'SWREQ-PRN-032',
        message: 'USB yazıcı bulundu, otomatik seçildi',
        context: {'target': autoSelected},
      );
    }
    _emit(
      PrinterSettingsState(
        isLoading: false,
        saved: saved,
        connectionType: type,
        target: saved?.target ?? autoSelected,
        baudRate: saved?.baudRate ?? PrinterConfig.defaultBaudRate,
        serialPorts: _withSelected(ports, saved?.connectionType == PrinterConnectionType.serial ? saved?.target : null),
        windowsPrinters: _withSelected(
          printers,
          saved?.connectionType == PrinterConnectionType.windowsSpooler ? saved?.target : null,
        ),
        usbPrinters: _withSelected(usb, saved?.connectionType == PrinterConnectionType.usb ? saved?.target : null),
        // Kayıtlı ayar USB dışındaysa gelişmiş bölüm açık gelir.
        showAdvanced: type != PrinterConnectionType.usb,
      ),
    );
  }

  /// Kayıtlı hedef şu an listede yoksa (cihaz çıkarılmış) yine de seçili görünsün.
  static List<String> _withSelected(List<String> options, String? selected) {
    if (selected == null || options.contains(selected)) return options;
    return [selected, ...options];
  }

  // ── Form ────────────────────────────────────────────────────

  void setConnectionType(PrinterConnectionType type) {
    if (type == state.connectionType) return;
    final saved = state.saved;
    // Kayıtlı türe geri dönülürse kayıtlı hedef geri gelir; USB'ye geçilirse
    // tek bağlı yazıcı kendiliğinden seçilir.
    final target = saved?.connectionType == type
        ? saved!.target
        : (type == PrinterConnectionType.usb ? _singleUsb(state.usbPrinters) : null);
    _emit(
      state.copyWith(
        connectionType: type,
        target: target,
        clearTarget: target == null,
        clearFeedback: true,
      ),
    );
  }

  void setShowAdvanced(bool show) {
    // Gelişmiş bölüm yalnızca USB seçiliyken kapatılabilir; aksi halde seçili
    // bağlantı türü görünmez olurdu.
    if (!show && state.connectionType != PrinterConnectionType.usb) return;
    _emit(state.copyWith(showAdvanced: show));
  }

  void setTarget(String? target) => _emit(state.copyWith(target: target, clearTarget: target == null, clearFeedback: true));

  void setBaudRate(int baudRate) => _emit(state.copyWith(baudRate: baudRate, clearFeedback: true));

  void refreshTargets() {
    final usb = _withSelected(
      _usbPrinterKeys(),
      state.connectionType == PrinterConnectionType.usb ? state.target : null,
    );
    // Yazıcı sonradan takıldıysa: USB seçili ve hedef boşsa tek yazıcı seçilir.
    final autoSelected = state.connectionType == PrinterConnectionType.usb && state.target == null
        ? _singleUsb(usb)
        : null;
    _emit(
      state.copyWith(
        usbPrinters: usb,
        target: autoSelected,
        serialPorts: _withSelected(
          _printerPorts(),
          state.connectionType == PrinterConnectionType.serial ? state.target : null,
        ),
        windowsPrinters: _withSelected(
          WindowsSpoolerPrinterTransport.installedPrinters(),
          state.connectionType == PrinterConnectionType.windowsSpooler ? state.target : null,
        ),
      ),
    );
  }

  // ── Kaydet / kaldır ─────────────────────────────────────────

  Future<void> save() async {
    final draft = state.draft;
    if (draft == null || state.isBusy) return;
    _emit(state.copyWith(isSaving: true, clearFeedback: true));
    await _settings.savePrinterConfig(draft);
    MedLogger.info(
      unit: _unit,
      swreq: 'SWREQ-PRN-050',
      message: 'Yazıcı ayarı kaydedildi',
      context: {'previous': state.saved?.toString(), 'current': draft.toString()},
    );
    _emit(
      state.copyWith(
        isSaving: false,
        saved: draft,
        feedback: const PrinterSettingsFeedback(PrinterSettingsFeedbackKind.saved),
      ),
    );
  }

  Future<void> remove() async {
    if (state.saved == null || state.isBusy) return;
    _emit(state.copyWith(isSaving: true, clearFeedback: true));
    await _settings.clearPrinterConfig();
    MedLogger.info(
      unit: _unit,
      swreq: 'SWREQ-PRN-050',
      message: 'Yazıcı ayarı kaldırıldı',
      context: {'previous': state.saved?.toString()},
    );
    _emit(
      state.copyWith(
        isSaving: false,
        clearSaved: true,
        clearTarget: true,
        feedback: const PrinterSettingsFeedback(PrinterSettingsFeedbackKind.removed),
      ),
    );
  }

  // ── Test fişi ───────────────────────────────────────────────

  Future<void> printTest() async {
    final draft = state.draft;
    if (draft == null || state.isBusy) return;
    _emit(state.copyWith(isPrinting: true, clearFeedback: true));

    final printer = _printer is MockReceiptPrinter
        ? _printer
        : EscPosReceiptPrinter(loadConfig: () async => draft);
    final result = await printer.printReceipt(buildPrinterTestReceipt(draft));

    _emit(
      state.copyWith(
        isPrinting: false,
        feedback: result.when(
          ok: (_) => const PrinterSettingsFeedback(PrinterSettingsFeedbackKind.testSucceeded),
          error: (e) => PrinterSettingsFeedback(
            PrinterSettingsFeedbackKind.testFailed,
            failure: printerFailureReasonOf(e),
          ),
        ),
      ),
    );
  }
}
