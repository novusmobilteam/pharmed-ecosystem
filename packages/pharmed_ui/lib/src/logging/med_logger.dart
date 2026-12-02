// lib/core/logging/med_logger.dart
//
// [SWREQ-CORE-LOG-001]
// IEC 62304 §9.2 uyumlu loglama sistemi.
//
// Her log kaydı şunları içerir:
//   - timestamp   : ISO 8601
//   - level       : INFO | WARN | ERROR
//   - unit        : SW-UNIT-DS, SW-UNIT-RE, SW-UNIT-DO, SW-UNIT-UI
//   - swreq       : SWREQ-DS-001 gibi gereksinim referansı
//   - message     : açıklama
//   - context     : ek veri (cabinId, count, vb.)
//   - error       : exception (opsiyonel)
//
// Production'da LAN log sunucusuna gönderilir.
// Mock/Dev'de debugPrint kullanılır.

import 'dart:convert';
import 'dart:math';

import 'log_privacy.dart';

import 'package:flutter/foundation.dart';

// ─────────────────────────────────────────────────────────────────
// Log seviyeleri
// ─────────────────────────────────────────────────────────────────

enum LogLevel {
  /// Yalnızca konsol (verbose) ve bellekteki "önceki adımlar" — dosyaya ve
  /// uzak hedefe yazılmaz. Başarılı okuma istekleri, ekran verisi yükleme vb.
  debug,
  info,
  warn,
  error;

  String get tag => switch (this) {
    LogLevel.debug => 'DEBUG',
    LogLevel.info => 'INFO ',
    LogLevel.warn => 'WARN ',
    LogLevel.error => 'ERROR',
  };
}

// ─────────────────────────────────────────────────────────────────
// LogUnit — yazılım birimi adları (#343)
// ─────────────────────────────────────────────────────────────────

/// Log kayıtlarının `unit` alanı için tek kaynak. Panelde filtre ve sorun
/// gruplaması bu değere göre yapılır; serbest metin (sınıf adı vb.) yazılmaz.
/// Yeni bir birim gerekiyorsa buraya eklenir.
abstract final class LogUnit {
  // Altyapı
  static const app = 'SW-UNIT-APP';
  static const ui = 'SW-UNIT-UI';
  static const log = 'SW-UNIT-LOG';
  static const net = 'SW-UNIT-NET';
  static const data = 'SW-UNIT-DATA';
  static const domain = 'SW-UNIT-DOMAIN';
  static const auth = 'SW-UNIT-AUTH';
  static const setup = 'SW-UNIT-SETUP';

  // Donanım
  static const serial = 'SW-UNIT-SER';
  static const cabin = 'SW-UNIT-CABIN';
  static const cabinDesign = 'SW-UNIT-CABIN-DESIGN';
  static const cabinScan = 'SW-UNIT-SCAN';
  static const sensor = 'SW-UNIT-SENSOR';
  static const rfid = 'SW-UNIT-RFID';
  static const trayLock = 'SW-UNIT-TRAY';
  static const camera = 'SW-UNIT-CAM';
  static const fingerprint = 'SW-UNIT-FP';
  static const printer = 'SW-UNIT-PRN';
  static const qrScan = 'SW-UNIT-QR';

  // Kabin işlemleri ve ekranlar
  static const dashboard = 'SW-UNIT-DASHBOARD';
  static const assignment = 'SW-UNIT-ASSIGNMENT';
  static const refill = 'SW-UNIT-REFILL';
  static const census = 'SW-UNIT-CENSUS';
  static const unload = 'SW-UNIT-UNLOAD';
  static const intake = 'SW-UNIT-INTAKE';
  static const refund = 'SW-UNIT-REFUND';
  static const waste = 'SW-UNIT-WASTE';
}

// ─────────────────────────────────────────────────────────────────
// LogEntry — tek bir log kaydı
// ─────────────────────────────────────────────────────────────────

