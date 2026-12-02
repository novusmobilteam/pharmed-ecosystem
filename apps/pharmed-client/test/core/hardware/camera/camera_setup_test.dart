// ignore_for_file: implementation_imports
// [SWTEST-CAM-060..069] Hikvision kamera kurulumu — cihaz gerektirmeyen testler.
// Etkinleştirme şifrelemesi, sahada kullanılan Python betikleriyle (pycryptodome)
// üretilmiş test vektörleriyle doğrulanır; uçtan uca akış yerel bir HTTP
// sunucusunda çalışan sahte kamerayla (activateStatus, challenge, activate,
// Digest yetkili kullanıcı yönetimi, IP değişikliği) denenir.

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_hardware/src/camera/camera.dart';
import 'package:pointycastle/export.dart';

// Python (pycryptodome) ile üretildi: RSA-1024 anahtar, kameranın döndüreceği
// challenge ve referans betiğin şifreli parola çıktısı.
const _n = 'ec6a92a49c17466988ef9c6cbc67f24fac811e7ac4abb1618ca85e4bacda29d77c5f0ea4f31bd53103e0a2427fc7d52b370be86a6c1bcd96cd25f562176708ac03f70758cba4bf217788e3749d54e04ce233315d1550a63498bab8f39b786f57aa680fc3125f4aca730f512ccdb21315b033283a8b654adf627feae097892b51';
const _d = 'b9250d0a94a335a558742dd08a0bed9bafc0be99ee83773aa9e9014fca625ffa3d9043ebb1e7ce21c0a39eeeed1b1639edb609a1ae6067b4fd9c087b75505f5cb592aba312fd9ebc373a6761812ad43d5775bc23c7e4cbce512441af6a3cc0e1199e47cc74fd33af6bcbf96c8dc692598a529ac53ca49efc5cfe5bd1e75bbf1';
const _p = 'ef1e3be8ba682ef7ec44c15bfdc619c8cd49e73d66a1539da1f99a89957eabf0b8cd6ffe5b7b143501d6760bc8b5ddb84b47c5b5d53396e7c6eb01e6f7b3e309';
const _q = 'fd1b81ceaf5ec06faa1413977e46d29b16646eed52fbeb2a2487d7e81414a481f740dfd6ed26d934f04703fcc57186119d484123d9664c275a2a9f976d20b009';
const _publicKeyPayload = 'ZWM2YTkyYTQ5YzE3NDY2OTg4ZWY5YzZjYmM2N2YyNGZhYzgxMWU3YWM0YWJiMTYxOGNhODVlNGJhY2RhMjlkNzdjNWYwZWE0ZjMxYmQ1MzEwM2UwYTI0MjdmYzdkNTJiMzcwYmU4NmE2YzFiY2Q5NmNkMjVmNTYyMTc2NzA4YWMwM2Y3MDc1OGNiYTRiZjIxNzc4OGUzNzQ5ZDU0ZTA0Y2UyMzMzMTVkMTU1MGE2MzQ5OGJhYjhmMzliNzg2ZjU3YWE2ODBmYzMxMjVmNGFjYTczMGY1MTJjY2RiMjEzMTViMDMzMjgzYThiNjU0YWRmNjI3ZmVhZTA5Nzg5MmI1MQ==';
const _challenge = 'NTdhMjIyNWVjYzRkYzRjNzQ5NmQzMjA2MTYzMDMxN2ExMjRmNzYxNjA1NGU3N2Q4ZGQ3YzVmMjg2MmM2MzFmNDY0ZWI1MmU4YTBiNTBiMGZmMDY4NzIzNjk5OWVkZjk3NTVjZTdlOTYxYTg2ZjliMGZmYmJlNzM4ZjIyODM1Y2VmYWI5NjNlOWZhNGFmMzA0ZDc4OWE0MDQ4NTI2ZmM0MDAzZDMyMWI0MGYxZDliMmU2OWIzYmUwMzQzMDk2YjA1OGI2M2MzNjAzY2RmMDgxYTY1ZWY4NzlhNTZhNTY0NmIwMDkwY2M0NWJmNjY3MGM5YzVjNmMyMDM0MzU4Njk0OQ==';
const _randomKeyText = '3f9a1c0be47d2265a8c1d0e97b4f6a21';
const _encrypted1 = 'YTFiMzQ5Mjk4N2ZkYmM3ZWEzZWZmMDNlMDQ5YmIyMWQ5MzllN2YwZDA0OTIzYTU5MDM1MjRiYWUxNGMwM2Y3MA=='; // Pharmed2026
const _encrypted2 = 'YTFiMzQ5Mjk4N2ZkYmM3ZWEzZWZmMDNlMDQ5YmIyMWQwZGUzM2I2ZDk4ZjgxZDBmMDgyZWE1ZDQ0YjcwZWFiZA=='; // Ab1!Ab1!Ab1!Ab1!

