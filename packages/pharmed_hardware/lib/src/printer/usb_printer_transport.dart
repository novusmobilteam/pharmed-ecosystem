// pharmed_hardware/lib/src/printer/usb_printer_transport.dart
//
// [SWREQ-PRN-032] [IEC 62304 §5.5]
// USB yazıcı sınıfı cihaza (EM5820 / POS-58 USB) doğrudan ESC/POS gönderimi.
//
// Windows, USB yazıcı sınıfı cihazlar için dahili `usbprint.sys` sürücüsünü
// kendiliğinden kurar ("USB Yazdırma Desteği"). Bu katman cihazı SetupAPI ile
// GUID_DEVINTERFACE_USBPRINT arayüzü üzerinden bulur ve CreateFile/WriteFile ile
// yazar. Üretici sürücüsü (POS-58), Windows yazıcı kuyruğu ya da port (USB001 /
// LPT1) seçimi gerekmez.
//
// Yazıcı, port adıyla değil USB kimliğiyle (VID/PID) tanımlanır; başka bir USB
// girişine takılınca ayar bozulmaz. Aynı kimlikte birden fazla cihaz varsa
// (kiosk başına tek yazıcı beklenir) ilki kullanılır.
//
// Gönderim bloklayan bir çağrıdır ve doğrudan gönderimde yazma baskı hızında
// ilerler; bu yüzden ayrı isolate'te çalışır, UI donmaz. Cihaz her iş için açılıp
// kapatılır.
//
// Sınıf: Class B

import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:win32/win32.dart';

import 'printer_transport.dart';

/// GUID_DEVINTERFACE_USBPRINT — usbprint.sys'in yayınladığı yazıcı arayüzü.
const _usbPrintInterfaceGuid = '{28D78FAD-5A12-11D1-AE5B-0000F803A8C2}';

final _vidPidPattern = RegExp(r'vid_([0-9a-f]{4})&pid_([0-9a-f]{4})', caseSensitive: false);

/// Sistemde bulunan bir USB yazıcı.
final class UsbPrinterDevice {
  const UsbPrinterDevice({required this.devicePath, this.vendorId, this.productId});

  /// Arayüz yolundan (ör. `\\?\usb#vid_28e9&pid_0289#usb0001#{28d78fad-...}`)
  /// VID/PID çıkarılır.
  factory UsbPrinterDevice.fromDevicePath(String devicePath) {
    final match = _vidPidPattern.firstMatch(devicePath);
    return UsbPrinterDevice(
      devicePath: devicePath,
      vendorId: match == null ? null : int.parse(match.group(1)!, radix: 16),
      productId: match == null ? null : int.parse(match.group(2)!, radix: 16),
    );
  }

  /// CreateFile ile açılan arayüz yolu.
  final String devicePath;
  final int? vendorId;
  final int? productId;

  /// Ayarda saklanan kalıcı kimlik: `VID_28E9&PID_0289`. VID/PID okunamazsa yolun kendisi.
  String get key {
    final vid = vendorId;
    final pid = productId;
    return vid == null || pid == null ? devicePath : idKey(vid, pid);
  }

  static String idKey(int vendorId, int productId) => 'VID_${_hex4(vendorId)}&PID_${_hex4(productId)}';

  /// Kayıtlı hedef (kimlik ya da yol) bu cihazı mı gösteriyor?
  bool matches(String target) {
    final t = target.trim().toUpperCase();
    return t == key.toUpperCase() || t == devicePath.toUpperCase();
  }

  /// Ekranda ve fişte gösterilecek kısa kimlik: `28E9:0289`.
  static String describe(String target) {
    final match = _vidPidPattern.firstMatch(target);
    if (match == null) return target;
    return '${match.group(1)!.toUpperCase()}:${match.group(2)!.toUpperCase()}';
  }

  static String _hex4(int v) => v.toRadixString(16).toUpperCase().padLeft(4, '0');

  @override
  String toString() => 'UsbPrinterDevice($key, $devicePath)';
}

class UsbPrinterTransport implements IPrinterTransport {
  const UsbPrinterTransport({required this.target});

  /// Kayıtlı USB kimliği ([UsbPrinterDevice.key]) ya da arayüz yolu.
  final String target;

  /// Bağlı USB yazıcılar (ayar ekranı için). Windows dışında ve hata durumunda boş.
  static List<UsbPrinterDevice> discover() {
    if (!Platform.isWindows) return const [];
    try {
      return _enumerateUsbPrinters();
    } catch (_) {
      // Bilinçli: Listeleme yalnızca seçenek üretir; hata "yazıcı bulunamadı" olarak görünür.
      return const [];
    }
  }

