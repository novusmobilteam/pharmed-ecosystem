// [SWREQ-CAM-063] [IEC 62304 §5.5]
// Hikvision ISAPI için küçük HTTP istemcisi: Digest (RFC 7616, MD5/SHA-256,
// qop=auth) ve Basic yetkilendirme, istek başına zaman aşımı, XML yardımcıları.
// Kimlik bilgileri hiçbir zaman loglanmaz.
// Sınıf: Class B

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:pharmed_core/pharmed_core.dart' hide TimeoutException;

/// ISAPI cevabı. [body] UTF-8 metin (genelde XML).
class IsapiResponse {
  const IsapiResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// `ResponseStatus.statusString` (ör. `OK`, `Reboot Required`).
  String? get statusString => IsapiXml.text(body, 'statusString');

  /// `ResponseStatus.subStatusCode` (ör. `ok`, `riskPassword`).
  String? get subStatusCode => IsapiXml.text(body, 'subStatusCode');
}

/// Kameraya hiç ulaşılamadı (bağlantı reddi, zaman aşımı, ağ yok).
class IsapiUnreachable implements Exception {
  const IsapiUnreachable(this.cause);
  final Object cause;

  @override
  String toString() => 'IsapiUnreachable($cause)';
}

class IsapiHttpClient {
  IsapiHttpClient({this.timeout = const Duration(seconds: 6)});

  final Duration timeout;
  final _random = Random.secure();

  Future<IsapiResponse> get(CameraEndpoint ep, String path, {CameraCredentials? auth}) =>
      send('GET', ep, path, auth: auth);

  Future<IsapiResponse> put(CameraEndpoint ep, String path, String body, {CameraCredentials? auth}) =>
      send('PUT', ep, path, body: body, auth: auth);

  Future<IsapiResponse> post(CameraEndpoint ep, String path, String body, {CameraCredentials? auth}) =>
      send('POST', ep, path, body: body, auth: auth);

  /// İstek gönderir. [auth] verilmişse önce yetkisiz gönderir; 401'de
  /// sunucunun istediği şemayla (Digest/Basic) bir kez yeniden dener.
  /// Ağ hatası/zaman aşımında [IsapiUnreachable] fırlatır.
  Future<IsapiResponse> send(
    String method,
    CameraEndpoint ep,
    String path, {
    String? body,
    CameraCredentials? auth,
  }) async {
    final uri = Uri(scheme: 'http', host: ep.host, port: ep.httpPort, path: path.split('?').first, query: _query(path));
    final first = await _raw(method, uri, body: body);
    if (first.response.statusCode != HttpStatus.unauthorized || auth == null) return first.response;

    final header = _authorizationFor(method, uri, auth, first.challenges);
    if (header == null) return first.response;
    return (await _raw(method, uri, body: body, authorization: header)).response;
  }

  static String? _query(String path) {
    final i = path.indexOf('?');
    return i < 0 ? null : path.substring(i + 1);
  }

