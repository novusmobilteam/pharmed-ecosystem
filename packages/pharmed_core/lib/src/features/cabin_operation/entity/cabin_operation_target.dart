// [SWREQ-CORE-CABINOP-010] [IEC 62304 §5.5]
//
// Bir kabin işleminde (dolum/sayım/boşaltma/imha/alım) TEK BİR HEDEF: ya bir
// kübik çekmecenin tek gözü, ya da bir birim doz çekmecesinin gözleri.
// Kullanıcı girdilerini tutar ve kayda hazır olup olmadığına karar verir.
//
// Hangi alanların var olduğu [CabinOperationMode]'dan gelir. Tüm miktarlar
// ADET cinsindendir. Ölçü birimli ilaçta (#301) kayıttaki stok kesirli
// olabilir (3,6 = 3 tam + 1 açık şişe); kullanıcı ise her zaman ŞİŞE sayar:
//   - Sayım alanı fiziksel şişe sayısıyla başlar (3,6 → 4). Sayımın stoğa
//     etkisi [MedicineDoseConfig.censusResultOf] ile bulunur: eksik sayımda
//     ilk düşen açık şişedir (4 → 3,6, 3 → 3).
//   - Boşaltma/imhada girilen şişe adedine açık şişe her zaman dahildir
//     ([MedicineDoseConfig.removedQuantityOf]: 3,6'dan 3 şişe → 2,6).
//   - Backend'e giden değerler [backendCubicCount] / [backendStepCount] /
//     [backendCubicSecondary] / [backendStepSecondary] ile ml'ye çevrilir.
//
// Stok okuma kuralları:
//   - Kübik: pozitif miktarlı kayıtlar arasında EN ERKEN SKT.
//   - Birim doz: her kayıt `corpartmentNo`'suna göre göze düşer; aynı göze
//     birden fazla kayıt gelirse miktarlar toplanır, en erken SKT alınır.
//   - Miktarı sıfır olan kayıtların ve boş göz işaret tarihinin (2099)
//     SKT'si yok sayılır.
//
// Serum avadanlığı (atama cabinDrawerDetailId ile yapılmış) tek bir gözdür —
// kübikle aynı tek girişli yolu kullanır ([isKubik] true), çekmece tipi kübik
// olmasa da. Kilitli raftaysa [serumTray] kilit adresini taşır.
//
// Sayım alanı [countType]'a göre başlar: normal → kayıttaki stok, kör/yok →
// boş. Kayıttaki stok ayrıca [CabinOperationStepEntry.recordedQuantity]'de
// tutulur — çıkarma üst sınırı kullanıcının sayımına değil ona bakar.
//
// Dolumda kayıt yalnızca dolum miktarına bağlı değildir: sayım ya da SKT
// tek başına değiştirilmişse de hedef kaydedilir ([hasChanges]). Bunun için
// açılıştaki SKT de [CabinOperationStepEntry.recordedMiad] /
// [cubicRecordedMiad]'da tutulur.
//
// Saf domain — Flutter bağımsız.
//
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Backend'in boş göz için beklediği işaret tarihi — gerçek bir SKT değildir.
final DateTime kEmptyCellMiad = DateTime(2099, 12, 31);

bool _isMeaningfulMiad(DateTime? d) => d != null && d.year < kEmptyCellMiad.year;

DateTime? _earlier(DateTime? a, DateTime? b) {
  if (a == null) return b;
  if (b == null) return a;
  return b.isBefore(a) ? b : a;
}

/// Birim doz çekmecesinin tek bir gözünün girdisi.
class CabinOperationStepEntry {
  const CabinOperationStepEntry({
    this.countQuantity,
    this.secondaryQuantity,
    this.miadDate,
    this.recordedQuantity = 0,
    this.recordedMiad,
  });

  /// Kullanıcının sayımı. Kör sayımda / sayımsız ilaçta girilene kadar null.
  final double? countQuantity;

  /// İşleme özgü miktar — dolumda konulacak, boşaltma/imhada çıkarılacak,
  /// alımda alınacak (plandan, salt okunur).
  final double? secondaryQuantity;

  final DateTime? miadDate;

  /// Bu gözün kayıttaki stoğu (adet) — kullanıcı değiştiremez.
  final double recordedQuantity;

  /// Açılıştaki SKT (kayıttan) — kullanıcının değiştirip değiştirmediğini
  /// anlamak için.
  final DateTime? recordedMiad;

