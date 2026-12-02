// [SWREQ-CAM-064] [IEC 62304 §5.5]
// Hikvision SADP (Search Active Devices Protocol) ile yerel ağdaki kameraları
// bulma. Kameranın IP'si PC ile farklı alt ağda olsa bile (ör. fabrika adresi
// 192.168.1.64) cevap verir; kamera fabrika ayarında da (etkin değil) olsa.
//
// Sorgu: 239.255.255.250:37020'ye XML `<Probe><Types>inquiry</Types>`.
// Cevap: aynı gruba/porta `<ProbeMatch>` (IPv4Address, MAC, DeviceDescription,
// DeviceSN, HttpPort, DHCP, Activated, ...). Sorgu her IPv4 ağ kartından ayrı
// gönderilir (çok kartlı kiosk: kamera ikinci karta bağlı olabilir).
// Yalnızca okur; kamerada hiçbir şey değiştirmez.
// Sınıf: Class B

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart' show LogUnit, MedLogger;

import 'isapi_http_client.dart';

class SadpDiscovery {
  SadpDiscovery({this.interfaces = _localIpv4});

  static const _unit = LogUnit.camera;
  static const _swreq = 'SWREQ-CAM-064';

  static final group = InternetAddress('239.255.255.250');
  static const port = 37020;

  /// Yerel IPv4 adresleri (test için değiştirilebilir).
  final Future<List<InternetAddress>> Function() interfaces;