  Future<({IsapiResponse response, List<String> challenges})> _raw(
    String method,
    Uri uri, {
    String? body,
    String? authorization,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = timeout
      ..idleTimeout = const Duration(seconds: 1)
      ..findProxy = (_) => 'DIRECT'; // kamera yerel ağda; sistem proxy'si araya girmesin
    try {
      final request = await client.openUrl(method, uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/xml, text/xml, */*');
      if (authorization != null) request.headers.set(HttpHeaders.authorizationHeader, authorization);
      if (body != null) {
        final bytes = utf8.encode(body);
        request.headers.contentType = ContentType('application', 'xml', charset: 'utf-8');
        request.contentLength = bytes.length;
        request.add(bytes);
      }
      final response = await request.close().timeout(timeout);
      final text = await response.transform(const Utf8Decoder(allowMalformed: true)).join().timeout(timeout);
      return (
        response: IsapiResponse(response.statusCode, text),
        challenges: response.headers[HttpHeaders.wwwAuthenticateHeader] ?? const <String>[],
      );
    } on SocketException catch (e) {
      throw IsapiUnreachable(e);
    } on HttpException catch (e) {
      throw IsapiUnreachable(e);
    } on TimeoutException catch (e) {
      throw IsapiUnreachable(e);
    } finally {
      client.close(force: true);
    }
  }

  String? _authorizationFor(String method, Uri uri, CameraCredentials auth, List<String> challenges) {
    final digest = challenges.firstWhere((c) => c.trimLeft().toLowerCase().startsWith('digest'), orElse: () => '');
    if (digest.isNotEmpty) {
      return digestAuthorization(
        method: method,
        uri: uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path,
        credentials: auth,
        challenge: digest,
        cnonce: List.generate(8, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join(),
      );
    }
    if (challenges.any((c) => c.trimLeft().toLowerCase().startsWith('basic'))) {
      return 'Basic ${base64.encode(utf8.encode('${auth.username}:${auth.password}'))}';
    }
    return null;
  }

  /// RFC 7616 Digest `Authorization` başlığı. Test edilebilsin diye saf.
  static String? digestAuthorization({
    required String method,
    required String uri,
    required CameraCredentials credentials,
    required String challenge,
    required String cnonce,
    String nc = '00000001',
  }) {
    final params = parseAuthParams(challenge.trimLeft().substring('digest'.length));
    final realm = params['realm'] ?? '';
    final nonce = params['nonce'];
    if (nonce == null) return null;
    final algorithm = (params['algorithm'] ?? 'MD5').toUpperCase();
    final Hash hash = algorithm.startsWith('SHA-256') ? sha256 : md5;
    String h(String s) => hash.convert(utf8.encode(s)).toString();

    var ha1 = h('${credentials.username}:$realm:${credentials.password}');
    if (algorithm.endsWith('-SESS')) ha1 = h('$ha1:$nonce:$cnonce');
    final ha2 = h('$method:$uri');

    final qops = (params['qop'] ?? '').split(',').map((q) => q.trim().toLowerCase());
    final useQop = qops.contains('auth');
    final response = useQop ? h('$ha1:$nonce:$nc:$cnonce:auth:$ha2') : h('$ha1:$nonce:$ha2');

    final parts = [
      'username="${credentials.username}"',
      'realm="$realm"',
      'nonce="$nonce"',
      'uri="$uri"',
      'algorithm=${params['algorithm'] ?? 'MD5'}',
      'response="$response"',
      if (params['opaque'] != null) 'opaque="${params['opaque']}"',
      if (useQop) ...['qop=auth', 'nc=$nc', 'cnonce="$cnonce"'],
    ];
    return 'Digest ${parts.join(', ')}';
  }

  /// `realm="x", nonce="y", qop="auth,auth-int"` → map (anahtarlar küçük harf).
  static Map<String, String> parseAuthParams(String s) {
    final result = <String, String>{};
    for (final m in RegExp(r'([A-Za-z0-9_-]+)\s*=\s*(?:"((?:[^"\\]|\\.)*)"|([^,\s]*))').allMatches(s)) {
      result[m.group(1)!.toLowerCase()] = m.group(2) ?? m.group(3) ?? '';
    }
    return result;
  }
}

/// Basit, ad alanından bağımsız XML yardımcıları. ISAPI cevapları küçük ve
/// düzdür; tam bir XML ayrıştırıcıya gerek yok.
abstract final class IsapiXml {
  /// İlk `<tag>` öğesinin metni (ad alanı öneki ve öznitelikler yok sayılır).
  static String? text(String xml, String tag) {
    final m = RegExp('<(?:\\w+:)?$tag(?:\\s[^>]*)?>([^<]*)</(?:\\w+:)?$tag>').firstMatch(xml);
    return m == null ? null : _unescape(m.group(1)!.trim());
  }

  /// Her `<tag>...</tag>` bloğunun içeriği.
  static List<String> blocks(String xml, String tag) => RegExp(
    '<(?:\\w+:)?$tag(?:\\s[^>]*)?>(.*?)</(?:\\w+:)?$tag>',
    dotAll: true,
  ).allMatches(xml).map((m) => m.group(1)!).toList();

  /// Metin değerini XML için kaçışlar.
  static String escape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _unescape(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}
