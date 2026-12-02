// [SWREQ-DATA-CACHE-001] [IEC 62304 §5.5]
// Yerel önbellek politikası (#347).
//
// Eskiden kabin dizaynı, çekmece slotları, gözler, çekmece tip/konfigürasyonları
// bir kez okunduktan sonra SÜRESİZ kullanılıyordu: `*_saved_at` yazılıyor ama
// hiç okunmuyordu. Manager'da dizayn değişirse kiosk eski geometriyle çekmece
// açmaya devam ediyordu. Artık her veri türünün bir politikası var:
//
//   Veri türü                                  Politika
//   İşlem verisi (stok, order, hasta)          Önbellek YOK — her zaman ağdan
//   Kabin geometrisi (slot, göz, mobil çekmece) [CacheTtl.geometry] tazelik + ağ yoksa bayat kopya
//   Referans veri (çekmece tipleri/konfigleri)  [CacheTtl.reference] tazelik + ağ yoksa bayat kopya
//
// Akış ([readThrough]):
//   1. forceRefresh değilse ve kopya [ttl]'den gençse → kopya.
//   2. Değilse ağdan çek → başarılıysa yaz ve dön.
//   3. Ağ başarısızsa ve kopya varsa → bayat kopya döner, WARN loglanır
//      (`cache.stale_used`, kopyanın yaşıyla). Kopya yoksa ağ hatası döner.
//
// Zaman damgaları sunucu saatiyle ([ServerClock]) tutulur; cihaz saati kaymış
// olsa da tazelik doğru hesaplanır.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

/// Tazelik süreleri.
abstract final class CacheTtl {
  /// Kabin geometrisi: manager'daki dizayn değişikliği en geç bu sürede kioska yansır.
  static const Duration geometry = Duration(minutes: 10);

  /// Nadiren değişen referans veri.
  static const Duration reference = Duration(hours: 24);
}

/// Önbellekten okunan değer ve yazıldığı an (sunucu saatiyle).
class CachedValue<T> {
  const CachedValue(this.value, this.savedAt);

  final T value;

  /// Bilinmiyorsa (eski sürümün yazdığı kayıt) null — bayat sayılır.
  final DateTime? savedAt;

  Duration? age({DateTime? now}) {
    final at = savedAt;
    if (at == null) return null;
    final d = (now ?? ServerClock.now()).difference(at);
    return d.isNegative ? Duration.zero : d;
  }

  bool isFresh(Duration ttl, {DateTime? now}) {
    final a = age(now: now);
    return a != null && a < ttl;
  }
}

/// Bellek içi önbellek; her girdi kendi zamanıyla tutulur ve [ttl] dolunca
/// kullanılmaz. Kioskta uygulama günlerce açık kaldığı için süresiz bellek
/// önbelleği de diskteki gibi bayatlar.
class MemoryCache<K, V> {
  MemoryCache(this.ttl);

  final Duration ttl;
  final Map<K, CachedValue<V>> _entries = {};

  V? get(K key, {DateTime? now}) {
    final e = _entries[key];
    if (e == null) return null;
    if (!e.isFresh(ttl, now: now)) {
      _entries.remove(key);
      return null;
    }
    return e.value;
  }

  void put(K key, V value, {DateTime? at}) => _entries[key] = CachedValue(value, at ?? ServerClock.now());

  void remove(K key) => _entries.remove(key);

  void clear() => _entries.clear();
}

/// Bayat kopya kullanıldığında çağrılır (loglama için).
typedef StaleUsed = void Function(Duration? age, Object error);

/// Bkz. dosya başı. [readCache] null dönerse kopya yok sayılır.
Future<Result<T>> readThrough<T>({
  required Future<CachedValue<T>?> Function() readCache,
  required Future<Result<T>> Function() fetch,
  required Future<void> Function(T value) writeCache,
  required Duration ttl,
  bool forceRefresh = false,
  StaleUsed? onStale,
}) async {
  CachedValue<T>? cached;
  if (!forceRefresh) {
    cached = await readCache();
    if (cached != null && cached.isFresh(ttl)) return Result.ok(cached.value);
  }

  final result = await fetch();
  return result.when(
    ok: (value) async {
      await writeCache(value);
      return Result.ok(value);
    },
    error: (error) async {
      // Zorla yenilemede çağıran taze veri ister; bayat kopyaya düşülmez.
      if (!forceRefresh && cached != null) {
        onStale?.call(cached.age(), error);
        return Result.ok(cached.value);
      }
      return Result.error(error);
    },
  );
}