class LogEntry {
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.unit,
    required this.swreq,
    required this.message,
    this.context,
    this.error,
    this.stackTrace,
    this.session,
    this.breadcrumbs,
    this.flowId,
  });

  final DateTime timestamp;
  final LogLevel level;
  final String unit;
  final String swreq;
  final String message;
  final Map<String, dynamic>? context;
  final Object? error;
  final StackTrace? stackTrace;

  /// Kaydın anındaki oturum bağlamı (kullanıcı, istasyon, servis, ekran).
  /// Bkz. [MedLogger.setSessionValue].
  final Map<String, Object?>? session;

  /// WARN/ERROR kayıtlarında, kayıttan hemen önceki (dosyaya yazılmamış)
  /// debug adımları — "hatadan önce ne oldu". Bkz. [MedLogger.breadcrumbCapacity].
  final List<String>? breadcrumbs;

  /// Kaydın ait olduğu işlem akışı (bkz. [MedLogger.beginFlow]). Bir kabin
  /// işlemi boyunca yazılan bütün kayıtlarda — ağ istekleri, donanım
  /// komutları, kamera — aynıdır. Log gönderiminde `correlationId` olur.
  final String? flowId;

  /// Hata metni, kişisel veri maskelenmiş (#345). Exception mesajları backend'den
  /// gelen metni (ör. hasta bilgisi) taşıyabilir.
  String? get errorText => error == null ? null : LogPrivacy.scrubText(error.toString());

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'level': level.tag.trim(),
    'unit': unit,
    'swreq': swreq,
    'message': message,
    if (context != null) 'context': context,
    if (error != null) 'error': errorText,
    if (session != null && session!.isNotEmpty) 'session': session,
    if (stackTrace != null) 'stackTrace': stackTrace.toString(),
    if (breadcrumbs != null && breadcrumbs!.isNotEmpty) 'breadcrumbs': breadcrumbs,
    if (flowId != null) 'flowId': flowId,
  };

  /// "Önceki adımlar" listesindeki tek satır: saat + mesaj + kısa bağlam.
  String toBreadcrumbLine() {
    final t = timestamp;
    String two(int v) => v.toString().padLeft(2, '0');
    final time = '${two(t.hour)}:${two(t.minute)}:${two(t.second)}.${t.millisecond.toString().padLeft(3, '0')}';
    if (context == null || context!.isEmpty) return '$time $message';
    final ctx = _json(context);
    return '$time $message ${ctx.length > 300 ? '${ctx.substring(0, 300)}…' : ctx}';
  }

  /// Dosyaya yazılan satır: tek satır başlık + (varsa) girintili stack trace.
  /// Context/session JSON olarak yazılır — Map.toString() tırnakları yuttuğu
  /// için değerler (ör. servis yanıt gövdesi) okunamaz hale geliyordu.
  String toLogLine() {
    final b = StringBuffer()
      ..write(timestamp.toIso8601String())
      ..write(' ${level.tag} [$unit][$swreq] $message');
    if (flowId != null) b.write(' | flow=$flowId');
    if (context != null && context!.isNotEmpty) b.write(' | ctx=${_json(context)}');
    if (session != null && session!.isNotEmpty) b.write(' | session=${_json(session)}');
    if (error != null) b.write(' | error=$errorText');
    if (stackTrace != null) {
      for (final line in stackTrace.toString().trimRight().split('\n').take(40)) {
        b.write('\n    $line');
      }
    }
    if (breadcrumbs != null && breadcrumbs!.isNotEmpty) {
      b.write('\n    önceki adımlar (${breadcrumbs!.length}):');
      for (final line in breadcrumbs!) {
        b.write('\n      · $line');
      }
    }
    return b.toString();
  }

  static String _json(Object? value) {
    try {
      return jsonEncode(value, toEncodable: (o) => o.toString());
    } catch (_) {
      return value.toString();
    }
  }

  @override
  String toString() {
    final ctx = context != null ? ' | $context' : '';
    final err = error != null ? ' | ERROR: $error' : '';
    return '[${timestamp.toIso8601String()}]'
        '[${level.tag}]'
        '[$unit]'
        '[$swreq] '
        '$message'
        '$ctx'
        '$err';
  }
}

// ─────────────────────────────────────────────────────────────────
// MedLogger
// ─────────────────────────────────────────────────────────────────

abstract final class MedLogger {
  // Son N kaydı bellekte tut (dashboard'a göndermek için)
  static final List<LogEntry> _buffer = [];
  static const int _bufferMaxSize = 200;

