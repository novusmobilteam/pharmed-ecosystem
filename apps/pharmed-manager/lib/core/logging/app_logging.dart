// [SWREQ-CORE-LOG-002] [SWREQ-CORE-LOG-003] [SWREQ-NET-007] [IEC 62304 §9.2]
// Manager açılışında loglamayı kurar (#352) — client ile aynı altyapı:
//   - MedLogger çıktısı günlük dosyalara (pharmed-manager-YYYY-MM-DD.log, 14 gün)
//     yazılır; klasör client ile ortak (pharmedLogDirectory).
//   - Yakalanmamış Flutter/async hataları loglanır.
//   - INFO+ kayıtlar backend'e gönderilmek üzere kuyruğa yazılır
//     (application=manager, kuyruk <veri kökü>/log-outbox-manager). Gönderici
//     oturum açılınca çalışır (bkz. LogShippingProviders).
//
// Sınıf: Class B

import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:pharmed_data/pharmed_data.dart' show pharmedDataRoot, pharmedLogDirectory;
import 'package:pharmed_ui/pharmed_ui.dart';

import '../flavor/app_flavor.dart';

const _unit = LogUnit.app;
const _swreq = 'SWREQ-CORE-LOG-003';

/// `FlavorConfig.initialize` sonrasında, `runApp`'ten önce çağrılır.
Future<void> initManagerLogging({required bool verbose}) async {
  MedLogger.configure(verboseLogging: verbose);

  final dir = Directory(pharmedLogDirectory());
  try {
    MedLogger.addSink(await FileLogSink.open(directory: dir, filePrefix: 'pharmed-manager'));
  } catch (e) {
    // Dosyaya yazılamıyorsa uygulama yine açılmalı — konsola düşer.
    debugPrint('Log klasörü açılamadı (${dir.path}): $e');
  }

  final shipping = LogShipping.init(
    config: LogShippingConfig.fromEnvironment(application: 'manager'),
    dataRoot: pharmedDataRoot(),
    flavor: FlavorConfig.instance.flavor.name,
  );

  final previousFlutterHandler = FlutterError.onError;
  FlutterError.onError = (details) {
    MedLogger.error(
      unit: _unit,
      swreq: _swreq,
      message: 'Yakalanmamış Flutter hatası',
      context: {'library': ?details.library, 'context': ?details.context?.toString()},
      error: details.exception,
      stackTrace: details.stack,
    );
    previousFlutterHandler?.call(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    MedLogger.error(unit: _unit, swreq: _swreq, message: 'Yakalanmamış asenkron hata', error: error, stackTrace: stack);
    return true;
  };

  MedLogger.info(
    unit: _unit,
    swreq: _swreq,
    message: 'Manager başlatıldı',
    context: {
      'flavor': FlavorConfig.instance.flavor.name,
      'os': Platform.operatingSystemVersion,
      'host': Platform.localHostname,
      'logDir': dir.path,
      'logUpload': shipping != null,
      if (shipping != null) 'deviceId': shipping.device.deviceId,
      if (shipping != null) 'appRunId': shipping.appRunId,
      if (shipping != null) 'appVersion': shipping.config.appVersion,
    },
  );
}