  CabinOperationStepEntry copyWith({
    double? countQuantity,
    double? secondaryQuantity,
    DateTime? miadDate,
    bool clearMiad = false,
  }) => CabinOperationStepEntry(
    countQuantity: countQuantity ?? this.countQuantity,
    secondaryQuantity: secondaryQuantity ?? this.secondaryQuantity,
    miadDate: clearMiad ? null : (miadDate ?? this.miadDate),
    recordedQuantity: recordedQuantity,
    recordedMiad: recordedMiad,
  );
}

class CabinOperationTarget implements DrawerJobTarget {
  CabinOperationTarget._({
    required this.mode,
    required this.assignment,
    required this.isKubik,
    required this.cubicCount,
    required this.cubicSecondary,
    required this.cubicMiad,
    required this.steps,
    required this.singleMiad,
    required this.countType,
    this.cubicRecordedMiad,
    this.plannedQuantity,
    this.sourceId,
    this.openUntilStep,
    this.activeStepIndexes,
    this.serumTray,
  });

  final CabinOperationMode mode;

  @override
  final MedicineAssignment assignment;

  /// Tek girişli hedef: kübik göz ya da serum avadanlığı.
  final bool isKubik;

  /// Kilitli serum rafındaki avadanlığın kilit adresi; diğer hedeflerde null.
  @override
  final SerumTrayAddress? serumTray;

  /// Kübik sayım. Kör sayımda / sayımsız ilaçta girilene kadar null.
  final double? cubicCount;
  final double cubicSecondary;
  final DateTime? cubicMiad;

  /// Kübik gözün açılıştaki SKT'si (kayıttan).
  final DateTime? cubicRecordedMiad;

  /// Birim doz gözleri (kübikte boş).
  final List<CabinOperationStepEntry> steps;

  /// Tek SKT modunda tüm gözlere uygulanan tarih; göz tarihi boşsa buna bakılır.
  final DateTime? singleMiad;

  /// Sayım tipi: normal (stoktan doldurulur), kör (boş başlar, girilmesi
  /// zorunlu), yok (sayım alanı gösterilmez). Alım dışında normalCount.
  final CountType countType;

  /// Dolum listesinde planlanan miktar (adet). Diğer akışlarda null.
  final double? plannedQuantity;

  /// Hedefin kaynak kaydı — dolum listesinde RefillListDetail.id, alımda
  /// reçete detay/kalem id'si. Notifier kaynak veriye bununla döner.
  final int? sourceId;

  /// Birim doz çekmecenin açılacağı en arka göz (1 tabanlı) — öndeki N göz
  /// açılır. Alımda FIFO güvenliği: planın ulaştığı gözden daha arkadaki
  /// (daha yeni) partilere erişilemez. Diğer işlemlerde null (tam açılır).
  final int? openUntilStep;

  /// İşleme dahil gözler (0 tabanlı). null → tüm gözler. Alımda yalnızca
  /// plandaki gözler — tablo, doğrulama ve kayıt bunlara bakar.
  final Set<int>? activeStepIndexes;

  @override
  int? get explicitTargetStep => openUntilStep;

  /// Al-Ver doğrulaması yalnızca alım ve iadede, raf (kilitli + Al-Ver açık)
  /// ve ilaç ayarının ikisi de açıksa yapılır. Beklenen adet hedefin tek
  /// girişli ikincil miktarıdır (alımda plan, iadede iade edilecek toplam).
  @override
  int? get takeGiveExpectedQuantity {
    if (!(serumTray?.isTakeGiveEnabled ?? false) || !isKubik) return null;
    if (mode != CabinOperationMode.intake && mode != CabinOperationMode.refund) return null;
    final medicine = assignment.medicine;
    if (medicine is! Drug || !medicine.isTakeGiveButtonActive) return null;
    return cubicSecondary.round();
  }

  /// Girdi olan aktif gözlerin fiziksel numaraları (1 tabanlı, panelin
  /// beklediği stepNo). Dolumda konulacak, boşaltmada çıkarılacak miktar
  /// girilmiş gözler. Kübikte boş.
  Set<int> get enteredStepNos => isKubik
      ? const {}
      : {
          for (final i in _activeIndexes)
            if (hasEntryAt(i)) i + 1,
        };

