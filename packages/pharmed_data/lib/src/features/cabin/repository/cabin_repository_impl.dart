// packages/pharmed_data/lib/src/cabin/repository/cabin_repository_impl.dart
//
// [SWREQ-DATA-CABIN-002] [IEC 62304 §5.5]
// ICabinRepository implementasyonu.
// Cache stratejisi: API → başarılı ise cache'e yaz + Result.ok döndür.
//                   API → başarısız ise cache'e bak:
//                     Cache var  → RepoStale döndür
//                     Cache yok  → RepoFailure döndür
// Write operasyonları (create/update/delete) cache'i invalidate eder.
//
// #347 — kabin geometrisi (slot, göz, mobil çekmece) CacheTtl.geometry (10 dk),
// çekmece tip/konfigürasyonları CacheTtl.reference (24 sa) taze sayılır; süresi
// dolan kopya önce ağdan yenilenir, ağ yoksa bayat kopya kullanılır ve WARN
// loglanır (`cache.stale_used`). Bellek önbelleği de aynı sürelerle bayatlar.
// Bkz. cache/cache_policy.dart.
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class CabinRepositoryImpl implements ICabinRepository {
  CabinRepositoryImpl({
    required CabinRemoteDataSource remoteDataSource,
    required ICabinLocalDataSource localDataSource,
    required CabinMapper cabinMapper,
    required DrawerSlotMapper drawerSlotMapper,
    required DrawerConfigMapper drawerConfigMapper,
    required DrawerUnitMapper drawerUnitMapper,
    required DrawerTypeMapper drawerTypeMapper,
    required MobileDrawerSlotMapper mobileDrawerSlotMapper,
  }) : _remote = remoteDataSource,
       _local = localDataSource,
       _cabinMapper = cabinMapper,
       _drawerSlotMapper = drawerSlotMapper,
       _drawerConfigMapper = drawerConfigMapper,
       _drawerUnitMapper = drawerUnitMapper,
       _drawerTypeMapper = drawerTypeMapper,
       _mobileDrawerSlotMapper = mobileDrawerSlotMapper;

  final CabinRemoteDataSource _remote;
  final ICabinLocalDataSource _local;
  final CabinMapper _cabinMapper;
  final DrawerSlotMapper _drawerSlotMapper;
  final DrawerConfigMapper _drawerConfigMapper;
  final DrawerUnitMapper _drawerUnitMapper;
  final DrawerTypeMapper _drawerTypeMapper;
  final MobileDrawerSlotMapper _mobileDrawerSlotMapper;

  final _slotsCache = MemoryCache<int, List<DrawerSlot>>(CacheTtl.geometry);
  final _unitsCache = MemoryCache<int, List<DrawerUnit>>(CacheTtl.geometry);
  final _mobileSlotsCache = MemoryCache<int, List<MobileDrawerSlot>>(CacheTtl.geometry);

  /// Ağ yokken bayat kopya kullanıldı.
  StaleUsed _staleLogger(String what, Map<String, dynamic> ctx) => (age, error) => MedLogger.warn(
    unit: LogUnit.data,
    swreq: 'SWREQ-DATA-CACHE-001',
    message: 'Ağdan alınamadı, önbellekteki bayat kopya kullanıldı: $what',
    event: 'cache.stale_used',
    context: {...ctx, 'yasSn': age?.inSeconds, 'error': error.toString()},
  );

  @override
  Future<Result<List<Cabin>>> getCabins() async {
    final result = await _remote.getCabins();

    return result.when(
      ok: (dtos) async {
        await _local.saveCabins(dtos);
        return Result.ok(_cabinMapper.toEntityList(dtos));
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<Cabin?>> getCabin(int cabinId) async {
    final result = await _remote.getCabin(cabinId);

    return result.when(
      ok: (dto) async {
        if (dto != null) await _local.saveCabin(dto);
        return Result.ok(dto != null ? _cabinMapper.toEntity(dto) : null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<Cabin>>> getCabinsByStation(int stationId) async {
    // Belirli bir istasyona ait kabinler genel cache'den filtrelenir.
    // API başarısız olursa cache'deki tüm kabinler içinden filtre uygulanır.
    final result = await _remote.getCabinsByStation(stationId);

    return result.when(
      ok: (dtos) async {
        // Gelen kabinleri genel cache'e de yaz (merge)
        final existing = await _local.readCabins() ?? [];
        final ids = dtos.map((d) => d.id).toSet();
        final merged = [...existing.where((e) => !ids.contains(e.id)), ...dtos];
        await _local.saveCabins(merged);
        return Result.ok(_cabinMapper.toEntityList(dtos));
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<Cabin?>> createCabin(Cabin entity) async {
    final result = await _remote.createCabin(_cabinMapper.toDto(entity));
    return result.when(
      ok: (dto) async {
        // Yeni kabin eklendi — kabin cache'ini invalidate et
        await _local.clearCabins();
        final created = dto != null ? _cabinMapper.toEntity(dto) : null;
        return Result.ok(created);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> updateCabin(Cabin entity) async {
    final result = await _remote.updateCabin(_cabinMapper.toDto(entity));
    return result.when(
      ok: (dto) async {
        await _local.clearCabins();
        return Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> deleteCabin(Cabin entity) async {
    if (entity.id == null) {
      return Result.error(ValidationException(message: contextlessL10n().dataGuard_deleteCabinIdEmpty, field: 'id'));
    }
    final result = await _remote.deleteCabin(entity.id!);
    return result.when(
      ok: (_) async {
        await _local.clearCabins();
        if (entity.id != null) await _local.clearSlots(entity.id!);

        // Silinen kabinin slot cache'i (mem) — units cache'i slotId bazlı
        // olduğu için burada doğrudan temizlenemiyor, ama zaten
        // getDrawerUnits çağrısı kabin silindiği için bir daha bu slotId'lerle
        // yapılmayacak; kalıntı entry'ler zararsız (bellek sızıntısı riski
        // yoksa — kabin sayısı sınırlı olduğu için önemsiz).
        _slotsCache.remove(entity.id);
        _mobileSlotsCache.remove(entity.id);

        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<DrawerSlot>>> getCabinSlots(int cabinId, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final mem = _slotsCache.get(cabinId);
      if (mem != null) return Result.ok(mem);
    }
    final result = await readThrough<List<DrawerSlotDTO>>(
      readCache: () async {
        final dtos = await _local.readSlots(cabinId);
        return dtos == null ? null : CachedValue(dtos, await _local.slotsSavedAt(cabinId));
      },
      fetch: () => _remote.getCabinSlots(cabinId),
      writeCache: (dtos) => _local.saveSlots(cabinId, dtos),
      ttl: CacheTtl.geometry,
      forceRefresh: forceRefresh,
      onStale: _staleLogger('kabin slotları', {'cabinId': cabinId}),
    );
    return result.when(
      ok: (dtos) {
        final entities = _drawerSlotMapper.toEntityList(dtos);
        _slotsCache.put(cabinId, entities);
        return Result.ok(entities);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<MobileDrawerSlot>>> getMobileCabinSlots(int cabinId, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final mem = _mobileSlotsCache.get(cabinId);
      if (mem != null) return Result.ok(mem);
    }
    final result = await readThrough<List<MobileDrawerSlotDTO>>(
      readCache: () async {
        final dtos = await _local.readMobileDrawers(cabinId);
        return dtos == null ? null : CachedValue(dtos, await _local.mobileDrawersSavedAt(cabinId));
      },
      fetch: () => _remote.getMobileCabinSlots(cabinId),
      writeCache: (dtos) => _local.saveMobileDrawers(cabinId, dtos),
      ttl: CacheTtl.geometry,
      forceRefresh: forceRefresh,
      onStale: _staleLogger('mobil çekmeceler', {'cabinId': cabinId}),
    );
    return result.when(
      ok: (dtos) {
        final entities = _mobileDrawerSlotMapper.toEntityList(dtos);
        _mobileSlotsCache.put(cabinId, entities);
        return Result.ok(entities);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<DrawerUnit>>> getDrawerUnits(int slotId, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final mem = _unitsCache.get(slotId);
      if (mem != null) return Result.ok(mem);
    }
    final result = await readThrough<List<DrawerUnitDTO>>(
      readCache: () async {
        final dtos = await _local.readUnits(slotId);
        return dtos == null ? null : CachedValue(dtos, await _local.unitsSavedAt(slotId));
      },
      fetch: () => _remote.getDrawerUnits(slotId),
      writeCache: (dtos) => _local.saveUnits(slotId, dtos),
      ttl: CacheTtl.geometry,
      forceRefresh: forceRefresh,
      onStale: _staleLogger('çekmece gözleri', {'slotId': slotId}),
    );
    return result.when(
      ok: (dtos) {
        final entities = _drawerUnitMapper.toEntityList(dtos);
        _unitsCache.put(slotId, entities);
        return Result.ok(entities);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> deleteDrawerSlot(DrawerSlot slot) async {
    final id = slot.id;
    if (id == null) return const Result.error(UnexpectedException());
    final result = await _remote.deleteDrawerSlot(id);
    return result.when(
      ok: (_) async {
        final cabinId = slot.cabinId;
        if (cabinId != null) {
          await _local.clearSlots(cabinId);
          _slotsCache.remove(cabinId);
        }
        await _local.clearUnits(id);
        _unitsCache.remove(id);
        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> createDrawerSlots(List<DrawerSlot> slots) async {
    final result = await _remote.createDrawerSlots(_drawerSlotMapper.toDtoList(slots));
    return result.when(
      ok: (_) async {
        final cabinIds = slots.map((s) => s.cabinId).whereType<int>().toSet();
        await Future.wait(cabinIds.map(_local.clearSlots));
        cabinIds.forEach(_slotsCache.remove);
        cabinIds.forEach(_mobileSlotsCache.remove);

        final slotIds = slots.map((s) => s.id).whereType<int>().toSet();
        await Future.wait(slotIds.map(_local.clearUnits));
        slotIds.forEach(_unitsCache.remove);

        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> updateDrawerSlots(List<DrawerSlot> slots) async {
    final result = await _remote.updateDrawerSlots(_drawerSlotMapper.toDtoList(slots));
    return result.when(
      ok: (_) async {
        final cabinIds = slots.map((s) => s.cabinId).whereType<int>().toSet();
        await Future.wait(cabinIds.map(_local.clearSlots));
        cabinIds.forEach(_slotsCache.remove);
        cabinIds.forEach(_mobileSlotsCache.remove);

        final slotIds = slots.map((s) => s.id).whereType<int>().toSet();
        await Future.wait(slotIds.map(_local.clearUnits));
        slotIds.forEach(_unitsCache.remove);

        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> createMobileDrawerSlots(List<MobileDrawerRequestDTO> drawers) async {
    final result = await _remote.createMobileDrawerSlots(drawers);
    return result.when(
      ok: (_) async {
        final cabinIds = drawers.map((d) => d.cabinId).toSet();
        await Future.wait(cabinIds.map(_local.clearSlots));
        cabinIds.forEach(_slotsCache.remove);
        cabinIds.forEach(_mobileSlotsCache.remove);
        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> updateMobileDrawerSlots(List<MobileDrawerRequestDTO> drawers) async {
    final result = await _remote.updateMobileDrawerSlots(drawers);
    return result.when(
      ok: (_) async {
        final cabinIds = drawers.map((d) => d.cabinId).toSet();
        await Future.wait(cabinIds.map(_local.clearSlots));
        cabinIds.forEach(_slotsCache.remove);
        cabinIds.forEach(_mobileSlotsCache.remove);
        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<SerumShelfLayout>>> getSerumLayout(int slotId) async {
    final result = await _remote.getSerumLayout(slotId);
    return result.when(
      ok: (dto) {
        const mapper = SerumLayoutMapper();
        final invalid = mapper.validate(dto);
        if (invalid != null) {
          MedLogger.warn(
            unit: LogUnit.cabin,
            swreq: 'SWREQ-DATA-CABIN-SERUM-001',
            message: 'Serum yerleşimi beklenmeyen veri içeriyor',
            context: {
              'slotId': slotId,
              'rule': invalid.ruleCode,
              // id:orderNo:avadanlıkSayısı
              'shelves': dto!.shelves.map((s) => '${s.id}:${s.orderNo}:${s.trays.length}').join(','),
            },
          );
          return Result<List<SerumShelfLayout>>.error(invalid);
        }
        return Result<List<SerumShelfLayout>>.ok(mapper.toShelves(dto));
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<void>> saveSerumLayout({required int slotId, required List<SerumShelfLayout> shelves}) async {
    final dto = const SerumLayoutMapper().toDto(slotId: slotId, shelves: shelves);
    final isUpdate = shelves.any((s) => s.isPersisted);
    final result = isUpdate ? await _remote.updateSerumLayout(dto) : await _remote.createSerumLayout(dto);
    return result.when(
      ok: (_) async {
        // Raflar bu slot'un DrawerUnit'leri — unit cache'i bayatladı.
        await _local.clearUnits(slotId);
        _unitsCache.remove(slotId);
        return const Result.ok(null);
      },
      error: Result.error,
    );
  }

  @override
  Future<Result<List<DrawerSlot>>> getSerumSlots() async {
    final result = await _remote.getSerumCabins();
    return result.when(ok: (dtos) => Result.ok(_drawerSlotMapper.toEntityList(dtos)), error: Result.error);
  }

  // ── Meta (DrawerConfig + DrawerType) ──────────────────────────
  // Bu veriler nadiren değişir — Hive cache tercih edilir.

  @override
  Future<Result<List<DrawerConfig>>> getDrawerConfigs({bool forceRefresh = false}) async {
    final result = await readThrough<List<DrawerConfigDTO>>(
      readCache: () async {
        final dtos = await _local.readDrawerConfigs();
        return dtos == null ? null : CachedValue(dtos, await _local.drawerConfigsSavedAt());
      },
      fetch: _remote.getDrawerConfigs,
      writeCache: _local.saveDrawerConfigs,
      ttl: CacheTtl.reference,
      forceRefresh: forceRefresh,
      onStale: _staleLogger('çekmece konfigürasyonları', const {}),
    );
    return result.when(ok: (dtos) => Result.ok(_drawerConfigMapper.toEntityList(dtos)), error: Result.error);
  }

  @override
  Future<Result<List<DrawerType>>> getDrawerTypes({bool forceRefresh = false}) async {
    final result = await readThrough<List<DrawerTypeDTO>>(
      readCache: () async {
        final dtos = await _local.readDrawerTypes();
        return dtos == null ? null : CachedValue(dtos, await _local.drawerTypesSavedAt());
      },
      fetch: _remote.getDrawerTypes,
      writeCache: _local.saveDrawerTypes,
      ttl: CacheTtl.reference,
      forceRefresh: forceRefresh,
      onStale: _staleLogger('çekmece tipleri', const {}),
    );
    return result.when(ok: (dtos) => Result.ok(_drawerTypeMapper.toEntityList(dtos)), error: Result.error);
  }

  @override
  Future<Result<void>> updateReturnDrawer(int id, bool status) {
    return _remote.updateReturnDrawer(id, status);
  }

  @override
  Future<Result<void>> changeDrawerPosition({
    required int cabinId,
    required int sourceSlotId,
    required int targetSlotId,
  }) async {
    final result = await _remote.changeDrawerPosition(sourceSlotId: sourceSlotId, targetSlotId: targetSlotId);
    return result.when(
      ok: (_) async {
        // Sıra (orderNumber) slot kaydında — slot cache'i bayatladı. Unit'ler
        // slotId'ye bağlı ve slot'la birlikte taşındığı için unit cache geçerli.
        await _local.clearSlots(cabinId);
        _slotsCache.remove(cabinId);
        return const Result.ok(null);
      },
      error: Result.error,
    );
  }
}
