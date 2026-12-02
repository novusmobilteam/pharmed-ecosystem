// [SWREQ-CAM-060] [IEC 62304 §5.5]
// Hikvision IP kamera kurulumu (ISAPI + SADP). Kabin Dizayn → Kamera formu bu
// servisle teknisyeni SADP aracına / kamera web arayüzüne göndermeden:
//   • ağdaki kameraları bulur,
//   • fabrika ayarındaki kamerayı etkinleştirir (yönetici şifresi),
//   • yalnızca canlı izleme yetkili kayıt hesabını açar / şifresini yeniler,
//   • gerekirse kameranın IP adresini değiştirir.
// Şifreler loglanmaz; yalnızca işlem adımı ve kamera durum kodları loglanır.
// Sınıf: Class B

import 'dart:io';
import 'dart:isolate';

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show LogUnit, MedLogger;

import 'hikvision_activation_crypto.dart';
import 'isapi_http_client.dart';
import 'isapi_subnet_scan.dart';
import 'sadp_discovery.dart';

class HikvisionCameraSetupService implements ICameraSetupService {
  HikvisionCameraSetupService({
    IsapiHttpClient? http,
    SadpDiscovery? discovery,
    IsapiSubnetScan? subnetScan,
    Future<HikvisionActivationCrypto> Function()? cryptoFactory,
    Future<bool> Function(String ip, int port)? addressInUse,
    this.pollInterval = const Duration(seconds: 3),
  }) : _http = http ?? IsapiHttpClient(),
       _discovery = discovery ?? SadpDiscovery(),
       _subnetScan = subnetScan ?? IsapiSubnetScan(),
       _addressInUse = addressInUse ?? _isInUse,
       _cryptoFactory = cryptoFactory ?? (() => Isolate.run(HikvisionActivationCrypto.generate));

  static const _unit = LogUnit.camera;
  static const _swreq = 'SWREQ-CAM-060';

  final IsapiHttpClient _http;
  final SadpDiscovery _discovery;
  final IsapiSubnetScan _subnetScan;
  final Future<HikvisionActivationCrypto> Function() _cryptoFactory;

  /// Yeni IP'de cevap veren bir cihaz var mı (test için değiştirilebilir).
  final Future<bool> Function(String ip, int port) _addressInUse;

  /// IP değişikliğinden sonra yeni adresi yoklama aralığı.
  final Duration pollInterval;

  /// Önce SADP; hiç cevap gelmezse (güvenlik duvarı / çoklu yayın engeli)
  /// aynı alt ağda HTTP ile yedek arama. [SWREQ-CAM-064] [SWREQ-CAM-065]
  @override
  Future<Result<List<DiscoveredCamera>>> discover({Duration timeout = const Duration(seconds: 3)}) async {
    final sadp = await _discovery.discover(timeout: timeout);
    final found = sadp.data ?? const <DiscoveredCamera>[];
    if (found.isNotEmpty) return sadp;
    final scanned = await _subnetScan.scan();
    if (scanned.isNotEmpty) return Result.ok(scanned);
    return sadp; // boş liste ya da SADP hatası (port açılamadı)
  }

  // ── Etkinleştirme ───────────────────────────────────────────────────────

  @override
  Future<Result<CameraActivationState>> activationState(CameraEndpoint endpoint) => _guard(endpoint, () async {
    final r = await _http.get(endpoint, '/SDK/activateStatus');
    // Etkinleştirme kavramı olmayan eski firmware: doğrudan kullanılabilir.
    if (r.statusCode == HttpStatus.notFound) return const Result.ok(CameraActivationState.activated);
    final value = IsapiXml.text(r.body, 'Activated')?.toLowerCase();
    if (!r.isSuccess || value == null) return _fail(CameraSetupFailureReason.notSupported, 'activateStatus okunamadı', r);
    return Result.ok(value == 'false' ? CameraActivationState.notActivated : CameraActivationState.activated);
  });

