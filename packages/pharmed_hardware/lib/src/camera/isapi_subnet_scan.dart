// [SWREQ-CAM-065] [IEC 62304 §5.5]
// SADP cevap alamadığında yedek kamera arama: bu bilgisayarın özel ağ
// adreslerindeki /24 alt ağlarda her adrese kimlik doğrulamasız
// `GET /SDK/activateStatus` gönderilir; `<Activated>` dönen cihaz Hikvision
// kameradır (etkin / yeni durumu da buradan gelir).
//
// Neden gerekli: SADP cevapları UDP 37020'ye çoklu yayınla gelir. Windows
// Güvenlik Duvarı uygulamaya bu portta izin vermemişse ya da ağ anahtarı
// çoklu yayını iletmiyorsa liste boş kalır; oysa kameraya HTTP ile
// ulaşılabilir. Yalnızca PC ile aynı alt ağdaki kameraları bulur (zaten
// kurulabilenler yalnızca bunlar). MAC adresi ARP tablosundan okunur.
// Yalnızca okur; kamerada hiçbir şey değiştirmez.
// Sınıf: Class B

import 'dart:io';

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show LogUnit, MedLogger;

import 'isapi_http_client.dart';
import 'sadp_discovery.dart';

class IsapiSubnetScan {
  IsapiSubnetScan({
    this.probeTimeout = const Duration(milliseconds: 700),
    this.concurrency = 64,
    this.maxSubnets = 4,
    this.port = 80,
    Future<List<InternetAddress>> Function()? interfaces,
    Future<Map<String, String>> Function()? arpTable,
    IsapiHttpClient? http,
  }) : _interfaces = interfaces ?? _localPrivateIpv4,
       _arpTable = arpTable ?? readArpTable,
       _http = http ?? IsapiHttpClient(timeout: probeTimeout);

  static const _unit = LogUnit.camera;
  static const _swreq = 'SWREQ-CAM-065';

  final Duration probeTimeout;
  final int concurrency;

  /// Çok kartlı makinede taranacak en fazla alt ağ sayısı.
  final int maxSubnets;

  /// ISAPI (HTTP) portu; Hikvision varsayılanı 80.
  final int port;

  final Future<List<InternetAddress>> Function() _interfaces;
  final Future<Map<String, String>> Function() _arpTable;
  final IsapiHttpClient _http;

  /// Port 80'deki Hikvision kameraları döner. Hiç yoksa boş liste.
  Future<List<DiscoveredCamera>> scan() async {
    final locals = await _interfaces();
    // Varsayılan [_localPrivateIpv4] yalnızca özel ağ adreslerini verir.
    final subnets = <String>{
      for (final l in locals) l.address.substring(0, l.address.lastIndexOf('.')),
    }.take(maxSubnets).toList();
    final own = {for (final l in locals) l.address};
    final targets = [
      for (final s in subnets)
        for (var i = 1; i < 255; i++)
          if (!own.contains('$s.$i')) '$s.$i',
    ];

    final hits = <String, bool>{}; // ip → activated
    for (var i = 0; i < targets.length; i += concurrency) {
      final batch = targets.sublist(i, (i + concurrency).clamp(0, targets.length));
      await Future.wait(batch.map((ip) async {
        final activated = await _probe(ip);
        if (activated != null) hits[ip] = activated;
      }));
    }

    final arp = hits.isEmpty ? const <String, String>{} : await _arpTable();
    final cameras = [
      for (final e in hits.entries)
        DiscoveredCamera(
          ipAddress: e.key,
          // ARP'ta yoksa IP'den türetilmiş anahtar; MAC olarak saklanmaz.
          macAddress: arp[e.key] ?? 'IP-${e.key}',
          activated: e.value,
          subnetMask: '255.255.255.0',
          httpPort: port,
        ),
    ]..sort((a, b) => (SadpDiscovery.ipv4ToInt(a.ipAddress) ?? 0).compareTo(SadpDiscovery.ipv4ToInt(b.ipAddress) ?? 0));

    MedLogger.info(
      unit: _unit,
      swreq: _swreq,
      message: 'Alt ağ taraması bitti',
      context: {
        'subnets': [for (final s in subnets) '$s.0/24'],
        'count': cameras.length,
        'cameras': [for (final c in cameras) '${c.ipAddress} ${c.activated ? 'active' : 'inactive'}'],
      },
    );
    return cameras;
  }

  /// Hikvision kameraysa etkin olup olmadığı, değilse null.
  Future<bool?> _probe(String ip) async {
    try {
      final r = await _http.get(CameraEndpoint(ip, httpPort: port), '/SDK/activateStatus');
      if (!r.isSuccess) return null;
      final v = IsapiXml.text(r.body, 'Activated')?.toLowerCase();
      return v == null ? null : v != 'false';
    } on Object {
      return null;
    }
  }

  /// 10/8, 172.16/12, 192.168/16 — hastane/genel ağ dışında tarama yapılmasın.
  static bool isPrivate(String ip) {
    final v = SadpDiscovery.ipv4ToInt(ip);
    if (v == null) return false;
    return (v >> 24) == 10 || (v >> 20) == (172 << 4 | 1) || (v >> 16) == (192 << 8 | 168);
  }

  static Future<List<InternetAddress>> _localPrivateIpv4() async {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLoopback: false);
    return [
      for (final nic in list)
        for (final a in nic.addresses)
          if (isPrivate(a.address)) a,
    ];
  }

  /// `arp -a` çıktısı → IP → MAC (`BC-BA-C2-11-22-33`). Okunamazsa boş.
  static Future<Map<String, String>> readArpTable() async {
    try {
      final r = await Process.run('arp', ['-a']);
      return parseArp(r.stdout.toString());
    } on Object {
      return const {};
    }
  }

  /// Windows (`192.168.1.64  bc-ba-c2-11-22-33  dynamic`) ve macOS/Linux
  /// (`? (192.168.1.64) at bc:ba:c2:11:22:33 on en0`) biçimleri.
  static Map<String, String> parseArp(String text) {
    final result = <String, String>{};
    final re = RegExp(
      r'(\d{1,3}(?:\.\d{1,3}){3})\)?\s+(?:at\s+)?([0-9a-fA-F]{1,2}(?:[:-][0-9a-fA-F]{1,2}){5})',
    );
    for (final m in re.allMatches(text)) {
      final parts = m.group(2)!.split(RegExp('[:-]')).map((p) => p.padLeft(2, '0')).join();
      final mac = SadpDiscovery.normalizeMac(parts);
      if (mac != null && mac != 'FF-FF-FF-FF-FF-FF' && !mac.startsWith('01-00-5E')) result[m.group(1)!] = mac;
    }
    return result;
  }
}
