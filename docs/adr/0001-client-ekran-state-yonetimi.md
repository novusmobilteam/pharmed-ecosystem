# ADR 0001 — Client ekran state yönetimi

- **Durum:** Kabul edildi (02.12.2026)
- **Issue:** #353
- **Kapsam:** `apps/pharmed-client` ekran (feature) notifier'ları. Manager zaten Provider + ChangeNotifier kullanıyor; değişmiyor.

## Bağlam

Client'ta iki kalıp yan yana:

| Kalıp | Nerede | Sayı |
| --- | --- | --- |
| `ChangeNotifier` + `ApiRequestMixin` + `OperationKey`, Riverpod `ChangeNotifierProvider` ile sunulur | Master kabin ekranları (dolum, sayım, alım, iade, imha, fire, boşaltma — selection/execution ikilisi), dashboard, listeler, kabin dizaynı, parmak izi | 41 |
| Riverpod `Notifier<State>` + immutable state (`copyWith`) | Mobil kabin ekranları, ilaç/yatak atama, arıza, kurulum sihirbazı, auth, ayarlar, donanım oturumları | 30 |

Yeni bir ekranın hangi kalıpla yazılacağı belirsizdi; aynı işin master ve mobil sürümleri farklı kalıplarla yazıldığı için hata kurtarma, loglama ve test yaklaşımı da ayrıştı.

## Karar

**Yeni ekranlar `ChangeNotifier` + `ApiRequestMixin` ile yazılır.** Riverpod yalnızca bağımlılık enjeksiyonu ve yaşam döngüsü içindir.

```dart
final xxxNotifierProvider = ChangeNotifierProvider.autoDispose<XxxNotifier>((ref) {
  return XxxNotifier(getThing: ref.read(getThingUseCaseProvider));
});

class XxxNotifier extends ChangeNotifier with ApiRequestMixin {
  XxxNotifier({required GetThingUseCase getThing}) : _getThing = getThing;

  final GetThingUseCase _getThing;
  final OperationKey fetchOp = const OperationKey.fetch();

  List<Thing> _items = [];
  List<Thing> get items => _items;

  Future<void> load() => execute(
    fetchOp,
    operation: _getThing.call,
    onData: (items) => _items = items,
  );
}
```

Kurallar:

1. Use case'ler kurucudan verilir (`ref.read(...UseCaseProvider)`); notifier `Ref` tutmaz. Böylece notifier saf Dart sınıfıdır ve sahte use case'le test edilir.
2. Her servis çağrısı `execute(OperationKey, …)` ile yapılır. Yükleniyor / hata / başarı durumu, MedLogger kaydı ve kural reddi (`setFailed(rule: …)`) mixin'den gelir; ekran `isLoading(op)`, `message(op)` okur.
3. Alanlar private, dışarıya getter. Durum değişince `notifyListeners()` (mixin'in `execute`/`set*` metodları zaten çağırır).
4. Provider `autoDispose`; ekran kapanınca notifier ve açık işlem akışı (`MedLogger.endFlow`) kapanır.
5. Çok fazlı ekranlar (master işlemler) iki notifier'a bölünür: **selection** (veri çekme, seçim, kuyruk hazırlama) ve **execution** (donanım kuyruğu, `CabinDrawerQueueMixin`). Bkz. master-cabin-operations.
6. Widget'ta `ref.watch(xxxNotifierProvider)` tüm notifier'ı dinler; sık değişen büyük ekranlarda `ref.watch(provider.select((n) => n.alan))` kullanılır.

### İstisnalar — Riverpod `Notifier` kalır

Ekran değil, uygulama ya da donanım düzeyinde paylaşılan durumlar Riverpod `Notifier` olarak kalır; bunlar başka provider'lar tarafından izlenir ve immutable state burada değer katar:

- Oturum ve uygulama: `AuthNotifier`, `SessionCountdownNotifier`, `AppSetupNotifier`, `SettingsNotifier`
- Donanım oturumları: `CabinConnectionNotifier`, `CabinSensorNotifier`, `MasterDrawerSessionNotifier`, `MobileDrawerSessionNotifier`, `RfidScanSessionNotifier`

### Gerekçe

- Kabin işlemlerinin en yeni ve en çok değişen kısmı (master ekranlar, Eylül 2026'dan beri) bu kalıpla yazıldı; loglama (#343), hata referansı, kural reddi ve tekrar koruması (#348) bu kalıp üzerinde oturdu.
- `ApiRequestMixin` işlem başına durum (birden fazla eşzamanlı istek) ve merkezi loglamayı tek yerde veriyor; Riverpod Notifier'larda bu her ekranda elle yazılıyor.
- Manager ile aynı zihinsel model (Provider + ChangeNotifier); iki uygulama arasında kod ve geliştirici geçişi kolaylaşır.
- Bilinen bedel: immutable state'in verdiği "önceki/sonraki durum" karşılaştırması ve `select` ile ince taneli yeniden çizim daha az doğal. Büyük ekranlarda `select` ve alt widget'lara bölmeyle karşılanır.

## Test yaklaşımı

- Notifier birim testi: sahte use case (ya da sahte repository ile gerçek use case) verilip metodlar çağrılır; `addListener` ile bildirim sayısı, getter'larla durum, `isFailed(op)`/`message(op)` ile hata yolu doğrulanır. Widget testi gerekmez.
- Saf hesaplama (kuyruk kurma, birim dönüşümü, plan) notifier'dan ayrı sınıfta tutulur ve ayrıca test edilir (#354).
- Donanım gerektiren akışlar `MockCabinOperationService` / `MockRfidService` ile test edilir.

## Geçiş

Toplu yeniden yazım yapılmaz. Bir Riverpod ekran notifier'ı **davranış değişikliği için zaten açılıyorsa** ve değişiklik küçük değilse, aynı PR'da ya da hemen önceki ayrı bir PR'da geçirilir. Geçişten önce mevcut davranış için test yazılır.

Önerilen sıra (risk düşükten yükseğe):

1. Küçük, donanımsız: `ChangePasswordNotifier`, `PrinterSettingsNotifier`, kurulum adımları (`Step1`–`Step4*`, `SetupWizardNotifier`)
2. Listeler/formlar: `MobileCabinStockNotifier`, `PatientSelectionNotifier`
3. Arıza: `MasterFaultNotifier`, `MobileFaultNotifier`
4. Atama: `BedAssignmentNotifier`, `DrugAssignmentNotifier`
5. İade çekmecesi boşaltma: `UnloadDrawerNotifier`
6. Mobil kabin işlemleri (en son; RFID mutabakatı ve çift yönlü state içerir, önce test kapsamı): `MobileRefundNotifier`, `MobileWasteNotifier`, `MobileRefillNotifier`, `MobileIntakeNotifier`, `MobileCensusNotifier`, `MobileUnloadNotifier`

Bu listede kalan her sınıf bilinçli bir borçtur; yeni Riverpod ekran notifier'ı eklenmez (kod incelemesinde reddedilir).
