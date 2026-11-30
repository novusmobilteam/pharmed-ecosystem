import 'package:pharmed_core/pharmed_core.dart';
import 'package:flutter/material.dart' hide MaterialType;
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

part 'drug.dart';
part 'medical_consumable.dart';
part 'independent_material_service.dart';

/// Tek üst entity: ilaç da olabilir sarf da.
/// UI ve iş kuralları katmanında union gibi kullanman için 'when' sağlıyor.
sealed class Medicine extends Selectable {
  Medicine({required super.title, super.subtitle, super.id});

  bool get isDrug {
    final self = this;
    return self is Drug;
  }

  String? get name {
    final self = this;
    if (self is Drug) return self.name;
    if (self is MedicalConsumable) return self.name;
    return null;
  }

  String? get barcode {
    final self = this;
    if (self is Drug) return self.barcode;
    if (self is MedicalConsumable) return self.barcode;
    return null;
  }

  int? get type {
    final self = this;
    if (self is Drug) return 1;
    if (self is MedicalConsumable) return 2;
    return null;
  }

  String? get typeLabel {
    final self = this;
    if (self is Drug) return self.drugType?.name;
    if (self is MedicalConsumable) return self.materialType?.name;
    return null;
  }

  PurchaseType? get purchaseType {
    final self = this;
    if (self is Drug) return self.purchaseType;
    if (self is MedicalConsumable) return self.purchaseType;
    return null;
  }

  CountType? get countType {
    final self = this;
    if (self is Drug) return self.countType;
    if (self is MedicalConsumable) return self.countType;
    return null;
  }

  ReturnType? get returnType {
    final self = this;
    if (self is Drug) return self.returnType;
    if (self is MedicalConsumable) return self.returnType;
    return null;
  }

  PrescriptionType? get prescriptionType {
    final self = this;
    if (self is Drug) return self.prescriptionType;
    if (self is MedicalConsumable) return null;
    return null;
  }

  static Medicine? fromIdAndName({int? id, String? name, required bool isMaterial, String? barcode}) {
    // Eğer entity_barrel.dart'tan kaçınmak istiyorsak:
    if (isMaterial) {
      return Drug(id: id, name: name, barcode: barcode);
    } else {
      return MedicalConsumable(id: id, name: name, status: Status.active, barcode: barcode);
    }
  }

  String? get dailyMax {
    final self = this;
    if (self is Drug) return self.dailyMaxUsage.formatFractional;
    if (self is MedicalConsumable) return null;
    return null;
  }

  String? get collectNote {
    final self = this;
    if (self is Drug) return self.collectNote;
    if (self is MedicalConsumable) return null;
    return null;
  }

  T when<T>({required T Function(Drug drug) drug, required T Function(MedicalConsumable consumable) consumable}) {
    final self = this;

    if (self.runtimeType == Drug) {
      return drug(self as Drug);
    }
    if (self.runtimeType == MedicalConsumable) {
      return consumable(self as MedicalConsumable);
    }

    if (self is Drug) return drug(self);
    if (self is MedicalConsumable) return consumable(self);

    throw StateError('Unknown Medicine subtype: $runtimeType');
  }
}

/// Medicine için doz yapılandırması.
///
/// Uygulama genelinde doz hesaplama, gösterim ve adım mantığı
/// bu extension üzerinden yapılır. Notifier ve widget'larda
/// doğrudan Drug field'larına erişmek yerine bu extension kullanılır.
///
/// Üç senaryo:
/// 1. MedicalConsumable → her zaman Adet bazında
/// 2. Drug, isMeasureUnit = false → Adet bazında
/// 3. Drug, isMeasureUnit = true → PARÇALI ALINABİLEN ilaç (şurup vb.)
///
/// [SWREQ-CORE-MED-UNIT-001] Ölçü birimli ilaçta (#301):
///  • Backend stok ve atama eşiklerini (min/max/kritik) ml tutar; 1 adet = `dose` ml.
///  • Domain ve ekranlar ADET ile çalışır; stok kesirli olabilir (460 ml → 4,6 Adet).
///    Çevrim yalnızca sınırda yapılır: mapper okurken [fromBackendQuantity],
///    param/DTO yazarken [toBackendQuantity].
///  • Aynı anda en fazla bir açık şişe olur — stoğun kesirli kısmı ([openBottleOf]).
///  • Boşaltma/imha ve sayımda gözden çıkan ilk şişe her zaman açık şişedir
///    ([removedQuantityOf], [censusResultOf]).
extension MedicineDoseConfig on Medicine {
  /// true ise birim 'Adet' (lokalize edilmeli), false ise servis değeri
  bool get isUnitPiece {
    final self = this;
    if (self is! Drug) return true;
    if (self.isMeasureUnit) return true;
    return false;
  }

