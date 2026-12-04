// [SWREQ-CORE-ID-001] Kalıcı cihaz kimliği (#401).

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

void main() {
  late Directory root;
  late String primary;
  late String fallback;

  String fileIn(String dir) => '$dir${Platform.pathSeparator}${DeviceIdentityStore.fileName}';

  Map<String, dynamic> readJson(String dir) => jsonDecode(File(fileIn(dir)).readAsStringSync()) as Map<String, dynamic>;

  void writeJson(String dir, Map<String, dynamic> json) {
    Directory(dir).createSync(recursive: true);
    File(fileIn(dir)).writeAsStringSync(jsonEncode(json));
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('pharmed_identity_test_');
    primary = '${root.path}${Platform.pathSeparator}programdata';
    fallback = '${root.path}${Platform.pathSeparator}localappdata';
  });

  tearDown(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  group('DeviceIdentityStore.generateUuidV4', () {
    test('RFC 4122 v4 biçiminde, büyük harf', () {
      for (var i = 0; i < 50; i++) {
        final id = DeviceIdentityStore.generateUuidV4();
        expect(DeviceIdentityStore.isValidId(id), isTrue, reason: id);
        expect(id, id.toUpperCase());
        expect(id[14], '4');
        expect('89AB'.contains(id[19]), isTrue, reason: id);
      }
    });

    test('art arda üretilen kimlikler farklı', () {
      final ids = {for (var i = 0; i < 200; i++) DeviceIdentityStore.generateUuidV4()};
      expect(ids.length, 200);
    });
  });

  group('DeviceIdentityStore.resolve', () {
    test('dosya yoksa üretir ve ilk klasöre yazar; ikinci açılışta aynısını okur', () async {
      final store = DeviceIdentityStore(directories: [primary, fallback], hostname: 'KABIN-01');
      final first = await store.resolve();

      expect(first.source, DeviceIdentitySource.created);
      expect(first.path, fileIn(primary));
      expect(readJson(primary)['deviceId'], first.deviceId);
      expect(readJson(primary)['host'], 'KABIN-01');
      expect(File(fileIn(fallback)).existsSync(), isFalse);

      final second = await DeviceIdentityStore(directories: [primary, fallback], hostname: 'KABIN-01').resolve();
      expect(second.source, DeviceIdentitySource.loaded);
      expect(second.deviceId, first.deviceId);
    });

    test('bilgisayar adı büyük/küçük harf farkı aynı bilgisayar sayılır', () async {
      final first = await DeviceIdentityStore(directories: [primary], hostname: 'KABIN-01').resolve();
      final second = await DeviceIdentityStore(directories: [primary], hostname: 'kabin-01').resolve();
      expect(second.source, DeviceIdentitySource.loaded);
      expect(second.deviceId, first.deviceId);
    });

    test('imajla gelen dosya (başka bilgisayar adı) yeni kimlik üretir', () async {
      const cloned = 'B4CD266B-D2B0-4263-ADFA-A0E0F923B123';
      writeJson(primary, {'deviceId': cloned, 'host': 'IMAJ-PC'});

      final result = await DeviceIdentityStore(directories: [primary], hostname: 'KABIN-02').resolve();

      expect(result.source, DeviceIdentitySource.regeneratedHostChanged);
      expect(result.deviceId, isNot(cloned));
      expect(result.previousId, cloned);
      expect(result.previousHost, 'IMAJ-PC');
      expect(readJson(primary)['deviceId'], result.deviceId);
      expect(readJson(primary)['host'], 'KABIN-02');
    });

    test('bilgisayar adı kontrolü kapalıysa (macOS) dosyadaki kimlik kullanılır', () async {
      const id = 'B4CD266B-D2B0-4263-ADFA-A0E0F923B123';
      writeJson(primary, {'deviceId': id, 'host': 'eski-ad.local'});

      final result = await DeviceIdentityStore(directories: [primary]).resolve();

      expect(result.source, DeviceIdentitySource.loaded);
      expect(result.deviceId, id);
    });

    test('bozuk ya da geçersiz dosya yeni kimlikle değiştirilir', () async {
      writeJson(primary, {'deviceId': ''});

      final result = await DeviceIdentityStore(directories: [primary], hostname: 'KABIN-01').resolve();

      expect(result.source, DeviceIdentitySource.regeneratedInvalid);
      expect(DeviceIdentityStore.isValidId(result.deviceId), isTrue);
      expect(readJson(primary)['deviceId'], result.deviceId);
    });

    test('ilk klasördeki dosya başka bilgisayarınsa ikinci klasördeki geçerli kimlik kullanılır', () async {
      const stale = 'B4CD266B-D2B0-4263-ADFA-A0E0F923B123';
      const own = '0F1E2D3C-4B5A-4978-8695-A4B3C2D1E0F9';
      writeJson(primary, {'deviceId': stale, 'host': 'IMAJ-PC'});
      writeJson(fallback, {'deviceId': own, 'host': 'KABIN-03'});

      final result = await DeviceIdentityStore(directories: [primary, fallback], hostname: 'KABIN-03').resolve();

      expect(result.source, DeviceIdentitySource.loaded);
      expect(result.deviceId, own);
    });

    test('ilk klasör yazılamazsa ikinciye yazar', () async {
      // Klasör yerine dosya: içine yazılamaz.
      File(primary).writeAsStringSync('engel');

      final result = await DeviceIdentityStore(directories: [primary, fallback], hostname: 'KABIN-01').resolve();

      expect(result.source, DeviceIdentitySource.created);
      expect(result.path, fileIn(fallback));
      expect(result.errors, isNotEmpty);
    });

    test('hiçbir klasöre yazılamazsa oturumluk kimlik döner, hata fırlatmaz', () async {
      File(primary).writeAsStringSync('engel');

      final result = await DeviceIdentityStore(directories: [primary], hostname: 'KABIN-01').resolve();

      expect(result.source, DeviceIdentitySource.volatile);
      expect(result.isPersistent, isFalse);
      expect(result.path, isNull);
      expect(DeviceIdentityStore.isValidId(result.deviceId), isTrue);
    });

    test('aynı başlangıç durumundan iki farklı PC farklı kimlik üretir', () async {
      final a = '${root.path}${Platform.pathSeparator}pc-a';
      final b = '${root.path}${Platform.pathSeparator}pc-b';
      final idA = (await DeviceIdentityStore(directories: [a], hostname: 'KABIN-A').resolve()).deviceId;
      final idB = (await DeviceIdentityStore(directories: [b], hostname: 'KABIN-B', random: Random.secure()).resolve())
          .deviceId;
      expect(idA, isNot(idB));
    });
  });
}