  bool isStepActive(int index) => activeStepIndexes?.contains(index) ?? true;

  Iterable<int> get _activeIndexes sync* {
    for (var i = 0; i < steps.length; i++) {
      if (isStepActive(i)) yield i;
    }
  }

  bool get showsCount => mode.hasCountField && countType != CountType.noCount;

  /// Kullanıcının bu hedefte girebileceği bir alan var mı (sayım, düzenlenebilir
  /// ikincil miktar ya da SKT). Yoksa giriş gövdesi çizilmez — iade.
  bool get hasEditableEntry => showsCount || (mode.hasSecondaryField && !mode.isSecondaryReadOnly) || mode.requiresMiad;

  factory CabinOperationTarget.fromAssignment(
    MedicineAssignment assignment,
    CabinOperationMode mode, {
    CountType countType = CountType.normalCount,
    double? plannedQuantity,
    int? sourceId,
  }) {
    assert(mode.usesEntryTarget, '$mode kabin işlem target\'ı kullanmaz');

    final drawerConfig = assignment.drawerUnit?.drawerSlot?.drawerConfig;
    // Serum avadanlığı tek bir göz — kübikle aynı tek girişli yol.
    final isKubik = (drawerConfig?.drawerType?.isKubik ?? false) || assignment.cabinDrawerDetailId != null;
    final stocks = assignment.stocks ?? const <CabinStock>[];

    // Kör sayımda ve sayımsız ilaçta kayıttaki miktar kullanıcıya önceden
    // gösterilmez — sayım alanı boş başlar.
    final prefillCount = countType == CountType.normalCount;

    // Sayım alanı şişe sayar: ölçü birimli ilaçta açık şişe de bir şişedir
    // (3,6 → 4). Ölçü birimsiz ilaçta kayıttaki miktar aynen.
    final medicine = assignment.medicine;
    double bottlesOf(double recorded) =>
        (medicine?.hasPieceMeasure ?? false) ? medicine!.physicalBottlesOf(recorded).toDouble() : recorded;

    if (isKubik) {
      DateTime? miad;
      for (final s in stocks) {
        if ((s.quantity ?? 0) > 0 && _isMeaningfulMiad(s.miadDate)) miad = _earlier(miad, s.miadDate);
      }
      return CabinOperationTarget._(
        mode: mode,
        assignment: assignment,
        isKubik: true,
        cubicCount: prefillCount ? bottlesOf(assignment.totalQuantity) : null,
        cubicSecondary: 0,
        cubicMiad: miad,
        cubicRecordedMiad: miad,
        steps: const [],
        singleMiad: miad,
        countType: countType,
        plannedQuantity: plannedQuantity,
        sourceId: sourceId,
      );
    }

    final stepCount = drawerConfig?.numberOfSteps ?? 0;
    final quantities = List<double>.filled(stepCount, 0);
    final miads = List<DateTime?>.filled(stepCount, null);

    for (final s in stocks) {
      final i = (s.corpartmentNo ?? 0) - 1;
      if (i < 0 || i >= stepCount) continue; // tutarsız/eski veri
      final qty = (s.quantity ?? 0).toDouble();
      quantities[i] += qty;
      if (qty > 0 && _isMeaningfulMiad(s.miadDate)) miads[i] = _earlier(miads[i], s.miadDate);
    }

    return CabinOperationTarget._(
      mode: mode,
      assignment: assignment,
      isKubik: false,
      cubicCount: null,
      cubicSecondary: 0,
      cubicMiad: null,
      steps: List.generate(
        stepCount,
        (i) => CabinOperationStepEntry(
          countQuantity: prefillCount ? bottlesOf(quantities[i]) : null,
          miadDate: miads[i],
          recordedQuantity: quantities[i],
          recordedMiad: miads[i],
        ),
      ),
      singleMiad: miads.fold<DateTime?>(null, _earlier),
      countType: countType,
      plannedQuantity: plannedQuantity,
      sourceId: sourceId,
    );
  }

  int get numberOfSteps => steps.length;

  /// Kayıttaki mevcut stok (adet).
  double get currentQuantity => assignment.totalQuantity;

  // ── Ölçü birimli ilaç: şişe hesabı ve backend değerleri (#301) ─────────

  Medicine? get _medicine => assignment.medicine;

