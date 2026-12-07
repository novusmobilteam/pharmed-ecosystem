// [SWREQ-CORE-CABIN-SERUM-001] [IEC 62304 §5.5]
// Serum kabini raf yerleşimi (kullanıcı tanımlı, karttan taranmaz).
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// Serum kabinindeki tek bir rafın yerleşimi.
///
/// HİYERARŞİ (API ile birebir):
///   Serum kabini   → DrawerSlot  (`cabinDesignId`)
///   Raf (1-3)      → DrawerUnit  (`cabinDrawrs[]`, kilit = `toolType`)
///   Avadanlık      → DrawerCell  (`cabinDrawrDetails[]`, boyut = `toolSize`)
///
/// SIRA KURALI: [trays] SOLDAN SAĞA fiziksel sıradadır — ilk avadanlık en
/// soldadır, `stepNo = index + 1` (#436; 07.12.2026'dan önce sağdan solaydı). Port numarası client'ta tutulmaz; backend üretir.
class SerumShelfLayout {
  const SerumShelfLayout({
    this.id,
    required this.orderNo,
    this.lockType = SerumShelfLockType.unlocked,
    this.trays = const [],
    this.isTakeGiveEnabled = false,
  });

  /// Sabit raf sayısı — serum kabininde her zaman 3 raf vardır.
  static const int shelfCount = 3;

  /// Bir rafın toplam alan kapasitesi.
  static const int totalArea = 8;

  /// Boş (kayıtsız, kilitsiz, avadanlıksız) 3 raf. Raf 1 en üst raftır.
  static List<SerumShelfLayout> emptyShelves() =>
      List.generate(shelfCount, (i) => SerumShelfLayout(orderNo: i + 1), growable: false);

  /// Kayıtlı raflarda DrawerUnit.id; henüz kaydedilmemişse null.
  final int? id;

  /// 1..3 — Raf 1 en üst raf.
  final int orderNo;
  final SerumShelfLockType lockType;
  final List<SerumTray> trays;

  /// "Al-Ver butonu aktif mi?" — kilit kartındaki Al-Ver tuşlarıyla miktar
  /// doğrulaması (alım/iade). Tuşlar kilit kartında olduğundan YALNIZCA
  /// kilitli rafta anlamlıdır — bkz. [isTakeGiveVerified].
  final bool isTakeGiveEnabled;

  /// Al-Ver doğrulaması bu rafta gerçekten uygulanır mı (kilitli + açık).
  bool get isTakeGiveVerified => isLocked && isTakeGiveEnabled;

  bool get isLocked => lockType.isLocked;

  /// Raf avadanlıksız "Açık Raf" mı (tek `openShelf` kaydı). Açık rafta
  /// avadanlık eklenmez, kilit ve Al-Ver kullanılmaz; birden çok ilaç atanabilir.
  bool get isOpenShelf => trays.any((t) => t.size.isOpenShelf);

  /// Bu raftaki avadanlıklara birden çok ilaç atanabilir mi: Açık Raf ve
  /// kilitsiz raftaki her avadanlık. Kilitli rafta kilit kartı avadanlığı tek
  /// başına açar ve Al-Ver miktarı avadanlık bazında doğrular — tek ilaç.
  ///
  /// [#309] Kilitsiz raftaki avadanlıklar artık gözlere bölünür ve her gözde
  /// tek ilaç olur; birden çok ilaç yalnızca Açık Raf'ta kalır.
  bool get allowsMultipleMedicines => isOpenShelf;

  /// Bu raftaki avadanlıklar önden arkaya bölmelere ayrılabilir mi (#309):
  /// yalnızca kilitsiz, avadanlıklı raf. Kilitli rafta kilit kartı ve Al-Ver
  /// avadanlık bazındadır; Açık Raf'ta avadanlık yoktur.
  bool get supportsCompartments => !isOpenShelf && !isLocked;

  bool get isPersisted => id != null;
  int get usedArea => trays.fold(0, (sum, t) => sum + t.size.areaSize);
  int get remainingArea => totalArea - usedArea;
  bool canAdd(SerumTraySize size) => !isOpenShelf && !size.isOpenShelf && remainingArea >= size.areaSize;

  /// Rafı Açık Raf'a çevirir: avadanlıklar kalkar, tüm rafı kaplayan tek
  /// kayıt eklenir; kilit ve Al-Ver kapanır. Zaten açık rafsa aynen döner.
  SerumShelfLayout toOpenShelf() => isOpenShelf
      ? this
      : copyWith(
          lockType: SerumShelfLockType.unlocked,
          isTakeGiveEnabled: false,
          trays: const [SerumTray(size: SerumTraySize.openShelf)],
        );

  /// Açık Raf'ı avadanlıklı (boş) rafa çevirir. Zaten avadanlıklıysa aynen döner.
  SerumShelfLayout toTrayShelf() => isOpenShelf ? copyWith(trays: const []) : this;

  /// Kilit durumunu değiştirir. Kilitlenen rafta Al-Ver korunur ve
  /// avadanlıkların bölmeleri kalkar (tek bölme); kilit kalkınca Al-Ver
  /// kapanır (tuşlar kilit kartında).
  SerumShelfLayout withLock(bool locked) => copyWith(
    lockType: locked ? SerumShelfLockType.locked : SerumShelfLockType.unlocked,
    isTakeGiveEnabled: locked ? null : false,
    trays: locked ? [for (final t in trays) t.withCompartments(1)] : null,
  );