HikvisionActivationCrypto _fixedCrypto() {
  BigInt h(String s) => BigInt.parse(s, radix: 16);
  return HikvisionActivationCrypto(RSAPrivateKey(h(_n), h(_d), h(_p), h(_q)), h(_n));
}

CameraSetupFailureReason? _reasonOf<T>(Result<T> r) =>
    r.when(ok: (_) => null, error: (e) => e is CameraSetupException ? e.reason : null);

void main() {
  group('HikvisionActivationCrypto', () {
    test('açık anahtar referans betikle aynı biçimde gönderilir', () {
      expect(_fixedCrypto().publicKeyPayload, _publicKeyPayload);
    });

    test('kameranın challenge cevabı çözülür', () {
      expect(_fixedCrypto().decryptChallenge(_challenge), _randomKeyText);
    });

    test('şifre referans betikle bayt bayt aynı şifrelenir', () {
      expect(HikvisionActivationCrypto.encryptPassword(_randomKeyText, 'Pharmed2026'), _encrypted1);
      expect(HikvisionActivationCrypto.encryptPassword(_randomKeyText, 'Ab1!Ab1!Ab1!Ab1!'), _encrypted2);
    });

    test('16 karakterden uzun şifre reddedilir', () {
      expect(
        () => HikvisionActivationCrypto.encryptPassword(_randomKeyText, 'A' * 17),
        throwsArgumentError,
      );
    });

    test('üretilen anahtarla challenge döngüsü kapanır', () {
      final crypto = HikvisionActivationCrypto.generate();
      final modulus = BigInt.parse(ascii.decode(base64.decode(crypto.publicKeyPayload)), radix: 16);
      final challenge = _FakeHikvisionCamera.encryptChallenge(modulus, _randomKeyText);
      expect(crypto.decryptChallenge(challenge), _randomKeyText);
    });
  });

  group('Digest', () {
    test('RFC 2617 örneği', () {
      final header = IsapiHttpClient.digestAuthorization(
        method: 'GET',
        uri: '/dir/index.html',
        credentials: const CameraCredentials('Mufasa', 'Circle Of Life'),
        challenge: 'Digest realm="testrealm@host.com", qop="auth,auth-int", '
            'nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093", opaque="5ccc069c403ebaf9f0171e9517f40e41"',
        cnonce: '0a4f113b',
      )!;
      expect(header, contains('response="6629fae49393a05397450978507c4ef1"'));
      expect(header, contains('opaque="5ccc069c403ebaf9f0171e9517f40e41"'));
      expect(header, contains('qop=auth'));
    });
  });

  group('SADP', () {
    const reply = '<?xml version="1.0" encoding="UTF-8"?><ProbeMatch><Uuid>X</Uuid><Types>inquiry</Types>'
        '<DeviceType>139913</DeviceType><DeviceDescription>DS-2CD1323G2-LIUF</DeviceDescription>'
        '<DeviceSN>DS-2CD1323G2-LIUF20230101AAWRL12345678</DeviceSN><CommandPort>8000</CommandPort>'
        '<HttpPort>80</HttpPort><MAC>bc-ba-c2-11-22-33</MAC><IPv4Address>192.168.1.64</IPv4Address>'
        '<IPv4SubnetMask>255.255.255.0</IPv4SubnetMask><IPv4Gateway>192.168.1.1</IPv4Gateway>'
        '<DHCP>false</DHCP><SoftwareVersion>V5.7.15build 230101</SoftwareVersion><Activated>false</Activated>'
        '</ProbeMatch>';

    test('ProbeMatch ayrıştırılır', () {
      final cam = SadpDiscovery.parseProbeMatch(reply, [InternetAddress('192.168.1.8')])!;
      expect(cam.ipAddress, '192.168.1.64');
      expect(cam.macAddress, 'BC-BA-C2-11-22-33');
      expect(cam.model, 'DS-2CD1323G2-LIUF');
      expect(cam.activated, isFalse);
      expect(cam.dhcp, isFalse);
      expect(cam.reachable, isTrue);
    });

    test('farklı alt ağdaki kamera erişilemez işaretlenir', () {
      final cam = SadpDiscovery.parseProbeMatch(reply, [InternetAddress('10.0.0.5')])!;
      expect(cam.reachable, isFalse);
    });

    test('ilgisiz / bozuk paketler yok sayılır', () {
      expect(SadpDiscovery.parseProbeMatch('<Probe><Types>inquiry</Types></Probe>', const []), isNull);
      expect(SadpDiscovery.parseProbeMatch('<ProbeMatch><MAC>zz</MAC></ProbeMatch>', const []), isNull);
      expect(SadpDiscovery.parseProbeMatch('çöp', const []), isNull);
    });

    test('sorgu mesajı', () {
      expect(SadpDiscovery.probeMessage(), matches(RegExp(r'<Probe><Uuid>[0-9A-F-]{36}</Uuid><Types>inquiry</Types></Probe>$')));
    });
  });

  group('Yedek arama (alt ağ taraması)', () {
    test('ARP tablosu: Windows ve macOS biçimleri', () {
      const windows = '''
Interface: 192.168.1.8 --- 0x7
  Internet Address      Physical Address      Type
  192.168.1.1           a4-2b-b0-11-22-33     dynamic
  192.168.1.64          bc-ba-c2-44-55-66     dynamic
  192.168.1.255         ff-ff-ff-ff-ff-ff     static
  224.0.0.22            01-00-5e-00-00-16     static
''';
      expect(IsapiSubnetScan.parseArp(windows), {
        '192.168.1.1': 'A4-2B-B0-11-22-33',
        '192.168.1.64': 'BC-BA-C2-44-55-66',
      });
      expect(
        IsapiSubnetScan.parseArp('? (192.168.1.64) at bc:ba:c2:4:55:66 on en0 ifscope [ethernet]'),
        {'192.168.1.64': 'BC-BA-C2-04-55-66'},
      );
    });

    test('yalnızca özel ağlar taranır', () {
      expect(IsapiSubnetScan.isPrivate('192.168.1.8'), isTrue);
      expect(IsapiSubnetScan.isPrivate('10.20.30.40'), isTrue);
      expect(IsapiSubnetScan.isPrivate('172.20.0.5'), isTrue);
      expect(IsapiSubnetScan.isPrivate('172.32.0.5'), isFalse);
      expect(IsapiSubnetScan.isPrivate('8.8.8.8'), isFalse);
    });

    test('SADP boş dönerse HTTP taramasıyla bulunur', () async {
      final camera = await _FakeHikvisionCamera.start();
      addTearDown(camera.stop);
      final scan = IsapiSubnetScan(
        port: camera.port,
        probeTimeout: const Duration(milliseconds: 300),
        interfaces: () async => [InternetAddress('127.0.0.1')],
        arpTable: () async => {'127.0.0.2': 'BC-BA-C2-44-55-66'},
      );
      final service = HikvisionCameraSetupService(discovery: _EmptySadp(), subnetScan: scan);
      final list = (await service.discover(timeout: Duration.zero)).data!;
      final cam = list.firstWhere((c) => c.ipAddress == '127.0.0.2');
      expect(cam.activated, isFalse);
      expect(cam.macAddress, 'BC-BA-C2-44-55-66');
      expect(cam.httpPort, camera.port);
      expect(list.any((c) => c.ipAddress == '127.0.0.1'), isFalse); // kendi adresi taranmaz
    });
  });

  group('IP XML', () {
    test('yalnızca üst düzey ipAddress değişir, adresleme statik olur', () {
      const xml = '<IPAddress version="2.0" xmlns="http://www.hikvision.com/ver20/XMLSchema">'
          '<ipVersion>dual</ipVersion><addressingType>dynamic</addressingType>'
          '<ipAddress>192.168.1.64</ipAddress><subnetMask>255.255.255.0</subnetMask>'
          '<DefaultGateway><ipAddress>192.168.1.1</ipAddress></DefaultGateway>'
          '<PrimaryDNS><ipAddress>8.8.8.8</ipAddress></PrimaryDNS></IPAddress>';
      final out = HikvisionCameraSetupService.replaceIpAddress(xml, '192.168.1.70')!;
      expect(out, contains('<ipAddress>192.168.1.70</ipAddress><subnetMask>'));
      expect(out, contains('<DefaultGateway><ipAddress>192.168.1.1</ipAddress>'));
      expect(out, contains('<addressingType>static</addressingType>'));
    });
  });

  group('CameraPasswordPolicy', () {
    const policy = CameraPasswordPolicy();
    test('kurallar', () {
      expect(policy.isValid('Pharmed2026'), isTrue);
      expect(policy.isValid('short1A'), isFalse); // 7 karakter
      expect(policy.isValid('abcdefgh'), isFalse); // tek tür
      expect(policy.isValid('Şifre12345'), isFalse); // ASCII dışı
      expect(policy.isValid('Admin12345'), isFalse); // kullanıcı adını içeriyor
      expect(policy.isValid('A' * 9 + '1' * 8), isFalse); // 17 karakter
    });
    test('üretilen şifre her zaman kurala uyar', () {
      for (var i = 0; i < 200; i++) {
        expect(policy.isValid(policy.generate(), username: 'pharmed'), isTrue);
      }
    });
  });

  group('HikvisionCameraSetupService (sahte kamera)', () {
    late _FakeHikvisionCamera camera;
    late HikvisionCameraSetupService service;
    late CameraEndpoint endpoint;

    setUp(() async {
      camera = await _FakeHikvisionCamera.start();
      endpoint = CameraEndpoint('127.0.0.1', httpPort: camera.port);
      service = HikvisionCameraSetupService(
        cryptoFactory: () async => HikvisionActivationCrypto.generate(),
        addressInUse: (ip, port) async => ip == '127.0.0.9',
        pollInterval: const Duration(milliseconds: 50),
      );
    });
    tearDown(() => camera.stop());

    test('fabrika ayarındaki kamera etkinleştirilir', () async {
      expect((await service.activationState(endpoint)).data, CameraActivationState.notActivated);
      final r = await service.activate(endpoint, 'Pharmed2026');
      expect(r.isSuccess, isTrue, reason: '$r');
      expect(camera.adminPassword, 'Pharmed2026');
      expect((await service.activationState(endpoint)).data, CameraActivationState.activated);
    });

    test('etkin kamerayı tekrar etkinleştirmek reddedilir', () async {
      camera.adminPassword = 'Pharmed2026';
      expect(_reasonOf(await service.activate(endpoint, 'Baska2026x')), CameraSetupFailureReason.alreadyActivated);
    });

    test('kayıt hesabı açılır, ikinci kez şifresi yenilenir', () async {
      camera.adminPassword = 'Pharmed2026';
      const admin = CameraCredentials('admin', 'Pharmed2026');
      final first = await service.ensureRecordingAccount(endpoint, admin, username: 'pharmed', password: 'Rec0rdPass1');
      expect(first.data, CameraRecordingAccountResult.created);
      expect(camera.users['pharmed'], (password: 'Rec0rdPass1', level: 'Viewer'));

      final second = await service.ensureRecordingAccount(endpoint, admin, username: 'pharmed', password: 'Rec0rdPass2');
      expect(second.data, CameraRecordingAccountResult.updated);
      expect(camera.users['pharmed']!.password, 'Rec0rdPass2');
    });

    test('yanlış yönetici şifresi → authenticationFailed', () async {
      camera.adminPassword = 'Pharmed2026';
      final r = await service.ensureRecordingAccount(
        endpoint,
        const CameraCredentials('admin', 'yanlis'),
        username: 'pharmed',
        password: 'Rec0rdPass1',
      );
      expect(_reasonOf(r), CameraSetupFailureReason.authenticationFailed);
    });

    test('yönetici olmayan hesap → userManagementDenied', () async {
      camera.adminPassword = 'Pharmed2026';
      camera.users['izleyici'] = (password: 'Viewer2026', level: 'Viewer');
      final r = await service.ensureRecordingAccount(
        endpoint,
        const CameraCredentials('izleyici', 'Viewer2026'),
        username: 'pharmed',
        password: 'Rec0rdPass1',
      );
      expect(_reasonOf(r), CameraSetupFailureReason.userManagementDenied);
    });

    test('IP değişir ve yeni adreste beklenir', () async {
      camera.adminPassword = 'Pharmed2026';
      final r = await service.changeIpAddress(endpoint, const CameraCredentials('admin', 'Pharmed2026'), '127.0.0.2');
      expect(r.isSuccess, isTrue, reason: '$r');
      expect(camera.ip, '127.0.0.2');
      expect(camera.rebooted, isTrue);
    });

    test('kullanılan IP reddedilir', () async {
      camera.adminPassword = 'Pharmed2026';
      final r = await service.changeIpAddress(endpoint, const CameraCredentials('admin', 'Pharmed2026'), '127.0.0.9');
      expect(_reasonOf(r), CameraSetupFailureReason.ipAddressInUse);
    });

    test('kapalı kamera → unreachable', () async {
      await camera.stop();
      expect(_reasonOf(await service.activationState(endpoint)), CameraSetupFailureReason.unreachable);
    });
  });
}

