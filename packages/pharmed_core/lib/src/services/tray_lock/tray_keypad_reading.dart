// [SWREQ-HW-TRAY-003] [IEC 62304 §5.5]
// Avadanlık kilit kartındaki Al-Ver tuş değerinin (t komutu) anlık okuması.
// Sınıf: Class B

/// Al-Ver tuş değeri ve kullanıcının bu açılışta tuşlara dokunup dokunmadığı.
///
/// v1.r1 (#403): kart sayacı açmada ve çekmede SIFIRLAR, bu yüzden
/// [baseline] her açılışta 0'dır ([TrayKeypadReading.fresh]). Doğrulama
/// yine de yalnızca değer en az bir kez değiştiyse ([hasChanged]) geçerlidir:
/// beklenen miktar 0 değilse sayacın 0'dan oynatılmış olması gerekir.
///
/// Sayaç avadanlık itilince silinir; okumalar yalnızca avadanlık çekiliyken
/// yapılmalıdır, yoksa son değer 00 ile ezilir (bkz. master drawer oturumu).
final class TrayKeypadReading {
  const TrayKeypadReading({required this.value, required this.baseline, required this.hasChanged});

  /// Bir açılışın ilk okuması: referans 0, değer 0'dan farklıysa değişmiş.
  factory TrayKeypadReading.fresh(int value) => TrayKeypadReading(value: value, baseline: 0, hasChanged: value != 0);

  /// Son okunan tuş değeri (00-99).
  final int value;

  /// Referans değer — v1.r1'de her zaman 0.
  final int baseline;

  /// Bu açılışta değer en az bir kez [baseline]'dan farklı okundu mu.
  final bool hasChanged;

  /// Değer [expected] ile eşleşiyor ve kullanıcı bu açılışta tuşlara dokundu.
  bool matches(int expected) => hasChanged && value == expected;

  TrayKeypadReading withValue(int next) =>
      TrayKeypadReading(value: next, baseline: baseline, hasChanged: hasChanged || next != baseline);

  @override
  bool operator ==(Object other) =>
      other is TrayKeypadReading && other.value == value && other.baseline == baseline && other.hasChanged == hasChanged;

  @override
  int get hashCode => Object.hash(value, baseline, hasChanged);

  @override
  String toString() => 'TrayKeypadReading(value: $value, baseline: $baseline, changed: $hasChanged)';
}