  /// Lokalizasyon gerektirmeyen servis taraflı birim adı.
  /// isUnitPiece true ise null döner — view context.l10n.common_unitPiece kullanır.
  String? get operationUnitRaw {
    final self = this;
    if (self is! Drug) return null;
    if (!self.isMeasureUnit) return null;
    return self.unitMeasure?.name;
  }

  // ---------------------------------------------------------------------------
  // Birim adı
  // ---------------------------------------------------------------------------

  String operationUnitLocalized(BuildContext context) {
    final self = this;
    if (self is! Drug) return context.l10n.common_defaultUnitFallback;
    if (!self.isMeasureUnit) return context.l10n.common_defaultUnitFallback;
    return self.unitMeasure?.name ?? context.l10n.common_defaultUnitFallback;
  }

  // ---------------------------------------------------------------------------
  // Reçete dozu
  // ---------------------------------------------------------------------------
  //
  // [SWREQ-CORE-MED-RX-001] Reçete kalemindeki `dosePiece` domain'de her zaman ADET'tir:
  //  • Ölçü birimsiz ilaç / sarf → kaç adet
  //  • Ölçü birimli ilaç (isMeasureUnit) → kaç ölçü birimi (doseMeasureUnit)
  //    Örn: ölçü birimi 20 ml, reçetede 40 ml isteniyorsa dosePiece = 2.
  // Backend ise ölçü birimli ilaçta ml tutar (40) — alım/fire ile aynı birim
  // (#301). Çevrim reçete mapper'larında: [prescriptionUnitsOf] /
  // [prescriptionAmountOf].

  /// Reçete dozunun birim etiketi.
  /// Ölçü birimli ilaçta "Adet × 100 ml", değilse "Adet".
  String prescriptionUnitLocalized(BuildContext context) {
    final piece = context.l10n.common_defaultUnitFallback;
    final self = this;
    if (self is! Drug || !self.isMeasureUnit) return piece;
    final measure = self.doseMeasureUnit;
    if (measure == null || measure <= 0) return piece;
    final label = self.unitMeasure?.name ?? '';
    return '$piece × ${measure.formatFractional} $label'.trim();
  }

  /// Reçete dozunun tam gösterimi: "1 Adet × 100 ml" / "2 Adet".
  String prescriptionDoseText(BuildContext context, num? dosePiece) =>
      '${dosePiece?.formatFractional ?? '-'} ${prescriptionUnitLocalized(context)}';

  /// Ölçü birimli ilaçta reçetedeki ölçü birimi (örn. 100 ml) tanımlıysa true.
  bool get hasPrescriptionMeasure {
    final self = this;
    return self is Drug && self.isMeasureUnit && (self.doseMeasureUnit ?? 0) > 0;
  }

  /// Reçete dozunun toplam miktarı ve birimi — ölçü birimli ilaçta
  /// `dosePiece × doseMeasureUnit` (örn. 2 → (value: "200", unit: "ml")).
  /// Ölçü birimsiz ilaçta / sarfta null; dar alanlarda "2 Adet × 100 ml"
  /// yerine toplam gösterilir, kırılım [prescriptionBreakdownText] ile verilir.
  ({String value, String unit})? prescriptionTotal(num? dosePiece) {
    final self = this;
    if (self is! Drug || !hasPrescriptionMeasure || dosePiece == null) return null;
    final total = dosePiece * self.doseMeasureUnit!;
    return (value: total.formatFractional, unit: self.unitMeasure?.name ?? '');
  }

  /// Ölçü birimli ilaçta reçete dozunun kırılımı: "2 × 100 ml". Değilse null.
  String? prescriptionBreakdownText(num? dosePiece) {
    final self = this;
    if (self is! Drug || !hasPrescriptionMeasure || dosePiece == null) return null;
    return '${dosePiece.formatFractional} × ${self.doseMeasureUnit!.formatFractional} ${self.unitMeasure?.name ?? ''}'
        .trim();
  }

  /// [SWREQ-CORE-MED-UNIT-001] Reçete dozunun backend (stok) birimindeki
  /// karşılığı: ölçü birimli ilaçta `dosePiece × doseMeasureUnit` ml
  /// (2 × 20 ml → 40); diğerlerinde adet aynen (#301).
  double prescriptionAmountOf(num dosePiece) {
    final self = this;
    if (self is Drug && hasPrescriptionMeasure) return _roundQuantity((dosePiece * self.doseMeasureUnit!).toDouble());
    return toBackendQuantity(dosePiece);
  }