/// Hiç cevap almayan SADP (güvenlik duvarı / çoklu yayın engeli).
class _EmptySadp extends SadpDiscovery {
  @override
  Future<Result<List<DiscoveredCamera>>> discover({Duration timeout = const Duration(seconds: 3)}) async =>
      const Result.ok([]);
}

/// Hikvision ISAPI'nin kurulumda kullanılan kısmını taklit eden yerel sunucu.
class _FakeHikvisionCamera {
  _FakeHikvisionCamera._(this._server) {
    _server.listen(_handle);
  }

  static Future<_FakeHikvisionCamera> start() async =>
      _FakeHikvisionCamera._(await HttpServer.bind(InternetAddress.anyIPv4, 0));

  final HttpServer _server;
  int get port => _server.port;

  String? adminPassword; // null → fabrika ayarı (etkin değil)
  final users = <String, ({String password, String level})>{};
  String ip = '127.0.0.1';
  bool rebooted = false;
  String? _randomKeyText;
  static const _realm = 'IP Camera(C1234)';
  static const _nonce = '4e6a6b4f4e7a6b354f4441';

  Future<void> stop() => _server.close(force: true);

  static String encryptChallenge(BigInt modulus, String randomKeyText) {
    final rnd = FortunaRandom()..seed(KeyParameter(Uint8List.fromList(List.generate(32, (_) => Random().nextInt(256)))));
    final engine = PKCS1Encoding(RSAEngine())
      ..init(true, ParametersWithRandom(PublicKeyParameter<RSAPublicKey>(RSAPublicKey(modulus, BigInt.from(65537))), rnd));
    final enc = engine.process(Uint8List.fromList(ascii.encode(randomKeyText)));
    return base64.encode(ascii.encode(HikvisionActivationCrypto.bytesToHex(enc)));
  }