  static Future<List<InternetAddress>> _localIpv4() async {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLoopback: false);
    return [
      for (final nic in list)
        for (final a in nic.addresses)
          if (!a.isLinkLocal) a,
    ];
  }

  /// [timeout] boyunca dinler; sorguyu başta ve ortada iki kez gönderir.
  /// UDP 37020 açılamazsa (ör. SADP aracı açık) [CameraSetupException].
  Future<Result<List<DiscoveredCamera>>> discover({Duration timeout = const Duration(seconds: 3)}) async {
    final locals = await interfaces();
    RawDatagramSocket socket;
    try {
      socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port, reuseAddress: true);
    } on SocketException catch (e) {
      MedLogger.warn(unit: _unit, swreq: _swreq, message: 'SADP portu açılamadı', context: {'error': e.message});
      return Result.error(
        CameraSetupException(
          message: 'UDP $port açılamadı',
          reason: CameraSetupFailureReason.discoveryFailed,
          cause: e,
        ),
      );
    }

    final found = <String, DiscoveredCamera>{};
    var received = 0;
    final sub = socket.listen((event) {
      if (event != RawSocketEvent.read) return;
      final dg = socket.receive();
      if (dg == null) return;
      received++;
      final cam = parseProbeMatch(utf8.decode(dg.data, allowMalformed: true), locals);
      if (cam != null) found[cam.macAddress] = cam;
    });

    final joinErrors = <String>[];
    for (final local in locals) {
      try {
        socket.joinMulticast(group, await _interfaceOf(local));
      } catch (e) {
        // Bazı sanal kartlar çoklu yayını desteklemez; diğerleriyle devam.
        joinErrors.add('${local.address}: $e');
      }
    }
    try {
      socket.broadcastEnabled = true;
    } catch (_) {
      // Bilinçli: Yayın izni verilmezse keşif yine denenir; sonuç boş dönebilir.
    }

    var sent = 0;
    final sendErrors = <String>{};
    void sendTo(InternetAddress target) {
      try {
        if (socket.send(utf8.encode(probeMessage()), target, port) > 0) sent++;
      } catch (e) {
        sendErrors.add('${target.address}: $e');
      }
    }

    void probeAll() {
      for (final local in locals) {
        // Gönderimin hangi karttan çıkacağı (IP_MULTICAST_IF). Seçilemezse
        // sorgu yine gönderilir (varsayılan kart).
        try {
          socket.setRawOption(
            RawSocketOption(
              RawSocketOption.levelIPv4,
              RawSocketOption.IPv4MulticastInterface,
              Uint8List.fromList(local.rawAddress),
            ),
          );
        } catch (e) {
          sendErrors.add('IP_MULTICAST_IF ${local.address}: $e');
        }
        sendTo(group);
      }
      if (locals.isEmpty) sendTo(group);
      // Çoklu yayını iletmeyen ağ için yayın adresi (kameralar ikisine de cevap verir).
      sendTo(InternetAddress('255.255.255.255'));
    }

    probeAll();
    final again = Timer(timeout ~/ 2, probeAll);
    await Future<void>.delayed(timeout);
    again.cancel();
    await sub.cancel();
    socket.close();

    final cameras = found.values.toList()..sort((a, b) => _ipKey(a.ipAddress).compareTo(_ipKey(b.ipAddress)));
    MedLogger.info(
      unit: _unit,
      swreq: _swreq,
      message: 'SADP arama bitti',
      context: {
        'interfaces': [for (final l in locals) l.address],
        'sent': sent,
        'received': received,
        if (joinErrors.isNotEmpty) 'joinErrors': joinErrors,
        if (sendErrors.isNotEmpty) 'sendErrors': sendErrors.toList(),
        'count': cameras.length,
        'cameras': [for (final c in cameras) '${c.ipAddress} ${c.model ?? ''} ${c.activated ? 'active' : 'inactive'}'],
      },
    );
    return Result.ok(cameras);
  }

  static Future<NetworkInterface?> _interfaceOf(InternetAddress address) async {
    final list = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLoopback: false);
    for (final nic in list) {
      if (nic.addresses.any((a) => a.address == address.address)) return nic;
    }
    return null;
  }

  static String probeMessage() {
    final r = Random.secure();
    String hex(int n) => List.generate(n, (_) => r.nextInt(16).toRadixString(16)).join().toUpperCase();
    final uuid = '${hex(8)}-${hex(4)}-4${hex(3)}-${'89AB'[r.nextInt(4)]}${hex(3)}-${hex(12)}';
    return '<?xml version="1.0" encoding="utf-8"?><Probe><Uuid>$uuid</Uuid><Types>inquiry</Types></Probe>';
  }

  /// `<ProbeMatch>` cevabını ayrıştırır; ilgisiz/bozuk paket için null.
  /// [locals] erişilebilirlik (aynı alt ağ) hesabı için.
  static DiscoveredCamera? parseProbeMatch(String xml, List<InternetAddress> locals) {
    if (!xml.contains('ProbeMatch') || xml.toUpperCase().contains('<!DOCTYPE')) return null;
    String? f(String tag) {
      final v = IsapiXml.text(xml, tag);
      return v == null || v.isEmpty ? null : v;
    }

    final mac = normalizeMac(f('MAC'));
    final ip = f('IPv4Address');
    if (mac == null || ip == null || InternetAddress.tryParse(ip) == null) return null;
    final mask = f('IPv4SubnetMask');
    return DiscoveredCamera(
      ipAddress: ip,
      macAddress: mac,
      // Alan yoksa eski firmware'dir: etkinleştirme kavramı yok → etkin say.
      activated: f('Activated')?.toLowerCase() != 'false',
      subnetMask: mask,
      gateway: f('IPv4Gateway'),
      model: f('DeviceDescription') ?? f('DeviceType'),
      serialNumber: f('DeviceSN'),
      firmwareVersion: f('SoftwareVersion'),
      httpPort: int.tryParse(f('HttpPort') ?? '') ?? 80,
      dhcp: f('DHCP')?.toLowerCase() == 'true',
      reachable: locals.isEmpty || locals.any((l) => sameSubnet(l.address, ip, mask ?? '255.255.255.0')),
    );
  }

  /// `bc:ba:c2:11:22:33` / `bcbac2112233` → `BC-BA-C2-11-22-33`.
  static String? normalizeMac(String? raw) {
    final compact = (raw ?? '').replaceAll(RegExp('[:.-]'), '');
    if (!RegExp(r'^[0-9a-fA-F]{12}$').hasMatch(compact)) return null;
    return [for (var i = 0; i < 12; i += 2) compact.substring(i, i + 2)].join('-').toUpperCase();
  }

  static bool sameSubnet(String a, String b, String mask) {
    final ia = ipv4ToInt(a), ib = ipv4ToInt(b), im = ipv4ToInt(mask);
    if (ia == null || ib == null || im == null) return false;
    return (ia & im) == (ib & im);
  }

  static int? ipv4ToInt(String ip) {
    final parts = ip.trim().split('.');
    if (parts.length != 4) return null;
    var v = 0;
    for (final p in parts) {
      final n = int.tryParse(p);
      if (n == null || n < 0 || n > 255) return null;
      v = (v << 8) | n;
    }
    return v;
  }

  static int _ipKey(String ip) => ipv4ToInt(ip) ?? 0;
}
