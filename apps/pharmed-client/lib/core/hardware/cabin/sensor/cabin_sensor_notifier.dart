// [SWREQ-HW-SENSOR-001] [IEC 62304 §5.5]
// Kabin sensör polling'ini ve eşik konfigürasyonunu yönetir.
//
// Kabin işlemi (çekmece açma/status polling) sırasında seri hat yoğun
// kullanıldığından, işlem süresince polling duraklatılır.
// [pause]/[resume] nested-safe sayaç ile çalışır — birden fazla işlem
// aynı anda duraklatabilir.
//
// Okunan her değer CabinSensorLogger'a iletilir; loglama bu notifier'ın
// yaşam döngüsünden bağımsızdır.
// Sınıf: Class B

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/cache/app_settings_cache.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../providers/providers.dart';
import 'cabin_sensor_logger.dart';
import 'cabin_sensor_state.dart';

final cabinSensorProvider = NotifierProvider<CabinSensorNotifier, CabinSensorState>(CabinSensorNotifier.new);

/// Sparkline'da tutulacak nokta sayısı.
const _historyLength = 40;

class CabinSensorNotifier extends Notifier<CabinSensorState> {
  StreamSubscription<CabinSensorReading>? _sub;
  int _pauseCount = 0;

  StreamCabinSensorsUseCase get _streamSensors => ref.read(streamCabinSensorsUseCaseProvider);
  CabinSensorLogger get _logger => ref.read(cabinSensorLoggerProvider);
  AppSettingsCache get _settings => ref.read(appSettingsCacheProvider);

  @override
  CabinSensorState build() {
    ref.onDispose(() => _sub?.cancel());
    unawaited(_init());
    return const CabinSensorState();
  }

  Future<void> _init() async {
    // Kurulum tamamlanmadıysa ne kabin var ne eşik — donanıma hiç dokunma.
    if (!await _settings.isSetupComplete()) {
      return;
    }

    // Eşikler ve stream paralel — biri diğerini bekletmesin.
    await Future.wait([_loadThresholds(), _start()]);
  }

  // ------------------------------------------------------------------- eşik

  Future<void> _loadThresholds() async {
    final cabinId = await _settings.getCurrentCabinId();
    if (cabinId == null) return;

    final result = await ref.read(getCabinThresholdsUseCaseProvider)(cabinId: cabinId);

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(thresholds: value);
      case Error():
    }
  }

  /// Kabin değiştiğinde (debug/setup) eşikleri yeniden çeker.
  Future<void> refreshThresholds() => _loadThresholds();

  Future<void> _start() async {
    if (_pauseCount > 0) return;

    await _sub?.cancel();
    // await sırasında pause() gelmiş olabilir — duraklatılmışken stream açma.
    if (_pauseCount > 0) return;

    try {
      _sub = _streamSensors().listen(
        _onReading,
        onError: (Object e) => MedLogger.warn(
          unit: LogUnit.sensor,
          swreq: 'SWREQ-HW-SENSOR-001',
          message: 'Sensör stream hatası',
          context: {'error': e.toString()},
        ),
      );
    } on CabinConnectionException {
      MedLogger.warn(
        unit: LogUnit.sensor,
        swreq: 'SWREQ-HW-SENSOR-001',
        message: 'Yönetim kartı yok — sensör stream başlatılamadı',
      );
    }
  }

  void _onReading(CabinSensorReading reading) {
    state = state.copyWith(
      reading: reading,
      tempHistory: _push(state.tempHistory, reading.temperature),
      humidityHistory: _push(state.humidityHistory, reading.humidity),
    );

    _logger.record(reading);
  }

  /// Null okuma geçmişe girmez — sparkline'da yalancı sıfır oluşturur.
  List<double> _push(List<double> buf, double? value) {
    if (value == null) return buf;

    final next = [...buf, value];
    return next.length > _historyLength ? next.sublist(next.length - _historyLength) : next;
  }

  // ------------------------------------------------------------ pause/resume

  /// Sensör polling'ini duraklatır (nested-safe).
  /// Kabin işlemi başlarken çağrılır.
  void pause() {
    _pauseCount++;
    if (_pauseCount == 1) {
      _sub?.cancel();
      _sub = null;
      state = state.copyWith(isPaused: true);

      MedLogger.info(unit: LogUnit.sensor, swreq: 'SWREQ-HW-SENSOR-001', message: 'Sensör polling duraklatıldı');
    }
  }

  /// Duraklatmayı kaldırır. Sayaç sıfırlanınca polling yeniden başlar.
  void resume() {
    if (_pauseCount == 0) return;

    _pauseCount--;
    if (_pauseCount == 0) {
      state = state.copyWith(isPaused: false);
      unawaited(_start());

      MedLogger.info(unit: LogUnit.sensor, swreq: 'SWREQ-HW-SENSOR-001', message: 'Sensör polling devam ediyor');
    }
  }
}