  @override
  Future<Result<void>> activate(CameraEndpoint endpoint, String adminPassword) => _guard(endpoint, () async {
    final state = await activationState(endpoint);
    final AppException? stateError = state.when(ok: (_) => null, error: (e) => e);
    if (stateError != null) return Result.error(stateError);
    if (state.data == CameraActivationState.activated) {
      return _fail(CameraSetupFailureReason.alreadyActivated, 'Kamera zaten etkin');
    }

    final crypto = await _cryptoFactory();
    final challenge = await _http.post(
      endpoint,
      '/ISAPI/Security/challenge',
      '<?xml version="1.0" encoding="UTF-8"?><PublicKey><key>${crypto.publicKeyPayload}</key></PublicKey>',
    );
    final key = IsapiXml.text(challenge.body, 'key');
    if (!challenge.isSuccess || key == null) {
      return _fail(CameraSetupFailureReason.unexpected, 'Challenge alınamadı', challenge);
    }

    final String payload;
    try {
      payload = HikvisionActivationCrypto.encryptPassword(crypto.decryptChallenge(key), adminPassword);
    } on Object catch (e) {
      return _fail(CameraSetupFailureReason.unexpected, 'Challenge çözülemedi: $e');
    }

    final r = await _http.put(
      endpoint,
      '/ISAPI/System/activate',
      '<?xml version="1.0" encoding="UTF-8"?><ActivateInfo><password>$payload</password></ActivateInfo>',
    );
    if (!r.isSuccess) {
      final sub = (r.subStatusCode ?? '').toLowerCase();
      final weak = sub.contains('password') || sub.contains('risk') || sub.contains('weak');
      return _fail(
        weak ? CameraSetupFailureReason.passwordRejected : CameraSetupFailureReason.unexpected,
        'Etkinleştirme reddedildi',
        r,
      );
    }
    MedLogger.info(unit: _unit, swreq: _swreq, message: 'Kamera etkinleştirildi', context: {'host': '$endpoint'});
    return const Result.ok(null);
  });

  // ── Kayıt hesabı ────────────────────────────────────────────────────────

  @override
  Future<Result<CameraRecordingAccountResult>> ensureRecordingAccount(
    CameraEndpoint endpoint,
    CameraCredentials admin, {
    required String username,
    required String password,
  }) => _guard(endpoint, () async {
    final list = await _http.get(endpoint, '/ISAPI/Security/users', auth: admin);
    final denied = _authFailure(list);
    if (denied != null) return Result.error(denied);
    if (!list.isSuccess) return _fail(CameraSetupFailureReason.unexpected, 'Kullanıcı listesi okunamadı', list);

    final users = [
      for (final block in IsapiXml.blocks(list.body, 'User'))
        (id: IsapiXml.text(block, 'id'), name: IsapiXml.text(block, 'userName')),
    ];
    final matches = users.where((u) => u.name?.toLowerCase() == username.toLowerCase() && u.id != null);
    final existing = matches.isEmpty ? null : matches.first;

    String body({String? id, bool withLoginPassword = true}) =>
        '<?xml version="1.0" encoding="UTF-8"?><User>'
        '${id == null ? '' : '<id>$id</id>'}'
        '<userName>${IsapiXml.escape(username)}</userName>'
        '<password>${IsapiXml.escape(password)}</password>'
        '<userLevel>Viewer</userLevel>'
        '${withLoginPassword ? '<loginPassword>${IsapiXml.escape(admin.password)}</loginPassword>' : ''}'
        '</User>';

    // Firmware sürümleri arasında gövde farkı var: yeni sürümler işlemi
    // onaylamak için yönetici şifresini (loginPassword) ister, bazı eski
    // sürümler bu alanı ya da id'siz POST'u reddeder. Sırayla denenir.
    final IsapiResponse result;
    final CameraRecordingAccountResult outcome;
    if (existing != null) {
      final path = '/ISAPI/Security/users/${existing.id}';
      result = await _firstAccepted([
        () => _http.put(endpoint, path, body(id: existing.id), auth: admin),
        () => _http.put(endpoint, path, body(id: existing.id, withLoginPassword: false), auth: admin),
      ]);
      outcome = CameraRecordingAccountResult.updated;
    } else {
      final ids = users.map((u) => int.tryParse(u.id ?? '')).whereType<int>();
      final nextId = '${(ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b)) + 1}';
      result = await _firstAccepted([
        () => _http.post(endpoint, '/ISAPI/Security/users', body(), auth: admin),
        () => _http.post(endpoint, '/ISAPI/Security/users', body(id: nextId), auth: admin),
        () => _http.post(endpoint, '/ISAPI/Security/users', body(withLoginPassword: false), auth: admin),
      ]);
      outcome = CameraRecordingAccountResult.created;
    }

    final failure = _authFailure(result);
    if (failure != null) return Result.error(failure);
    if (!result.isSuccess) {
      final sub = (result.subStatusCode ?? '').toLowerCase();
      return _fail(
        sub.contains('password') || sub.contains('risk')
            ? CameraSetupFailureReason.passwordRejected
            : CameraSetupFailureReason.unexpected,
        'Kayıt hesabı hazırlanamadı',
        result,
      );
    }
    MedLogger.info(
      unit: _unit,
      swreq: _swreq,
      message: 'Kamera kayıt hesabı hazır',
      context: {'host': '$endpoint', 'username': username, 'result': outcome.name},
    );
    return Result.ok(outcome);
  });

