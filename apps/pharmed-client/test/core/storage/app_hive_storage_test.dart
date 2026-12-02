// [SWREQ-DATA-STORE-001] [SWREQ-DATA-AUTH-006] Uygulama başına depo ve şifreli token (#346).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_data/pharmed_data.dart';

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('pharmed_hive_test_');
  });

  tearDown(() async {
    await Hive.close();
    if (root.existsSync()) await root.delete(recursive: true);
  });

  group('AppHiveStorage.init', () {
    test('eski konumdaki kutular kopyalanır, token kutuları silinir', () async {
      final legacy = Directory('${root.path}/Documents')..createSync();
      File('${legacy.path}/app_settings.hive').writeAsStringSync('ayar');
      File('${legacy.path}/cabin_cache.hive').writeAsStringSync('kabin');
      File('${legacy.path}/client_auth_token.hive').writeAsStringSync('token');
      File('${legacy.path}/client_auth_token.lock').writeAsStringSync('');
      File('${legacy.path}/baska_uygulama.hive').writeAsStringSync('dokunma');
      final target = '${root.path}/PharMed/hive/client';

      final report = await AppHiveStorage.init(
        directory: target,
        legacyDirectory: legacy.path,
        migrateBoxes: {'app_settings', 'cabin_cache', 'camera_devices'},
        deleteFromLegacy: {'client_auth_token', 'client_auth_user'},
      );

      expect(report.copied.toSet(), {'app_settings', 'cabin_cache'});
      expect(report.deletedLegacy, ['client_auth_token']);
      expect(report.errors, isEmpty);
      expect(File('$target/app_settings.hive').readAsStringSync(), 'ayar');
      expect(File('$target/client_auth_token.hive').existsSync(), isFalse, reason: 'token taşınmaz');
      // Eski kopyalar diğer (henüz güncellenmemiş) uygulama için yerinde kalır.
      expect(File('${legacy.path}/cabin_cache.hive').existsSync(), isTrue);
      expect(File('${legacy.path}/client_auth_token.hive').existsSync(), isFalse);
      expect(File('${legacy.path}/client_auth_token.lock').existsSync(), isFalse);
      expect(File('${legacy.path}/baska_uygulama.hive').existsSync(), isTrue);
    });

    test('yeni klasörde olan kutunun üzerine yazılmaz', () async {
      final legacy = Directory('${root.path}/Documents')..createSync();
      File('${legacy.path}/app_settings.hive').writeAsStringSync('eski');
      final target = Directory('${root.path}/new')..createSync();
      File('${target.path}/app_settings.hive').writeAsStringSync('yeni');

      final report = await AppHiveStorage.init(
        directory: target.path,
        legacyDirectory: legacy.path,
        migrateBoxes: {'app_settings'},
      );

      expect(report.copied, isEmpty);
      expect(File('${target.path}/app_settings.hive').readAsStringSync(), 'yeni');
    });

    test('eski konum yoksa ya da aynı klasörse taşıma yapılmaz', () async {
      final target = '${root.path}/only';
      final report = await AppHiveStorage.init(directory: target, legacyDirectory: '${root.path}/yok');
      expect(report.copied, isEmpty);
      expect(Directory(target).existsSync(), isTrue);
    });
  });

  group('AuthCacheDataSource şifreleme', () {
    test('token diskte düz metin olarak durmaz', () async {
      Hive.init(root.path);
      final cipher = HiveAesCipher(Hive.generateSecureKey());
      final cache = AuthCacheDataSource(boxPrefix: 't_', cipher: cipher);

      await cache.saveToken('gizli-erisim-tokeni');
      expect(await cache.readToken(), 'gizli-erisim-tokeni');
      await Hive.close();

      final bytes = File('${root.path}/t_auth_token.hive').readAsBytesSync();
      expect(latin1.decode(bytes, allowInvalid: true), isNot(contains('gizli-erisim-tokeni')));
    });

    test('şifresiz eski kutu şifreyle açılınca okunamaz veri dönmez', () async {
      Hive.init(root.path);
      final plain = await Hive.openBox<String>('t_auth_token');
      await plain.put('access_token', 'eski-duz-token');
      await plain.close();

      final cache = AuthCacheDataSource(boxPrefix: 't_', cipher: HiveAesCipher(Hive.generateSecureKey()));
      final token = await cache.readToken();
      expect(token == null || token != 'eski-duz-token', isTrue);

      await cache.saveToken('yeni');
      expect(await cache.readToken(), 'yeni');
    });
  });
}
