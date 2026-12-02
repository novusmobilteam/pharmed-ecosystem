// [SWREQ-DATA-CABIN-003] [IEC 62304 §5.5]
// Kabin verilerini Hive'da saklar ve okur.
// Serializasyon için mevcut DTO'ların toJson/fromJson metodları kullanılır.
// TypeAdapter yazılmaz — Map<String, dynamic> olarak saklanır.
//
// #347:
//   - Zaman damgaları sunucu saatiyle (ServerClock, UTC) yazılır; tazelik
//     CabinRepositoryImpl'de CacheTtl ile değerlendirilir.
//   - Şema sürümü ([schemaVersion]) meta kutusunda tutulur. Uyuşmazsa (DTO
//     biçimi değişti) dört kutu da ilk erişimde temizlenir ve veri ağdan gelir.
//   - Bozuk kayıt okunursa silinir, cache-miss sayılır (uygulama düşmez).
// Sınıf: Class B

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

abstract interface class ICabinLocalDataSource {
  Future<void> saveCabins(List<CabinDTO> cabins);
  Future<List<CabinDTO>?> readCabins();
  Future<DateTime?> cabinsSavedAt();
  Future<void> saveCabin(CabinDTO cabin);
  Future<CabinDTO?> readCabin(int cabinId);
  Future<DateTime?> cabinSavedAt(int cabinId);
  Future<void> clearCabin(int cabinId);

  Future<void> saveSlots(int cabinId, List<DrawerSlotDTO> slots);
  Future<List<DrawerSlotDTO>?> readSlots(int cabinId);
  Future<DateTime?> slotsSavedAt(int cabinId);

  Future<void> saveUnits(int slotId, List<DrawerUnitDTO> units);
  Future<List<DrawerUnitDTO>?> readUnits(int slotId);
  Future<DateTime?> unitsSavedAt(int slotId);
  Future<void> clearUnits(int slotId);

  Future<void> saveDrawerConfigs(List<DrawerConfigDTO> configs);
  Future<List<DrawerConfigDTO>?> readDrawerConfigs();
  Future<DateTime?> drawerConfigsSavedAt();
  Future<void> saveDrawerTypes(List<DrawerTypeDTO> types);
  Future<List<DrawerTypeDTO>?> readDrawerTypes();
  Future<DateTime?> drawerTypesSavedAt();

  Future<void> saveMobileDrawers(int cabinId, List<MobileDrawerSlotDTO> drawers);
  Future<List<MobileDrawerSlotDTO>?> readMobileDrawers(int cabinId);
  Future<DateTime?> mobileDrawersSavedAt(int cabinId);

  Future<void> clearCabins();
  Future<void> clearSlots(int cabinId);
  Future<void> clearAll();
  Future<void> clearMobileDrawers(int cabinId);
}

class CabinLocalDataSource implements ICabinLocalDataSource {
  // Box isimleri
  static const _cabinBoxName = 'cabin_cache';
  static const _slotBoxName = 'drawer_slot_cache';
  static const _unitBoxName = 'drawer_unit_cache';
  static const _metaBoxName = 'cabin_meta_cache';

  // Key'ler
  static const _cabinsKey = 'cabins';
  static const _cabinsSavedAtKey = 'cabins_saved_at';
  static const _drawerConfigsKey = 'drawer_configs';
  static const _drawerTypesKey = 'drawer_types';
  static const _drawerConfigsSavedAtKey = 'drawer_configs_saved_at';
  static const _drawerTypesSavedAtKey = 'drawer_types_saved_at';
  static const _schemaVersionKey = 'schema_version';

  /// Önbellek biçimi değişince artırılır; eski kayıtlar ilk erişimde silinir.
  /// 2: sunucu saatli zaman damgaları, tip/konfig zaman damgası (#347).
  static const int schemaVersion = 2;

  Future<void>? _schemaCheck;

  // Slot key'leri cabinId ile prefix'lenir
  static String _slotsKey(int cabinId) => 'slots_$cabinId';
  static String _slotsSavedAtKey(int cabinId) => 'slots_saved_at_$cabinId';
  static String _unitsKey(int slotId) => 'units_$slotId';
  static String _unitsSavedAtKey(int slotId) => 'units_saved_at_$slotId';
  static String _mobileDrawersKey(int cabinId) => 'mobile_drawers_$cabinId';
  static String _mobileDrawersSavedAtKey(int cabinId) => 'mobile_drawers_saved_at_$cabinId';
  static String _cabinKey(int cabinId) => 'cabin_$cabinId';
  static String _cabinSavedAtKey(int cabinId) => 'cabin_saved_at_$cabinId';

  Future<Box> _cabinBox() => _ready().then((_) => Hive.openBox(_cabinBoxName));
  Future<Box> _slotBox() => _ready().then((_) => Hive.openBox(_slotBoxName));
  Future<Box> _metaBox() => _ready().then((_) => Hive.openBox(_metaBoxName));
  Future<Box> _unitBox() => _ready().then((_) => Hive.openBox(_unitBoxName));