  @override
  Future<void> send(Uint8List data, {required String jobName}) async {
    if (!Platform.isWindows) {
      throw const PrinterException(
        message: 'USB yazıcı bağlantısı yalnızca Windows\'ta kullanılabilir',
        reason: PrinterFailureReason.connectionFailed,
      );
    }
    final device = discover().where((d) => d.matches(target)).firstOrNull;
    if (device == null) {
      throw PrinterException(
        message: 'USB yazıcı bulunamadı: ${UsbPrinterDevice.describe(target)} (kablo ve güç takılı mı?)',
        reason: PrinterFailureReason.connectionFailed,
      );
    }
    final path = device.devicePath;
    final failure = await Isolate.run(() => _usbSend(path, data));
    if (failure != null) {
      throw PrinterException(
        message: failure.message,
        reason: PrinterFailureReason.values.firstWhere(
          (r) => r.name == failure.reason,
          orElse: () => PrinterFailureReason.unexpected,
        ),
      );
    }
  }
}

List<UsbPrinterDevice> _enumerateUsbPrinters() => using((arena) {
  final guid = arena<GUID>()..ref.setGUID(_usbPrintInterfaceGuid);
  final deviceInfoSet = SetupDiGetClassDevs(guid, nullptr, NULL, DIGCF_PRESENT | DIGCF_DEVICEINTERFACE);
  if (deviceInfoSet == INVALID_HANDLE_VALUE) return const <UsbPrinterDevice>[];

  try {
    final devices = <UsbPrinterDevice>[];
    final interfaceData = arena<SP_DEVICE_INTERFACE_DATA>()..ref.cbSize = sizeOf<SP_DEVICE_INTERFACE_DATA>();
    final requiredSize = arena<Uint32>();

    for (var index = 0; SetupDiEnumDeviceInterfaces(deviceInfoSet, nullptr, guid, index, interfaceData) != 0; index++) {
      // İlk çağrı gereken tampon boyutunu verir (ERROR_INSUFFICIENT_BUFFER ile döner).
      requiredSize.value = 0;
      SetupDiGetDeviceInterfaceDetail(deviceInfoSet, interfaceData, nullptr, 0, requiredSize, nullptr);
      final size = requiredSize.value;
      if (size == 0) continue;

      final buffer = arena<Uint8>(size);
      final detail = buffer.cast<SP_DEVICE_INTERFACE_DETAIL_DATA_>()
        // cbSize yapının sabit kısmıdır (x64: 8), tamponun boyutu değil.
        ..ref.cbSize = sizeOf<SP_DEVICE_INTERFACE_DETAIL_DATA_>();
      if (SetupDiGetDeviceInterfaceDetail(deviceInfoSet, interfaceData, detail, size, nullptr, nullptr) == 0) {
        continue;
      }
      // DevicePath, cbSize'tan (DWORD) hemen sonra başlayan NUL sonlu UTF-16 dizgedir.
      final path = Pointer<Utf16>.fromAddress(buffer.address + sizeOf<Uint32>()).toDartString();
      if (path.isNotEmpty) devices.add(UsbPrinterDevice.fromDevicePath(path));
    }
    return devices;
  } finally {
    SetupDiDestroyDeviceInfoList(deviceInfoSet);
  }
});

/// Isolate içinde çalışır. Başarıda null döner.
({String reason, String message})? _usbSend(String devicePath, Uint8List data) {
  return using((arena) {
    final handle = CreateFile(
      devicePath.toNativeUtf16(allocator: arena),
      GENERIC_WRITE,
      FILE_SHARE_READ | FILE_SHARE_WRITE,
      nullptr,
      OPEN_EXISTING,
      FILE_ATTRIBUTE_NORMAL,
      NULL,
    );
    if (handle == INVALID_HANDLE_VALUE) {
      final error = GetLastError();
      final hint = switch (error) {
        ERROR_FILE_NOT_FOUND || ERROR_PATH_NOT_FOUND => 'yazıcı çıkarılmış olabilir',
        ERROR_SHARING_VIOLATION || ERROR_ACCESS_DENIED =>
          'yazıcı başka bir uygulama tarafından kullanılıyor; Windows kuyruğunda bekleyen iş olabilir',
        _ => 'Win32 hata $error',
      };
      return (
        reason: PrinterFailureReason.connectionFailed.name,
        message: 'USB yazıcı açılamadı ($hint)',
      );
    }

    try {
      // Küçük parçalar: yazıcı tamponu dolunca WriteFile baskı ilerledikçe devam eder.
      const chunkSize = 4096;
      final buffer = arena<Uint8>(chunkSize);
      final written = arena<Uint32>();
      for (var offset = 0; offset < data.length; offset += chunkSize) {
        final end = (offset + chunkSize) < data.length ? offset + chunkSize : data.length;
        final length = end - offset;
        buffer.asTypedList(length).setRange(0, length, data, offset);
        written.value = 0;
        if (WriteFile(handle, buffer, length, written, nullptr) == 0 || written.value != length) {
          return (
            reason: PrinterFailureReason.writeFailed.name,
            message:
                'USB yazıcıya veri gönderilemedi (${offset + written.value}/${data.length} bayt, Win32 hata ${GetLastError()})',
          );
        }
      }
      return null;
    } finally {
      CloseHandle(handle);
    }
  });
}