  // Remote sink — production'da LAN log sunucusuna gönderir
  static LogSink? _remoteSink;

  // Ek hedefler (ör. cihazdaki günlük log dosyası — FileLogSink).
  static final List<LogSink> _sinks = [];

  // Her kayda eklenen oturum bağlamı.
  static final Map<String, Object?> _session = {};

  /// Bellekte tutulan son debug adımı sayısı. WARN/ERROR kayıtlarına
  /// "önceki adımlar" olarak eklenir (bkz. [breadcrumbWindow]).
  static const int breadcrumbCapacity = 100;

  /// WARN/ERROR kaydına eklenen "önceki adımlar"ın zaman penceresi. Süren bir
  /// işlem akışı varsa pencere akışın başına kadar uzar — işlemin bütün adımları
  /// eklenir. Tampon eklendikten sonra BOŞALTILMAZ: art arda gelen ikinci hata
  /// da bağlamıyla yazılır (#343; eskiden ilk WARN tamponu boşaltıyordu).
  static const Duration breadcrumbWindow = Duration(seconds: 60);
  static final List<LogEntry> _breadcrumbs = [];

  /// Aynı [dedupeKey] ile gelen kayıtlar bu süre içinde tekrar yazılmaz.
  static const Duration dedupeWindow = Duration(minutes: 5);
  static final Map<String, ({DateTime since, int suppressed})> _dedupe = {};

  // FlavorConfig yerine dışarıdan configure edilir
  static bool _verboseLogging = false;

  static void configure({bool verboseLogging = false, LogSink? remoteSink}) {
    _verboseLogging = verboseLogging;
    if (remoteSink != null) _remoteSink = remoteSink;
  }

  static void setRemoteSink(LogSink sink) {
    _remoteSink = sink;
  }

  /// Ek log hedefi ekler (ör. dosya). Aynı sink iki kez eklenmez.
  static void addSink(LogSink sink) {
    if (!_sinks.contains(sink)) _sinks.add(sink);
  }

  // ── Oturum bağlamı ──────────────────────────────────────────
  // [SWREQ-CORE-LOG-003] Bir işlemin kim tarafından, hangi istasyon/servis ve
  // ekranda yapıldığı her kayıtta görünsün diye. Kişisel veri (hasta bilgisi)
  // buraya KONMAZ — yalnızca operatör ve cihaz bağlamı.

  /// [value] null ise anahtar kaldırılır.
  static void setSessionValue(String key, Object? value) {
    if (value == null) {
      _session.remove(key);
    } else {
      _session[key] = value;
    }
  }

  static void clearSession() => _session.clear();

  static Map<String, Object?> get session => Map.unmodifiable(_session);

  // ── İşlem akışı (flow) ─────────────────────────────────────
  // [SWREQ-CORE-LOG-005] (#343) Bir kabin işlemini (ör. alım) oluşturan bütün
  // kayıtları — N API isteği, M seri komut, RFID olayları, kamera kaydı —
  // tek bir kimlikle bağlar. Kimlik:
  //   • bu süreçteki her kayda [LogEntry.flowId] olarak eklenir,
  //   • log gönderiminde `correlationId` alanına yazılır (panelde aranabilir),
  //   • HTTP isteklerinde `X-Flow-Id` başlığıyla sunucuya gider,
  //   • kısa hali ([shortRef]) hata mesajlarında kullanıcıya gösterilir.
  //
  // Kioskta aynı anda tek bir kabin işlemi yürür (gezinme kilitli), bu yüzden
  // akış global tutulur. İşlem sırasında arka planda yazılan kayıtlar (sensör
  // yoklaması vb.) da akışın kimliğini taşır; bu bilinçlidir — işlemle aynı
  // anda olan her şey teşhiste görülmek istenir.

  static String? _flowId;
  static String? _flowName;
  static DateTime? _flowStartedAt;
  static String? _lastFlowId;
  static DateTime? _lastFlowEndedAt;

  /// Biten bir akışın kimliği bu süre boyunca [recentFlowId]'den dönmeye
  /// devam eder — işlem bittikten hemen sonra gösterilen hata da referans taşısın.
  static const Duration recentFlowWindow = Duration(minutes: 2);

  static final Random _random = Random.secure();