  /// İlk erişimde bir kez: şema sürümü uyuşmazsa bütün kabin kutularını temizle.
  Future<void> _ready() => _schemaCheck ??= _checkSchema();

  Future<void> _checkSchema() async {
    final meta = await Hive.openBox(_metaBoxName);
    if (meta.get(_schemaVersionKey) == schemaVersion) return;
    final boxes = await Future.wait([
      Hive.openBox(_cabinBoxName),
      Hive.openBox(_slotBoxName),
      Hive.openBox(_unitBoxName),
    ]);
    await Future.wait([for (final b in boxes) b.clear(), meta.clear()]);
    await meta.put(_schemaVersionKey, schemaVersion);
  }

  static String _now() => ServerClock.now().toUtc().toIso8601String();

  /// Bozuk kaydı güvenle çözer: hata olursa [onCorrupt] ile siler, null döner.
  static Future<T?> _decode<T>(Object? raw, T Function(Object decoded) parse, Future<void> Function() onCorrupt) async {
    if (raw == null) return null;
    try {
      return parse(raw is String ? jsonDecode(raw) : raw);
    } catch (_) {
      await onCorrupt();
      return null;
    }
  }

  @override
  Future<void> saveCabins(List<CabinDTO> cabins) async {
    final box = await _cabinBox();
    final encoded = cabins.map((c) => c.toJson()).toList();
    await box.put(_cabinsKey, jsonEncode(encoded));
    await box.put(_cabinsSavedAtKey, _now());
  }