  /// 400 (gövde biçimi) dönen denemeden sonrakine geçer; başka her cevapta durur.
  Future<IsapiResponse> _firstAccepted(List<Future<IsapiResponse> Function()> attempts) async {
    late IsapiResponse last;
    for (final attempt in attempts) {
      last = await attempt();
      if (last.statusCode != HttpStatus.badRequest) return last;
    }
    return last;
  }

  // ── IP adresi ───────────────────────────────────────────────────────────

  @override
  Future<Result<void>> changeIpAddress(
    CameraEndpoint endpoint,
    CameraCredentials admin,
    String newIp, {
    Duration timeout = const Duration(minutes: 2),
  }) => _guard(endpoint, () async {
    if (newIp.trim() == endpoint.host.trim()) return const Result.ok(null);
    if (await _addressInUse(newIp, endpoint.httpPort)) {
      return _fail(CameraSetupFailureReason.ipAddressInUse, '$newIp kullanımda');
    }

    const path = '/ISAPI/System/Network/interfaces/1/ipAddress';
    final current = await _http.get(endpoint, path, auth: admin);
    final denied = _authFailure(current);
    if (denied != null) return Result.error(denied);
    if (!current.isSuccess) return _fail(CameraSetupFailureReason.unexpected, 'IP ayarı okunamadı', current);

    final updated = replaceIpAddress(current.body, newIp);
    if (updated == null) return _fail(CameraSetupFailureReason.unexpected, 'IP ayarı çözümlenemedi', current);

    final r = await _http.put(endpoint, path, updated, auth: admin);
    final putDenied = _authFailure(r);
    if (putDenied != null) return Result.error(putDenied);
    if (!r.isSuccess) return _fail(CameraSetupFailureReason.unexpected, 'IP değiştirilemedi', r);

    final rebootRequired =
        (r.statusString ?? '').toLowerCase().contains('reboot') || (r.subStatusCode ?? '').toLowerCase().contains('reboot');
    if (rebootRequired) {
      try {
        await _http.put(endpoint, '/ISAPI/System/reboot', '', auth: admin);
      } on IsapiUnreachable {
        // Kamera yeniden başlarken bağlantıyı kesebilir; beklenen.
      }
    }
    MedLogger.info(
      unit: _unit,
      swreq: _swreq,
      message: 'Kamera IP adresi değiştirildi, yeni adres bekleniyor',
      context: {'from': endpoint.host, 'to': newIp, 'reboot': rebootRequired},
    );

    final target = CameraEndpoint(newIp, httpPort: endpoint.httpPort);
    final deadline = DateTime.now().add(timeout);
    // Yeniden başlatmada eski adres bir süre daha cevap verebilir; ilk
    // yoklamadan önce kısa bir bekleme.
    await Future<void>.delayed(pollInterval);
    while (DateTime.now().isBefore(deadline)) {
      try {
        final s = await _http.get(target, '/SDK/activateStatus');
        if (s.statusCode > 0) return const Result.ok(null);
      } on IsapiUnreachable {
        // henüz gelmedi
      }
      await Future<void>.delayed(pollInterval);
    }
    return _fail(CameraSetupFailureReason.ipChangeTimeout, 'Kamera yeni adreste cevap vermedi');
  });