  /// Girilen şişe adedini stoktan ÇIKARAN işlem (boşaltma, kabin imha).
  /// Açık şişe her zaman çıkarılana dahildir. Alım kendi planıyla çalışır.
  bool get removesBottles => mode == CabinOperationMode.unload || mode == CabinOperationMode.destruction;

  /// Sayımın stoğa etkisi (adet): sayım girilmediyse kayıttaki miktar.
  double _countedStock(double? count, double recorded) {
    if (count == null) return recorded;
    return _medicine?.censusResultOf(recorded, count) ?? count;
  }

  /// Çıkarmanın üzerinden hesaplandığı stok: sayım alanı varsa sayım sonucu.
  double _removalBase(double? count, double recorded) => showsCount ? _countedStock(count, recorded) : recorded;

  /// Girilen ikincil miktarın stok karşılığı (adet).
  double _secondaryEffect(double? count, double recorded, double secondary) {
    if (!removesBottles) return secondary;
    return _medicine?.removedQuantityOf(_removalBase(count, recorded), secondary) ?? secondary;
  }

  double _toBackend(double pieces) => _medicine?.toBackendQuantity(pieces) ?? pieces;

  /// Kübik sayımın backend değeri (ölçü birimli ilaçta ml). Sayım
  /// girilmediyse 0 — eski davranış.
  double get backendCubicCount => cubicCount == null ? 0 : _toBackend(_countedStock(cubicCount, currentQuantity));

  /// Kübik ikincil miktarın backend değeri (ölçü birimli ilaçta ml).
  double get backendCubicSecondary => _toBackend(_secondaryEffect(cubicCount, currentQuantity, cubicSecondary));

  /// Birim doz gözü sayımının backend değeri.
  double backendStepCount(int i) {
    final step = steps[i];
    if (step.countQuantity == null) return 0;
    return _toBackend(_countedStock(step.countQuantity, step.recordedQuantity));
  }

  /// Birim doz gözü ikincil miktarının backend değeri.
  double backendStepSecondary(int i) {
    final step = steps[i];
    return _toBackend(_secondaryEffect(step.countQuantity, step.recordedQuantity, step.secondaryQuantity ?? 0));
  }

  /// Kübik sayımın stoğa etkisi (adet; açık şişe kuralı uygulanmış).
  /// Sayım girilmediyse null. Alım kaydı sayımı buradan alır.
  double? get countedCubicStock => cubicCount == null ? null : _countedStock(cubicCount, currentQuantity);

  /// Birim doz gözü sayımının stoğa etkisi (adet). Sayım girilmediyse null.
  double? countedStepStock(int i) {
    final step = steps[i];
    return step.countQuantity == null ? null : _countedStock(step.countQuantity, step.recordedQuantity);
  }

  /// Boşaltma/imhada işleme dahil edilecek açık şişedeki miktar (ilacın
  /// biriminde, örn. 60 ml). Kullanıcıdan onay alınır; açık şişe yoksa 0.
  double get removedOpenBottleAmount {
    final medicine = _medicine;
    if (!removesBottles || medicine == null || !medicine.hasPieceMeasure) return 0;
    if (isKubik) {
      return cubicSecondary > 0 ? medicine.openBottleAmountOf(_removalBase(cubicCount, currentQuantity)) : 0;
    }
    var total = 0.0;
    for (final i in _activeIndexes) {
      final step = steps[i];
      if ((step.secondaryQuantity ?? 0) <= 0) continue;
      total += medicine.openBottleAmountOf(_removalBase(step.countQuantity, step.recordedQuantity));
    }
    return total;
  }

  /// Stoktan çıkarılabilecek en fazla şişe (adet). Ölçü birimli ilaçta açık
  /// şişe de bir şişedir (3,6 → 4).
  double _removalLimit(double base) {
    final medicine = _medicine;
    if (medicine == null || !medicine.hasPieceMeasure) return base;
    return medicine.physicalBottlesOf(base).toDouble();
  }

  double _entryValue(double? count, double? secondary) => (mode.hasSecondaryField ? secondary : count) ?? 0;

  bool hasEntryAt(int index) => _entryValue(steps[index].countQuantity, steps[index].secondaryQuantity) > 0;

  bool get hasEntry {
    if (isKubik) return _entryValue(cubicCount, cubicSecondary) > 0;
    return _activeIndexes.any(hasEntryAt);
  }

  // ── Dolumda sayım / SKT düzeltmesi ───────────────────────────────────