  /// [prescriptionAmountOf]'ın tersi: backend'in reçete dozunu (ölçü birimli
  /// ilaçta ml) ölçü birimi adedine çevirir — 40 ml, 20 ml ölçü → 2. Reçete
  /// mapper'ları okurken kullanır (#301).
  double prescriptionUnitsOf(num? amount) {
    final v = (amount ?? 0).toDouble();
    final self = this;
    if (self is Drug && hasPrescriptionMeasure) return _roundQuantity(v / self.doseMeasureUnit!);
    return fromBackendQuantity(v);
  }

  /// Reçete dozunun stok adedi karşılığı: 2 × 20 ml, şişe 100 ml → 0,4.
  double prescriptionStockPiecesOf(num dosePiece) => fromBackendQuantity(prescriptionAmountOf(dosePiece));

  /// Stok adedinin kaç reçete ölçü birimine yettiği (aşağı yuvarlanır —
  /// yarım ölçü alınamaz): 3,6 Adet × 100 ml, ölçü 20 ml → 18. Ölçü birimsiz
  /// ilaçta / sarfta stok adedi aynen.
  double stockPrescriptionUnitsOf(num stockPieces) {
    final self = this;
    if (self is Drug && hasPrescriptionMeasure) {
      return (toBackendQuantity(stockPieces) / self.doseMeasureUnit! + _kQuantityEps).floorToDouble();
    }
    return stockPieces.toDouble();
  }

  /// Stok adedinin toplam hacmi ile gösterimi (stok 1 adet = `dose`):
  /// ölçü birimli ilaçta "100 ml", değilse null.
  String? stockTotalText(num? pieces) {
    final self = this;
    if (self is! Drug || !hasPieceMeasure || pieces == null) return null;
    return '${(pieces * fillingMultiplier).formatFractional} ${self.doseUnit?.name ?? 'ml'}';
  }

  // ---------------------------------------------------------------------------
  // Dolum çarpanı
  // ---------------------------------------------------------------------------

  /// 1 adetin backend karşılığı: ölçü birimli ilaçta `dose` (örn. 100 ml), değilse 1.
  ///
  /// Örnek: kullanıcı 3 adet girdiyse → 3 × 100ml = 300ml backend'e gönderilir.
  double get fillingMultiplier {
    final self = this;
    if (self is! Drug) return 1.0;
    if (!self.isMeasureUnit) return 1.0;
    return self.dose?.toDouble() ?? 1.0;
  }

  // ---------------------------------------------------------------------------
  // Backend çevrimi (#301)
  // ---------------------------------------------------------------------------

  /// Backend miktarını (ölçü birimli ilaçta ml) adete çevirir. Kesirli olabilir:
  /// 460 ml → 4,6. Ölçü birimsiz ilaçta / sarfta değer aynen döner.
  double fromBackendQuantity(num? value) {
    final v = (value ?? 0).toDouble();
    if (!hasPieceMeasure) return v;
    return _roundQuantity(v / fillingMultiplier);
  }

  /// Adet miktarını backend birimine (ölçü birimli ilaçta ml) çevirir: 4,6 → 460.
  double toBackendQuantity(num? pieces) {
    final p = (pieces ?? 0).toDouble();
    if (!hasPieceMeasure) return p;
    return _roundQuantity(p * fillingMultiplier);
  }

  // ---------------------------------------------------------------------------
  // Şişe hesabı (#301) — tüm değerler ADET; ölçü birimsiz ilaçta stok tam
  // sayı olduğundan açık şişe hiç oluşmaz ve formüller düz adete iner.
  // ---------------------------------------------------------------------------

  /// Stoktaki tam şişe sayısı: 3,6 → 3.
  int fullBottlesOf(num stock) => (stock.toDouble() + _kQuantityEps).floor();

  /// Açık şişede kalan miktar (adet): 3,6 → 0,6. Açık şişe yoksa 0.
  double openBottleOf(num stock) {
    if (!hasPieceMeasure) return 0;
    final open = stock.toDouble() - fullBottlesOf(stock);
    return open < _kQuantityEps ? 0 : _roundQuantity(open);
  }

  /// Açık şişede kalan miktar, ilacın kendi biriminde (ml): 3,6 → 60.
  double openBottleAmountOf(num stock) => _roundQuantity(openBottleOf(stock) * fillingMultiplier);

  /// Kabindeki fiziksel şişe sayısı (açık şişe dahil): 3,6 → 4.
  int physicalBottlesOf(num stock) => fullBottlesOf(stock) + (openBottleOf(stock) > 0 ? 1 : 0);