  @override
  Future<List<CabinDTO>?> readCabins() async {
    final box = await _cabinBox();
    return _decode(
      box.get(_cabinsKey),
      (d) => (d as List).map((e) => CabinDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      () => box.deleteAll([_cabinsKey, _cabinsSavedAtKey]),
    );
  }

  @override
  Future<DateTime?> cabinsSavedAt() async {
    final box = await _cabinBox();
    final raw = box.get(_cabinsSavedAtKey) as String?;
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> saveCabin(CabinDTO cabin) async {
    final box = await _cabinBox();
    await box.put(_cabinKey(cabin.id!), jsonEncode(cabin.toJson()));
    await box.put(_cabinSavedAtKey(cabin.id!), _now());
  }

  @override
  Future<CabinDTO?> readCabin(int cabinId) async {
    final box = await _cabinBox();
    return _decode(
      box.get(_cabinKey(cabinId)),
      (d) => CabinDTO.fromJson(Map<String, dynamic>.from(d as Map)),
      () => box.deleteAll([_cabinKey(cabinId), _cabinSavedAtKey(cabinId)]),
    );
  }

  @override
  Future<DateTime?> cabinSavedAt(int cabinId) async {
    final box = await _cabinBox();
    final raw = box.get(_cabinSavedAtKey(cabinId));
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> clearCabin(int cabinId) async {
    final box = await _cabinBox();
    await box.delete(_cabinKey(cabinId));
    await box.delete(_cabinSavedAtKey(cabinId));
  }

  @override
  Future<void> saveMobileDrawers(int cabinId, List<MobileDrawerSlotDTO> drawers) async {
    final box = await _slotBox();
    final encoded = drawers.map((d) => d.toJson()).toList();
    await box.put(_mobileDrawersKey(cabinId), jsonEncode(encoded));
    await box.put(_mobileDrawersSavedAtKey(cabinId), _now());
  }

  @override
  Future<List<MobileDrawerSlotDTO>?> readMobileDrawers(int cabinId) async {
    final box = await _slotBox();
    return _decode(
      box.get(_mobileDrawersKey(cabinId)),
      (d) => (d as List).map((e) => MobileDrawerSlotDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      () => box.deleteAll([_mobileDrawersKey(cabinId), _mobileDrawersSavedAtKey(cabinId)]),
    );
  }

  @override
  Future<DateTime?> mobileDrawersSavedAt(int cabinId) async {
    final box = await _slotBox();
    final raw = box.get(_mobileDrawersSavedAtKey(cabinId)) as String?;
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  // ── Slot ───────────────────────────────────────────────────────

  @override
  Future<void> saveSlots(int cabinId, List<DrawerSlotDTO> slots) async {
    final box = await _slotBox();
    final encoded = slots.map((s) => s.toJson()).toList();
    await box.put(_slotsKey(cabinId), jsonEncode(encoded));
    await box.put(_slotsSavedAtKey(cabinId), _now());
  }

  @override
  Future<List<DrawerSlotDTO>?> readSlots(int cabinId) async {
    final box = await _slotBox();
    final raw = box.get(_slotsKey(cabinId)) as String?;
    if (raw == null) return null;

    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => DrawerSlotDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      // Cache bozuk/eski şemadan kalma (örn. DTO alanları migrasyon sonrası
      // değişmiş) — sessizce cache-miss'e düş, çağıran taraf remote'a gider.
      // Bozuk kaydı da sil ki bir daha aynı hatayı vermesin.
      await box.delete(_slotsKey(cabinId));
      await box.delete(_slotsSavedAtKey(cabinId));
      return null;
    }
  }

  @override
  Future<DateTime?> slotsSavedAt(int cabinId) async {
    final box = await _slotBox();
    final raw = box.get(_slotsSavedAtKey(cabinId)) as String?;
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  // ── Unit ───────────────────────────────────────────────────────
  @override
  Future<void> saveUnits(int slotId, List<DrawerUnitDTO> units) async {
    final box = await _unitBox();
    final encoded = units.map((u) => u.toJson()).toList();
    await box.put(_unitsKey(slotId), jsonEncode(encoded));
    await box.put(_unitsSavedAtKey(slotId), _now());
  }

  @override
  Future<List<DrawerUnitDTO>?> readUnits(int slotId) async {
    final box = await _unitBox();
    final raw = box.get(_unitsKey(slotId)) as String?;
    if (raw == null) return null;

    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => DrawerUnitDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      await box.delete(_unitsKey(slotId));
      await box.delete(_unitsSavedAtKey(slotId));
      return null;
    }
  }

  @override
  Future<DateTime?> unitsSavedAt(int slotId) async {
    final box = await _unitBox();
    final raw = box.get(_unitsSavedAtKey(slotId)) as String?;
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> clearUnits(int slotId) async {
    final box = await _unitBox();
    await box.delete(_unitsKey(slotId));
    await box.delete(_unitsSavedAtKey(slotId));
  }

  // ── Meta ───────────────────────────────────────────────────────

  @override
  Future<void> saveDrawerConfigs(List<DrawerConfigDTO> configs) async {
    final box = await _metaBox();
    final encoded = configs.map((c) => c.toJson()).toList();
    await box.put(_drawerConfigsKey, jsonEncode(encoded));
    await box.put(_drawerConfigsSavedAtKey, _now());
  }

  @override
  Future<List<DrawerConfigDTO>?> readDrawerConfigs() async {
    final box = await _metaBox();
    return _decode(
      box.get(_drawerConfigsKey),
      (d) => (d as List).map((e) => DrawerConfigDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      () => box.deleteAll([_drawerConfigsKey, _drawerConfigsSavedAtKey]),
    );
  }

  @override
  Future<DateTime?> drawerConfigsSavedAt() async {
    final box = await _metaBox();
    return DateTime.tryParse(box.get(_drawerConfigsSavedAtKey) as String? ?? '');
  }

  @override
  Future<void> saveDrawerTypes(List<DrawerTypeDTO> types) async {
    final box = await _metaBox();
    final encoded = types.map((t) => t.toJson()).toList();
    await box.put(_drawerTypesKey, jsonEncode(encoded));
    await box.put(_drawerTypesSavedAtKey, _now());
  }

  @override
  Future<List<DrawerTypeDTO>?> readDrawerTypes() async {
    final box = await _metaBox();
    return _decode(
      box.get(_drawerTypesKey),
      (d) => (d as List).map((e) => DrawerTypeDTO.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      () => box.deleteAll([_drawerTypesKey, _drawerTypesSavedAtKey]),
    );
  }

  @override
  Future<DateTime?> drawerTypesSavedAt() async {
    final box = await _metaBox();
    return DateTime.tryParse(box.get(_drawerTypesSavedAtKey) as String? ?? '');
  }

  // ── Temizlik ───────────────────────────────────────────────────

  @override
  Future<void> clearCabins() async {
    final box = await _cabinBox();
    await box.delete(_cabinsKey);
    await box.delete(_cabinsSavedAtKey);
  }

  @override
  Future<void> clearSlots(int cabinId) async {
    final box = await _slotBox();
    await box.delete(_slotsKey(cabinId));
    await box.delete(_slotsSavedAtKey(cabinId));
    await box.delete(_mobileDrawersKey(cabinId));
    await box.delete(_mobileDrawersSavedAtKey(cabinId));
  }

  @override
  Future<void> clearMobileDrawers(int cabinId) async {
    final box = await _slotBox();
    await box.delete(_mobileDrawersKey(cabinId));
    await box.delete(_mobileDrawersSavedAtKey(cabinId));
  }

  @override
  Future<void> clearAll() async {
    final cabinBox = await _cabinBox();
    final slotBox = await _slotBox();
    final unitBox = await _unitBox();
    final metaBox = await _metaBox();

    await Future.wait([cabinBox.clear(), slotBox.clear(), unitBox.clear(), metaBox.clear()]);
    await metaBox.put(_schemaVersionKey, schemaVersion);
  }
}