  /// Sayım + konulacak miktar + SKT birlikte giren işlem (dolum). Yalnızca bu
  /// modda sayım ya da SKT tek başına bir değişikliktir.
  bool get _tracksCorrections => mode.hasCountField && mode.hasSecondaryField && mode.requiresMiad;

  /// Sayım kayıttaki stoğu değiştiriyor mu. Ölçü birimli ilaçta 3,6'lık
  /// kayıtta 4 şişe saymak değişiklik değildir.
  bool _countChanged(double? count, double recorded) =>
      showsCount && count != null && (_countedStock(count, recorded) - recorded).abs() > 1e-6;

  bool _miadChanged(DateTime? current, DateTime? recorded) {
    final a = _isMeaningfulMiad(current) ? current : null;
    final b = _isMeaningfulMiad(recorded) ? recorded : null;
    if (a == null || b == null) return a != b;
    return a.year != b.year || a.month != b.month || a.day != b.day;
  }

  /// İşlemden sonra gözde kalacak miktar (sayım girilmediyse kayıttaki).
  double _resultingAt(int i) =>
      _countedStock(steps[i].countQuantity, steps[i].recordedQuantity) +
      (mode.hasSecondaryField ? (steps[i].secondaryQuantity ?? 0) : 0);

  double get _cubicResulting => _countedStock(cubicCount, currentQuantity) + (mode.hasSecondaryField ? cubicSecondary : 0);

  /// Sayım değişti ya da (gözde stok kalacakken) SKT değişti.
  bool _correctedAt(int i) {
    if (!_tracksCorrections) return false;
    if (_countChanged(steps[i].countQuantity, steps[i].recordedQuantity)) return true;
    return _resultingAt(i) > 0 && _miadChanged(steps[i].miadDate ?? singleMiad, steps[i].recordedMiad);
  }

  bool get _cubicCorrected {
    if (!_tracksCorrections) return false;
    if (_countChanged(cubicCount, currentQuantity)) return true;
    return _cubicResulting > 0 && _miadChanged(cubicMiad, cubicRecordedMiad);
  }

  /// Kaydedilecek bir değişiklik var mı: girilen miktar ya da (dolumda)
  /// tek başına değiştirilmiş sayım / SKT. false → bu hedef için istek atılmaz.
  bool get hasChanges {
    if (hasEntry) return true;
    if (isKubik) return _cubicCorrected;
    return _activeIndexes.any(_correctedAt);
  }

  /// Bu gözde SKT girilmesi zorunlu mu: miktar girilmiş ya da (dolumda)
  /// sayımı/SKT'si düzeltilmiş ve gözde stok kalacak.
  bool miadRequiredAt(int i) {
    if (!mode.requiresMiad || i < 0 || i >= steps.length) return false;
    if (hasEntryAt(i)) return true;
    return _correctedAt(i) && _resultingAt(i) > 0;
  }

  /// Hedefte SKT zorunlu mu (kübikte gözün, birim dozda herhangi bir gözün).
  bool get miadRequired {
    if (!mode.requiresMiad) return false;
    if (isKubik) return hasEntry || (_cubicCorrected && _cubicResulting > 0);
    return _activeIndexes.any(miadRequiredAt);
  }

  /// Kayda hazır mı:
  ///   1. SKT isteyen işlemlerde girdi olan her yerde geçerli ve GEÇMEMİŞ SKT
  ///      (backend'in kontrolüyle aynı kural).
  ///   2. Kör sayımda aktif her yerde sayım girilmiş olmalı.
  ///   3. Stoktan çıkaran işlemlerde KAYITTAKİ miktardan fazlası çıkarılamaz.
  bool get isValid {
    if (mode.requiresMiad) {
      if (isKubik) {
        if (_entryValue(cubicCount, cubicSecondary) > 0 && (cubicMiad == null || cubicMiad.isExpiredMiad)) {
          return false;
        }
        // Yalnızca sayım/SKT düzeltmesi: stok kalacaksa SKT olmalı; yeni
        // girilen SKT geçmiş olamaz (kayıttaki geçmiş SKT'ye dokunulmadıysa
        // sayım düzeltmesi engellenmez).
        if (_cubicCorrected && _cubicResulting > 0) {
          if (cubicMiad == null) return false;
          if (_miadChanged(cubicMiad, cubicRecordedMiad) && cubicMiad.isExpiredMiad) return false;
        }
      } else {
        for (final i in _activeIndexes) {
          final miad = steps[i].miadDate ?? singleMiad;
          if (hasEntryAt(i)) {
            if (miad == null || miad.isExpiredMiad) return false;
          } else if (miadRequiredAt(i)) {
            if (miad == null) return false;
            if (_miadChanged(miad, steps[i].recordedMiad) && miad.isExpiredMiad) return false;
          }
        }
      }
    }

    if (showsCount && countType == CountType.blindCount) {
      final missing = isKubik ? cubicCount == null : _activeIndexes.any((i) => steps[i].countQuantity == null);
      if (missing) return false;
    }

    if (mode.removesFromStock) {
      final exceeds = isKubik
          ? cubicSecondary > _removalLimit(currentQuantity) + 1e-6
          : _activeIndexes.any((i) => (steps[i].secondaryQuantity ?? 0) > _removalLimit(steps[i].recordedQuantity) + 1e-6);
      if (exceeds) return false;
    }

    return true;
  }