  /// Sayım sonucu stok (adet). Kullanıcı şişe sayar, açık şişedeki miktarı
  /// sayamaz; eksik sayımda gözden çıkan ilk şişe açık şişedir.
  /// Kayıt 3,6 iken: 4 → 3,6 (değişmez), 3 → 3, 5 → 4,6.
  double censusResultOf(num recorded, num counted) {
    final n = counted.toDouble();
    if (!hasPieceMeasure || n <= 0) return n < 0 ? 0.0 : n;
    final open = openBottleOf(recorded);
    if (open > 0 && n > fullBottlesOf(recorded)) return _roundQuantity(open + n - 1);
    return n;
  }

  /// [bottles] şişe çıkarıldığında (boşaltma/imha) stoktan düşecek miktar
  /// (adet). Açık şişe her zaman dahildir: stok 3,6 iken 3 şişe → 0,6 + 2 = 2,6.
  double removedQuantityOf(num stock, num bottles) {
    final n = bottles.toDouble();
    if (!hasPieceMeasure || n <= 0) return n < 0 ? 0.0 : n;
    final open = openBottleOf(stock);
    if (open > 0) return _roundQuantity(open + n - 1);
    return n;
  }

  /// Stok gösterimi: ölçü birimli ilaçta "360 ml (3,6 Adet)", değilse "4 Adet".
  String stockLabel(num? pieces) {
    final p = (pieces ?? 0).toDouble();
    final self = this;
    if (self is Drug && hasPieceMeasure) {
      return contextlessL10n().common_stockWithMeasure(
        toBackendQuantity(p).formatFractional,
        self.doseUnit?.name ?? 'ml',
        p.formatFractional,
      );
    }
    return contextlessL10n().common_quantityPieces(p.formatFractional);
  }

  /// Backend'in ham miktarının gösterimi — mapper'dan geçmeyen rapor/hareket
  /// kayıtları için: ölçü birimli ilaçta 360 → "360 ml (3.6 Adet)", değilse
  /// "4 Adet" (#301).
  String backendQuantityLabel(num? amount) => stockLabel(fromBackendQuantity(amount));

  /// Alınan/verilen miktarın gösterimi (hareket, fiş) — backend'in ham
  /// değerinden: ölçü birimli ilaçta yalnızca hacim, 40 → "40 ml"; değilse
  /// "2 Adet" (#301).
  String dispensedQuantityLabel(num? amount) {
    final self = this;
    if (self is Drug && hasPieceMeasure) return '${(amount ?? 0).formatFractional} ${self.doseUnit?.name ?? 'ml'}';
    return contextlessL10n().common_quantityPieces((amount ?? 0).formatFractional);
  }

  bool get canRefundable {
    final self = this;
    if (self is MedicalConsumable) return false;
    if (self is Drug) {
      if (self.returnType == ReturnType.nonRefundable || self.isMeasureUnit) {
        return false;
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Kutu adedi
  // ---------------------------------------------------------------------------

  /// Alınan/iade edilen ADET miktarını karekod okutulacak KUTU adedine çevirir.
  ///
  /// Ölçü birimli ilaç parça parça alınır — şişe kabinden çıkmaz, içinden
  /// alınır; karekod okutulmaz, 0 döner (#301). Diğerlerinde kısmi kutu
  /// yukarı yuvarlanır; kayan nokta artığı (4.0000001 → 5) epsilon ile
  /// engellenir.
  int boxCountOf(num amount) {
    if (hasPieceMeasure) return 0;
    final boxes = amount.toDouble();
    return (boxes - 1e-6).ceil().clamp(0, 1 << 31);
  }

  /// Ölçü birimli ilaçta 1 adetin hacmi (örn. 100 ml) tanımlıysa true.
  /// Tüm "Adet × 100 ml" gösterimleri bu koşulu kullanır.
  bool get hasPieceMeasure {
    final self = this;
    return self is Drug && self.isMeasureUnit && fillingMultiplier > 1;
  }

  /// Sayıdan bağımsız birim etiketi.
  /// Ölçü birimli ilaçta "Adet × 100 ml", diğerlerinde "Adet".
  String get pieceUnitLabel {
    final self = this;
    if (self is Drug && hasPieceMeasure) {
      return contextlessL10n().common_unitWithMeasure(fillingMultiplier.formatFractional, self.doseUnit?.name ?? 'ml');
    }
    return contextlessL10n().common_defaultUnitFallback;
  }
}

/// Kayan nokta artıkları için tolerans (4,6 × 100 = 459,99999999999994).
const double _kQuantityEps = 1e-6;

/// Miktarı 6 ondalığa yuvarlar — çevrimlerde kayan nokta artığını temizler.
double _roundQuantity(double v) => (v * 1e6).roundToDouble() / 1e6;