  /// [index]'teki avadanlığın bölme sayısını değiştirir (sınırlar içinde).
  /// Bölme desteklemeyen rafta ya da geçersiz index'te aynen döner.
  SerumShelfLayout withTrayCompartments(int index, int count) {
    if (!supportsCompartments || index < 0 || index >= trays.length) return this;
    final updated = [...trays];
    updated[index] = updated[index].withCompartments(count);
    return copyWith(trays: updated);
  }

  SerumShelfLayout copyWith({SerumShelfLockType? lockType, List<SerumTray>? trays, bool? isTakeGiveEnabled}) =>
      SerumShelfLayout(
        id: id,
        orderNo: orderNo,
        lockType: lockType ?? this.lockType,
        trays: trays ?? this.trays,
        isTakeGiveEnabled: isTakeGiveEnabled ?? this.isTakeGiveEnabled,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SerumShelfLayout &&
          other.id == id &&
          other.orderNo == orderNo &&
          other.lockType == lockType &&
          other.isTakeGiveEnabled == isTakeGiveEnabled &&
          const ListEquality<SerumTray>().equals(other.trays, trays);

  @override
  int get hashCode => Object.hash(id, orderNo, lockType, isTakeGiveEnabled, Object.hashAll(trays));

  @override
  String toString() => 'SerumShelfLayout(id: $id, order: $orderNo, lock: ${lockType.name}, takeGive: $isTakeGiveEnabled, trays: $trays)';
}

/// Raftaki tek avadanlık. Sırası, içinde bulunduğu listedeki konumudur.
///
/// BÖLMELER (#309): kilitsiz raftaki avadanlık, birim doz çekmecedeki gibi
/// önden arkaya bölmelere ([compartments]) ayrılır; her bölmede tek ilaç
/// olur. Bölme 1 (`stepNo = 1`) en öndeki (kullanıcıya en yakın) bölmedir.
/// Bölmesiz avadanlık tek bölmelidir — servise de tek elemanla gider.
class SerumTray {
  const SerumTray({this.id, required this.size, this.compartments = const []});

  /// Bir avadanlığın alabileceği en az / en çok bölme sayısı.
  static const int minCompartments = 1;
  static const int maxCompartments = 8;

  /// Kayıtlı avadanlıkta DrawerCell.id; yeni eklenmişse null.
  final int? id;
  final SerumTraySize size;

  /// Önden arkaya bölmeler (sırası = stepNo - 1). Boş liste tek ve
  /// kayıtsız bölme demektir — bkz. [effectiveCompartments].
  final List<SerumTrayCompartment> compartments;

  /// Her zaman en az bir elemanlı bölme listesi.
  List<SerumTrayCompartment> get effectiveCompartments =>
      compartments.isEmpty ? const [SerumTrayCompartment()] : compartments;

  int get compartmentCount => effectiveCompartments.length;

  bool get hasCompartments => compartmentCount > 1;

  /// Avadanlığa ait tüm hücre id'leri: avadanlığın kendisi ve gözleri.
  /// Gözler de servis tarafında cabinDrawrDetail kaydıdır (avadanlığın
  /// çocuğu); atama göz id'siyle (cabinDrawerDetailId) yapılır.
  Set<int> get cellIds => {?id, for (final c in compartments) ?c.id};

  /// [cellId] bu avadanlığın ya da gözlerinden birinin id'si mi.
  bool ownsCell(int cellId) => cellId == id || compartments.any((c) => c.id == cellId);

  /// [cellId]'li gözün numarası (1 en ön). Avadanlığın kendi id'siyse ya
  /// da bu avadanlığa ait değilse null.
  int? compartmentNoOf(int cellId) {
    final i = compartments.indexWhere((c) => c.id == cellId);
    return i == -1 ? null : i + 1;
  }

  /// [compartmentNo]'lu gözün atama hücresi (cabinDrawerDetailId). Göz
  /// kayıtlı değilse, tek gözlü avadanlıkta avadanlığın kendi id'sine düşer
  /// (gözler gelmeden yapılmış eski atamalar); yoksa null.
  int? cellIdOf(int compartmentNo) {
    final compartmentId = compartments.elementAtOrNull(compartmentNo - 1)?.id;
    if (compartmentId != null) return compartmentId;
    return compartmentCount == 1 && compartmentNo == 1 ? id : null;
  }

  /// Bölme numaraları, önden arkaya: 1..[compartmentCount].
  Iterable<int> get compartmentNos => Iterable.generate(compartmentCount, (i) => i + 1);

  /// Bölme sayısını [count]'a getirir (sınırlar içinde). Öndeki mevcut
  /// bölmeler id'leriyle korunur; artan bölmeler arkaya kayıtsız eklenir,
  /// azalan bölmeler arkadan silinir.
  SerumTray withCompartments(int count) {
    final target = count.clamp(minCompartments, maxCompartments);
    final current = effectiveCompartments;
    return SerumTray(
      id: id,
      size: size,
      compartments: [
        for (var i = 0; i < target; i++) i < current.length ? current[i] : const SerumTrayCompartment(),
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SerumTray &&
          other.id == id &&
          other.size == size &&
          const ListEquality<SerumTrayCompartment>().equals(other.effectiveCompartments, effectiveCompartments);

  @override
  int get hashCode => Object.hash(id, size, Object.hashAll(effectiveCompartments));

  @override
  String toString() => 'SerumTray(id: $id, ${size.name}, compartments: $compartmentCount)';
}

/// Avadanlıktaki tek bölme. Sırası, avadanlıktaki listede konumudur.
class SerumTrayCompartment {
  const SerumTrayCompartment({this.id});

  /// Kayıtlı bölmede id; yeni eklenmişse null.
  final int? id;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SerumTrayCompartment && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SerumTrayCompartment(id: $id)';
}