  // ── Değişiklikler ────────────────────────────────────────────────────

  CabinOperationTarget _copy({
    double? cubicCount,
    double? cubicSecondary,
    DateTime? cubicMiad,
    bool clearCubicMiad = false,
    List<CabinOperationStepEntry>? steps,
    DateTime? singleMiad,
    bool clearSingleMiad = false,
    int? openUntilStep,
    Set<int>? activeStepIndexes,
    SerumTrayAddress? serumTray,
  }) => CabinOperationTarget._(
    mode: mode,
    assignment: assignment,
    isKubik: isKubik,
    cubicCount: cubicCount ?? this.cubicCount,
    cubicSecondary: cubicSecondary ?? this.cubicSecondary,
    cubicMiad: clearCubicMiad ? null : (cubicMiad ?? this.cubicMiad),
    cubicRecordedMiad: cubicRecordedMiad,
    steps: steps ?? this.steps,
    singleMiad: clearSingleMiad ? null : (singleMiad ?? this.singleMiad),
    countType: countType,
    plannedQuantity: plannedQuantity,
    sourceId: sourceId,
    openUntilStep: openUntilStep ?? this.openUntilStep,
    activeStepIndexes: activeStepIndexes ?? this.activeStepIndexes,
    serumTray: serumTray ?? this.serumTray,
  );

  CabinOperationTarget withCubicCount(double v) => _copy(cubicCount: v);
  CabinOperationTarget withCubicSecondary(double v) => _copy(cubicSecondary: v);
  CabinOperationTarget withCubicMiad(DateTime? d) => _copy(cubicMiad: d, clearCubicMiad: d == null);

  /// Tek SKT modu: ortak tarihi tüm gözlere (boş olanlar dahil) yazar.
  CabinOperationTarget withSharedMiad(DateTime? d) => _copy(
    singleMiad: d,
    clearSingleMiad: d == null,
    steps: [for (final s in steps) s.copyWith(miadDate: d, clearMiad: d == null)],
  );

  CabinOperationTarget withStepCount(int i, double v) => _copyStep(i, (s) => s.copyWith(countQuantity: v));
  CabinOperationTarget withStepSecondary(int i, double v) => _copyStep(i, (s) => s.copyWith(secondaryQuantity: v));
  CabinOperationTarget withStepMiad(int i, DateTime? d) =>
      _copyStep(i, (s) => s.copyWith(miadDate: d, clearMiad: d == null));

  /// Alım planı: yalnızca [activeSteps] gözleri işleme dahil, çekmece
  /// [openUntilStep]'e kadar açılır.
  CabinOperationTarget withIntakePlan({required Set<int> activeSteps, required int openUntilStep}) =>
      _copy(activeStepIndexes: activeSteps, openUntilStep: openUntilStep);

  /// Kilitli serum rafındaki avadanlığın kilit adresini bağlar.
  CabinOperationTarget withSerumTray(SerumTrayAddress tray) => _copy(serumTray: tray);

  CabinOperationTarget _copyStep(int i, CabinOperationStepEntry Function(CabinOperationStepEntry) update) {
    if (i < 0 || i >= steps.length) return this;
    final next = List<CabinOperationStepEntry>.from(steps);
    next[i] = update(next[i]);
    return _copy(steps: next);
  }
}