  static String _status(int code, String text, String sub) =>
      '<?xml version="1.0" encoding="UTF-8"?><ResponseStatus version="2.0" xmlns="http://www.hikvision.com/ver20/XMLSchema">'
      '<statusCode>$code</statusCode><statusString>$text</statusString><subStatusCode>$sub</subStatusCode></ResponseStatus>';

  Future<void> _handle(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    final path = req.uri.path;
    final res = req.response..headers.contentType = ContentType('application', 'xml');

    void send(int status, String text) => res
      ..statusCode = status
      ..write(text);

    if (path == '/SDK/activateStatus') {
      send(200, '<ActivateStatus><Activated>${adminPassword != null}</Activated></ActivateStatus>');
    } else if (path == '/ISAPI/Security/challenge' && req.method == 'POST') {
      final hex = ascii.decode(base64.decode(IsapiXml.text(body, 'key')!));
      _randomKeyText = List.generate(32, (_) => Random().nextInt(16).toRadixString(16)).join();
      send(200, '<Challenge version="2.0" xmlns="http://www.hikvision.com/ver20/XMLSchema"><key>'
          '${encryptChallenge(BigInt.parse(hex, radix: 16), _randomKeyText!)}</key></Challenge>');
    } else if (path == '/ISAPI/System/activate' && req.method == 'PUT') {
      if (adminPassword != null) {
        send(403, _status(4, 'Invalid Operation', 'activated'));
      } else {
        final enc = HikvisionActivationCrypto.hexToBytes(
          ascii.decode(base64.decode(IsapiXml.text(body, 'password')!)),
        );
        final aes = AESEngine()..init(false, KeyParameter(HikvisionActivationCrypto.hexToBytes(_randomKeyText!)));
        final b1 = Uint8List(16), b2 = Uint8List(16);
        aes.processBlock(enc, 0, b1, 0);
        aes.processBlock(enc, 16, b2, 0);
        expect(ascii.decode(b1), _randomKeyText!.substring(0, 16));
        adminPassword = ascii.decode(b2.takeWhile((b) => b != 0).toList());
        send(200, _status(1, 'OK', 'ok'));
      }
    } else {
      final user = _authenticate(req);
      if (user == null) {
        res.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Digest qop="auth", realm="$_realm", nonce="$_nonce", stale="FALSE"',
        );
        send(401, _status(4, 'Invalid Operation', 'unauthorized'));
      } else if (user != 'admin') {
        send(403, _status(4, 'Invalid Operation', 'noPermission'));
      } else {
        _authorized(req.method, path, body, send);
      }
    }
    await res.close();
  }

  void _authorized(String method, String path, String body, void Function(int, String) send) {
    if (path == '/ISAPI/Security/users' && method == 'GET') {
      var id = 1;
      final list = [
        '<User><id>1</id><userName>admin</userName><userLevel>Administrator</userLevel></User>',
        for (final e in users.entries) '<User><id>${++id}</id><userName>${e.key}</userName><userLevel>${e.value.level}</userLevel></User>',
      ];
      send(200, '<UserList version="2.0">${list.join()}</UserList>');
    } else if (path == '/ISAPI/Security/users' && method == 'POST' || path.startsWith('/ISAPI/Security/users/') && method == 'PUT') {
      if (IsapiXml.text(body, 'loginPassword') != adminPassword) {
        send(400, _status(6, 'Invalid Content', 'badParameters'));
        return;
      }
      users[IsapiXml.text(body, 'userName')!] = (password: IsapiXml.text(body, 'password')!, level: IsapiXml.text(body, 'userLevel')!);
      send(200, _status(1, 'OK', 'ok'));
    } else if (path == '/ISAPI/System/Network/interfaces/1/ipAddress' && method == 'GET') {
      send(200, '<IPAddress version="2.0"><ipVersion>dual</ipVersion><addressingType>static</addressingType>'
          '<ipAddress>$ip</ipAddress><subnetMask>255.0.0.0</subnetMask>'
          '<DefaultGateway><ipAddress>127.0.0.254</ipAddress></DefaultGateway></IPAddress>');
    } else if (path == '/ISAPI/System/Network/interfaces/1/ipAddress' && method == 'PUT') {
      ip = IsapiXml.text(body, 'ipAddress')!;
      send(200, _status(7, 'Reboot Required', 'rebootRequired'));
    } else if (path == '/ISAPI/System/reboot' && method == 'PUT') {
      rebooted = true;
      send(200, _status(1, 'OK', 'ok'));
    } else {
      send(404, _status(4, 'Invalid Operation', 'notSupport'));
    }
  }

  /// Digest doğrulaması; geçerliyse kullanıcı adı.
  String? _authenticate(HttpRequest req) {
    final header = req.headers.value(HttpHeaders.authorizationHeader);
    if (header == null || !header.startsWith('Digest ')) return null;
    final p = IsapiHttpClient.parseAuthParams(header.substring(7));
    final name = p['username']!;
    final password = name == 'admin' ? adminPassword : users[name]?.password;
    if (password == null) return null;
    final expected = IsapiHttpClient.digestAuthorization(
      method: req.method,
      uri: p['uri']!,
      credentials: CameraCredentials(name, password),
      challenge: 'Digest realm="$_realm", qop="auth", nonce="$_nonce"',
      cnonce: p['cnonce']!,
      nc: p['nc']!,
    )!;
    return expected.contains('response="${p['response']}"') ? name : null;
  }
}