  /// IPAddress XML'inde üst düzey `<ipAddress>` değerini [newIp] yapar ve
  /// adreslemeyi statiğe çevirir. Ağ geçidi / DNS altındaki `<ipAddress>`
  /// öğelerine dokunmaz. Biçim tanınmazsa null.
  static String? replaceIpAddress(String xml, String newIp) {
    final gateway = xml.indexOf(RegExp('<(?:\\w+:)?DefaultGateway'));
    final scope = gateway < 0 ? xml : xml.substring(0, gateway);
    final ip = RegExp('(<(?:\\w+:)?ipAddress>)[^<]*(</(?:\\w+:)?ipAddress>)').firstMatch(scope);
    if (ip == null) return null;
    var out = xml.replaceRange(ip.start, ip.end, '${ip.group(1)}$newIp${ip.group(2)}');
    out = out.replaceFirstMapped(
      RegExp('(<(?:\\w+:)?addressingType>)[^<]*(</(?:\\w+:)?addressingType>)'),
      (m) => '${m.group(1)}static${m.group(2)}',
    );
    return out;
  }

  static Future<bool> _isInUse(String ip, int port) async {
    for (final p in {port, 80, 554}) {
      try {
        final s = await Socket.connect(ip, p, timeout: const Duration(milliseconds: 800));
        s.destroy();
        return true;
      } on Object {
        // bu portta cevap yok
      }
    }
    return false;
  }

  // ── Ortak ───────────────────────────────────────────────────────────────

  /// 401 → yanlış şifre ya da kilit, 403 → yetki yok.
  CameraSetupException? _authFailure(IsapiResponse r) {
    if (r.statusCode == HttpStatus.unauthorized) {
      final text = '${r.subStatusCode ?? ''} ${r.body}'.toLowerCase();
      final locked = text.contains('lock');
      return _exception(
        locked ? CameraSetupFailureReason.accountLocked : CameraSetupFailureReason.authenticationFailed,
        locked ? 'Kamera girişleri kilitli' : 'Kullanıcı adı / şifre kabul edilmedi',
        r,
      );
    }
    if (r.statusCode == HttpStatus.forbidden) {
      return _exception(CameraSetupFailureReason.userManagementDenied, 'Hesabın yetkisi yok', r);
    }
    return null;
  }

  Future<Result<T>> _guard<T>(CameraEndpoint endpoint, Future<Result<T>> Function() body) async {
    try {
      return await body();
    } on IsapiUnreachable catch (e) {
      return _fail(CameraSetupFailureReason.unreachable, 'Kameraya ulaşılamadı ($endpoint)', null, e.cause);
    }
  }

  Result<T> _fail<T>(CameraSetupFailureReason reason, String message, [IsapiResponse? r, Object? cause]) =>
      Result.error(_exception(reason, message, r, cause));

  CameraSetupException _exception(
    CameraSetupFailureReason reason,
    String message, [
    IsapiResponse? r,
    Object? cause,
  ]) {
    MedLogger.warn(
      unit: _unit,
      swreq: _swreq,
      message: '$message [${reason.name}]',
      context: {'statusCode': ?r?.statusCode, 'subStatus': ?r?.subStatusCode, 'cause': ?cause?.toString()},
    );
    return CameraSetupException(
      message: message,
      reason: reason,
      statusCode: r?.statusCode,
      subStatus: r?.subStatusCode,
      cause: cause,
    );
  }
}