  /// Süren işlem akışının kimliği (yoksa null).
  static String? get currentFlowId => _flowId;

  /// Süren işlem akışının adı (yoksa null).
  static String? get currentFlowName => _flowName;

  /// Süren akış; yoksa [recentFlowWindow] içinde biten son akış.
  static String? get recentFlowId {
    if (_flowId != null) return _flowId;
    final endedAt = _lastFlowEndedAt;
    if (_lastFlowId != null && endedAt != null && DateTime.now().difference(endedAt) < recentFlowWindow) {
      return _lastFlowId;
    }
    return null;
  }

  /// Kullanıcıya gösterilen kısa referans: kimliğin ilk 8 hex karakteri, büyük harf.
  /// Panelde bu referansla arama yapılabilir.
  static String shortRef(String flowId) {
    final hex = flowId.replaceAll('-', '');
    return (hex.length > 8 ? hex.substring(0, 8) : hex).toUpperCase();
  }

  /// Rastgele kimlik. [hexLength] 32 ise UUID v4 biçiminde (8-4-4-4-12),
  /// değilse o uzunlukta düz hex döner.
  static String newId({int hexLength = 32}) {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final h = bytes.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    if (hexLength != 32) return h.substring(0, hexLength.clamp(1, 32));
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  /// Yeni bir işlem akışı başlatır ve kimliğini döner. Süren bir akış varsa
  /// önce `superseded` sonucuyla kapatılır.
  static String beginFlow(String name, {Map<String, dynamic>? context}) {
    if (_flowId != null) endFlow('superseded');
    final id = newId();
    _flowId = id;
    _flowName = name;
    _flowStartedAt = DateTime.now();
    setSessionValue('flow', name);
    _log(LogLevel.info, LogUnit.log, 'SWREQ-CORE-LOG-005', 'İşlem başladı: $name', {
      'event': 'flow.begin',
      'flow': name,
      'ref': shortRef(id),
      ...?context,
    });
    return id;
  }

  /// Süren akışı kapatır. [result]: `completed`, `stoppedByUser`,
  /// `abortedAfterError`, `screenClosed`… Akış yoksa bir şey yapmaz.
  static void endFlow(String result, {Map<String, dynamic>? context}) {
    final id = _flowId;
    if (id == null) return;
    final startedAt = _flowStartedAt;
    _log(LogLevel.info, LogUnit.log, 'SWREQ-CORE-LOG-005', 'İşlem bitti: $_flowName', {
      'event': 'flow.end',
      'flow': _flowName,
      'result': result,
      if (startedAt != null) 'sureMs': DateTime.now().difference(startedAt).inMilliseconds,
      ...?context,
    });
    _lastFlowId = id;
    _lastFlowEndedAt = DateTime.now();
    _flowId = null;
    _flowName = null;
    _flowStartedAt = null;
    setSessionValue('flow', null);
  }

  // ── Ek bağlam (attachment) ─────────────────────────────────
  // [SWREQ-CORE-LOG-006] (#344) Belirli birimlerin WARN/ERROR kayıtlarına
  // otomatik eklenen bağlam. Örn. donanım hatalarına son seri port/RFID
  // çerçeveleri (`hw`). Normal akışta hiçbir şey yazılmaz; yalnızca hata anında
  // sağlayıcı çağrılır.

  static final Map<String, ({Set<String> units, Object? Function() provide})> _attachments = {};

  /// [units]'ten birinin WARN/ERROR kaydına, context'te [key] yoksa [provide]
  /// sonucu eklenir. Sağlayıcı null ya da boş liste dönerse eklenmez.
  /// Aynı [key] ile tekrar çağrılırsa öncekinin yerini alır.
  static void registerAttachment(String key, {required Set<String> units, required Object? Function() provide}) {
    _attachments[key] = (units: units, provide: provide);
  }

  static void unregisterAttachment(String key) => _attachments.remove(key);

  static Map<String, dynamic>? _withAttachments(String unit, Map<String, dynamic>? context) {
    if (_attachments.isEmpty) return context;
    Map<String, dynamic>? result = context;
    for (final MapEntry(:key, :value) in _attachments.entries) {
      if (!value.units.contains(unit) || (context?.containsKey(key) ?? false)) continue;
      try {
        final data = value.provide();
        if (data == null || (data is Iterable && data.isEmpty)) continue;
        result = {...?result, key: data};
      } catch (_) {
        // Ek bağlam hiçbir zaman loglamayı durdurmamalı.
      }
    }
    return result;
  }

  // ── Public API ──────────────────────────────────────────────

  // [event]: sabit, dil bağımsız olay kodu (ör. `serial.queue_timeout`,
  // `cabin.drawer.close_timeout`). Context'e `event` olarak yazılır; WARN/ERROR
  // kayıtlarında log gönderiminde `errorType` yoksa onun yerine kullanılır, böylece
  // panelde mesaj metni değişse de aynı sorun aynı grupta kalır (#343).
  // Biçim: küçük harf, noktayla ayrılmış alan → olay. Kademeli olarak eklenir.

  /// Kalıcı loga yazılmaz — bkz. [LogLevel.debug].
  static void debug({
    required String unit,
    required String swreq,
    required String message,
    Map<String, dynamic>? context,
    String? event,
  }) {
    _log(LogLevel.debug, unit, swreq, message, _withEvent(context, event));
  }

  static void info({
    required String unit,
    required String swreq,
    required String message,
    Map<String, dynamic>? context,
    String? event,
  }) {
    _log(LogLevel.info, unit, swreq, message, _withEvent(context, event));
  }

  /// [dedupeKey]: rutin, tekrarlayabilen hatalar (ör. ağ kopukken periyodik
  /// istekler) için. Aynı anahtar [dedupeWindow] içinde tekrar yazılmaz;
  /// pencere dolduktan sonraki ilk kayıtta bastırılan sayı belirtilir.
  static void warn({
    required String unit,
    required String swreq,
    required String message,
    Map<String, dynamic>? context,
    String? dedupeKey,
    String? event,
  }) {
    _log(LogLevel.warn, unit, swreq, message, _withEvent(context, event), dedupeKey: dedupeKey);
  }

  static void error({
    required String unit,
    required String swreq,
    required String message,
    Map<String, dynamic>? context,
    Object? error,
    StackTrace? stackTrace,
    String? dedupeKey,
    String? event,
  }) {
    _log(
      LogLevel.error,
      unit,
      swreq,
      message,
      _withEvent(context, event),
      error: error,
      stackTrace: stackTrace,
      dedupeKey: dedupeKey,
    );
  }

  static Map<String, dynamic>? _withEvent(Map<String, dynamic>? context, String? event) =>
      event == null ? context : {'event': event, ...?context};

  /// [SWREQ-CORE-LOG-004] Bir işlem servise GİTMEDEN client kuralına
  /// takıldığında çağrılır. [rule] sabit, aranabilir bir koddur
  /// (ör. `INTAKE_WITNESS_REQUIRED`); [context] kararı veren değerleri taşır.
  static void ruleRejected({
    required String unit,
    required String swreq,
    required String rule,
    String? message,
    Map<String, dynamic>? context,
  }) {
    _log(LogLevel.warn, unit, swreq, 'Kural reddi: $rule${message != null ? ' — $message' : ''}', {
      'rule': rule,
      ...?context,
    });
  }

  // ── Buffer erişimi (dashboard / health endpoint için) ────────

  static List<LogEntry> get recentLogs => List.unmodifiable(_buffer);

  static List<LogEntry> logsForUnit(String unit) => _buffer.where((e) => e.unit == unit).toList();

  static List<LogEntry> get errors => _buffer.where((e) => e.level == LogLevel.error).toList();

  static void clearBuffer() => _buffer.clear();

  /// Henüz kalıcı loga yazılmamış debug adımları.
  static List<LogEntry> get pendingBreadcrumbs => List.unmodifiable(_breadcrumbs);

  // ── İç implementasyon ───────────────────────────────────────

  static void _log(
    LogLevel level,
    String unit,
    String swreq,
    String message,
    Map<String, dynamic>? context, {
    Object? error,
    StackTrace? stackTrace,
    String? dedupeKey,
  }) {
    final now = DateTime.now();

    // [SWREQ-CORE-LOG-007] Kişisel veri hiçbir kayda — debug adımları dahil —
    // açık metin girmez (#345): context'teki kişisel alanlar ve metinlerdeki
    // TC kimlik no / e-posta maskelenir.
    if (context != null) context = LogPrivacy.scrubMap(context);
    message = LogPrivacy.scrubText(message);

    // Debug: konsol (verbose) + bellek. Kalıcı hedeflere gitmez.
    if (level == LogLevel.debug) {
      final entry = LogEntry(
        timestamp: now,
        level: level,
        unit: unit,
        swreq: swreq,
        message: message,
        context: context,
        flowId: _flowId,
      );
      _breadcrumbs.add(entry);
      if (_breadcrumbs.length > breadcrumbCapacity) _breadcrumbs.removeAt(0);
      _addToBuffer(entry);
      if (_verboseLogging) debugPrint(entry.toString());
      return;
    }

    // Tekrarlayan rutin hata bastırma.
    if (dedupeKey != null) {
      final state = _dedupe[dedupeKey];
      if (state != null && now.difference(state.since) < dedupeWindow) {
        _dedupe[dedupeKey] = (since: state.since, suppressed: state.suppressed + 1);
        return;
      }
      _dedupe[dedupeKey] = (since: now, suppressed: 0);
      if (state != null && state.suppressed > 0) {
        context = {...?context, 'suppressedRepeats': state.suppressed};
      }
    }

    if (level.index >= LogLevel.warn.index) context = _withAttachments(unit, context);

    // WARN/ERROR: penceredeki debug adımları "önceki adımlar" olarak eklenir.
    List<String>? breadcrumbs;
    if (level.index >= LogLevel.warn.index && _breadcrumbs.isNotEmpty) {
      final windowStart = now.subtract(breadcrumbWindow);
      final flowStart = _flowStartedAt;
      final since = flowStart != null && flowStart.isBefore(windowStart) ? flowStart : windowStart;
      final lines = [
        for (final b in _breadcrumbs)
          if (!b.timestamp.isBefore(since)) b.toBreadcrumbLine(),
      ];
      if (lines.isNotEmpty) breadcrumbs = lines;
    }

    final entry = LogEntry(
      timestamp: now,
      level: level,
      unit: unit,
      swreq: swreq,
      message: message,
      context: context,
      error: error,
      stackTrace: stackTrace,
      session: _session.isEmpty ? null : Map.of(_session),
      breadcrumbs: breadcrumbs,
      flowId: _flowId,
    );

    _addToBuffer(entry);

    // Console (mock/dev'de)
    if (_verboseLogging || level == LogLevel.error) {
      debugPrint(entry.toString());
    }

    // Remote sink (prod'da LAN log sunucusu) ve ek hedefler.
    // Bir sink'in hatası loglamayı (ve uygulamayı) durdurmamalı.
    for (final sink in [?_remoteSink, ..._sinks]) {
      try {
        sink.write(entry);
      } catch (_) {
        // Bilinçli: Log altyapısının kendi hatası loglanamaz (döngü); en iyi çaba.
      }
    }
  }

  static void _addToBuffer(LogEntry entry) {
    _buffer.add(entry);
    if (_buffer.length > _bufferMaxSize) {
      _buffer.removeAt(0);
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// LogSink — remote log hedefi için interface
// ─────────────────────────────────────────────────────────────────

abstract interface class LogSink {
  void write(LogEntry entry);
}

// ─────────────────────────────────────────────────────────────────
// LanLogSink — LAN sunucusuna HTTP ile log gönderir
// Production'da MedLogger.setRemoteSink(LanLogSink()) ile inject edilir
// ─────────────────────────────────────────────────────────────────

class LanLogSink implements LogSink {
  LanLogSink({required this.endpoint});

  /// Örn: "http://192.168.1.100/api/logs"
  final String endpoint;

  // Gönderim başarısız olursa buffer'da tutulur, sonra tekrar denenir
  final List<LogEntry> _pending = [];

  @override
  void write(LogEntry entry) {
    // Fire-and-forget — log gönderimi uygulamayı bloklamamalı
    _send(entry);
  }

  Future<void> _send(LogEntry entry) async {
    // HTTP POST implementasyonu buraya
    // Dio veya http paketi kullanılabilir
    // Başarısız olursa _pending'e ekle, sonraki başarılı logda flush et
    _pending.add(entry);
  }
}
