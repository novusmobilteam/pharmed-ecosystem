// [SWREQ-DATA-CACHE-001] Yerel önbellek politikası (#347).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

void main() {
  group('CachedValue', () {
    final t0 = DateTime.utc(2026, 1, 1, 12);

    test('zaman damgası yoksa bayat sayılır', () {
      expect(const CachedValue(1, null).isFresh(CacheTtl.geometry, now: t0), isFalse);
    });

    test('ttl içinde taze, sonrasında bayat', () {
      final v = CachedValue(1, t0);
      expect(v.isFresh(CacheTtl.geometry, now: t0.add(const Duration(minutes: 9))), isTrue);
      expect(v.isFresh(CacheTtl.geometry, now: t0.add(const Duration(minutes: 10))), isFalse);
    });

    test('gelecekteki zaman damgası sıfır yaş sayılır', () {
      expect(CachedValue(1, t0).age(now: t0.subtract(const Duration(minutes: 1))), Duration.zero);
    });
  });

  group('MemoryCache', () {
    test('süresi dolan girdi düşer', () {
      final t0 = DateTime.utc(2026, 1, 1);
      final c = MemoryCache<int, String>(const Duration(minutes: 10))..put(1, 'a', at: t0);
      expect(c.get(1, now: t0.add(const Duration(minutes: 5))), 'a');
      expect(c.get(1, now: t0.add(const Duration(minutes: 11))), isNull);
      expect(c.get(1, now: t0), isNull, reason: 'süresi dolan girdi silinmiş olmalı');
    });
  });

  group('readThrough', () {
    late int fetches;
    late List<String> written;
    late List<Duration?> staleAges;

    setUp(() {
      fetches = 0;
      written = [];
      staleAges = [];
    });

    Future<Result<String>> run({
      CachedValue<String>? cached,
      Result<String>? remote,
      bool forceRefresh = false,
    }) => readThrough<String>(
      readCache: () async => cached,
      fetch: () async {
        fetches++;
        return remote ?? const Result.ok('ag');
      },
      writeCache: (v) async => written.add(v),
      ttl: CacheTtl.geometry,
      forceRefresh: forceRefresh,
      onStale: (age, _) => staleAges.add(age),
    );

    test('taze kopya varsa ağa gidilmez', () async {
      final r = await run(cached: CachedValue('kopya', ServerClock.now()));
      expect(r.data, 'kopya');
      expect(fetches, 0);
    });

    test('bayat kopya varsa ağdan yenilenir ve yazılır', () async {
      final old = ServerClock.now().subtract(const Duration(hours: 1));
      final r = await run(cached: CachedValue('kopya', old));
      expect(r.data, 'ag');
      expect(fetches, 1);
      expect(written, ['ag']);
      expect(staleAges, isEmpty);
    });

    test('ağ hatasında bayat kopya kullanılır ve bildirilir', () async {
      final old = ServerClock.now().subtract(const Duration(hours: 1));
      final r = await run(
        cached: CachedValue('kopya', old),
        remote: Result.error(const NetworkUnavailableException(message: 'yok')),
      );
      expect(r.data, 'kopya');
      expect(staleAges.single!.inMinutes, greaterThanOrEqualTo(59));
    });

    test('ağ hatası ve kopya yoksa hata döner', () async {
      final r = await run(remote: Result.error(const NetworkUnavailableException(message: 'yok')));
      expect(r.isError, isTrue);
    });

    test('forceRefresh kopyayı okumaz, hatada bayata düşmez', () async {
      final r = await run(
        cached: CachedValue('kopya', ServerClock.now()),
        remote: Result.error(const NetworkUnavailableException(message: 'yok')),
        forceRefresh: true,
      );
      expect(r.isError, isTrue);
      expect(fetches, 1);
    });
  });

  group('CabinLocalDataSource', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('pharmed_cabin_cache_test_');
      Hive.init(dir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    test('şema sürümü farklıysa eski kayıtlar silinir', () async {
      final meta = await Hive.openBox('cabin_meta_cache');
      await meta.put('schema_version', 1);
      await meta.put('drawer_configs', '[]');
      final slots = await Hive.openBox('drawer_slot_cache');
      await slots.put('slots_1', '[]');

      final ds = CabinLocalDataSource();
      expect(await ds.readDrawerConfigs(), isNull);
      expect(await ds.readSlots(1), isNull);
      expect(meta.get('schema_version'), CabinLocalDataSource.schemaVersion);
    });

    test('kayıt zamanı yazılır ve okunur', () async {
      final ds = CabinLocalDataSource();
      await ds.saveDrawerConfigs(const []);
      expect(await ds.readDrawerConfigs(), isEmpty);
      final at = await ds.drawerConfigsSavedAt();
      expect(at, isNotNull);
      expect(ServerClock.now().difference(at!).inMinutes, lessThan(1));
    });

    test('bozuk kayıt cache-miss sayılır ve silinir', () async {
      final ds = CabinLocalDataSource();
      await ds.saveDrawerTypes(const []);
      final meta = await Hive.openBox('cabin_meta_cache');
      await meta.put('drawer_types', '{bozuk');
      expect(await ds.readDrawerTypes(), isNull);
      expect(meta.containsKey('drawer_types'), isFalse);
      expect(await ds.drawerTypesSavedAt(), isNull);
    });
  });
}
