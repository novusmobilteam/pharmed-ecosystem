import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedOnScreenKeyboard + MedKeyboardController
// [SWREQ-UI-ORG-KB-001]
//
// Windows klavyesinin yerine geçen Türkçe Q dokunmatik klavye
// (Claude Design "Bileşen 07 · Ekran klavyesi"). Yalnızca client;
// manager fiziksel klavye kullanır.
//
// - Metin alanına dokununca alttan açılır (250 ms).
// - Üstteki önizleme şeridi alanın etiketini ve girilen değeri gösterir
//   (klavye alanın üstünü kapatsa da girilen görünür). Temizle alanı boşaltır.
// - Tuş 64 px, harf 24 px.
// - Büyük harfte ı → I, i → İ (Türkçe kural; Dart toUpperCase kullanılmaz).
//   Shift tek harften sonra küçük harfe döner; çift dokunuş Caps Lock olur.
// - ?123 rakam ve simge katmanı, #+= ek simgeler.
// - E-posta alanında @ ve .com tuşları; şifre alanında girilen gizlenir,
//   "Göster" ile açılır.
// - Kapat ya da Enter klavyeyi kapatır.
//
// Kullanım:
//   MedKeyboardScope(controller: kb, child: Column(children: [
//     Expanded(child: ekran),
//     MedOnScreenKeyboard(controller: kb),
//   ]))
//   Alan odaklanınca: MedKeyboardScope.of(context).show(controller: c, focusNode: f, label: 'Hasta ara');
//
// Sınıf : Class A (görsel girdi yardımcısı)
// ─────────────────────────────────────────────────────────────────

/// Klavye katmanı.
enum MedKeyboardMode {
  /// Türkçe Q harf düzeni.
  alpha,

  /// ?123 — rakam ve temel simgeler.
  num,

  /// #+= — ek simgeler.
  symbols,
}

/// Hedef alanın türü; düzeni ve önizlemeyi etkiler.
enum MedKeyboardInputType { text, email, password }

/// Shift durumu.
enum MedShiftState { off, once, locked }

/// Türkçe büyük harf dönüşümü: i → İ, ı → I. Diğer harfler için standart.
String medTurkishUpper(String char) {
  switch (char) {
    case 'i':
      return 'İ';
    case 'ı':
      return 'I';
    default:
      return char.toUpperCase();
  }
}

// ── Controller ───────────────────────────────────────────────────
class MedKeyboardController extends ChangeNotifier {
  MedKeyboardController({this.doubleTapWindow = const Duration(milliseconds: 400)});

  /// Shift'e iki dokunuş arasında Caps Lock sayılacak en uzun süre.
  final Duration doubleTapWindow;

  TextEditingController? _activeController;
  FocusNode? _activeFocusNode;
  VoidCallback? _onSubmit;
  ValueChanged<TextEditingValue>? _applyValue;
  String _targetLabel = '';
  bool _visible = false;
  MedKeyboardMode _mode = MedKeyboardMode.alpha;
  MedKeyboardInputType _inputType = MedKeyboardInputType.text;
  MedShiftState _shiftState = MedShiftState.off;
  bool _passwordVisible = false;
  DateTime? _lastShiftTap;

  bool get visible => _visible;
  MedKeyboardMode get mode => _mode;
  MedKeyboardInputType get inputType => _inputType;
  MedShiftState get shiftState => _shiftState;
  bool get shift => _shiftState != MedShiftState.off;
  bool get capsLock => _shiftState == MedShiftState.locked;
  bool get passwordVisible => _passwordVisible;
  String get targetLabel => _targetLabel;
  TextEditingController? get activeController => _activeController;

  void show({
    required TextEditingController controller,
    required FocusNode focusNode,
    MedKeyboardMode mode = MedKeyboardMode.alpha,
    MedKeyboardInputType inputType = MedKeyboardInputType.text,
    String label = '',
    VoidCallback? onSubmit,
    ValueChanged<TextEditingValue>? applyValue,
  }) {
    _activeController = controller;
    _activeFocusNode = focusNode;
    _onSubmit = onSubmit;
    _applyValue = applyValue;
    _mode = mode;
    _inputType = inputType;
    _targetLabel = label;
    _visible = true;
    _shiftState = MedShiftState.off;
    _passwordVisible = false;
    _lastShiftTap = null;
    notifyListeners();
  }

  void hide() {
    _visible = false;
    _activeController = null;
    _onSubmit = null;
    _applyValue = null;
    _activeFocusNode?.unfocus();
    _activeFocusNode = null;
    notifyListeners();
  }

  void switchMode(MedKeyboardMode mode) {
    _mode = mode;
    notifyListeners();
  }

  /// Tek dokunuş: kapalı ↔ tek harf. Süre içinde ikinci dokunuş: Caps Lock.
  /// Caps Lock açıkken dokunuş kapatır.
  void toggleShift() {
    final now = DateTime.now();
    final isDouble = _lastShiftTap != null && now.difference(_lastShiftTap!) <= doubleTapWindow;
    _lastShiftTap = now;
    switch (_shiftState) {
      case MedShiftState.off:
        _shiftState = MedShiftState.once;
      case MedShiftState.once:
        _shiftState = isDouble ? MedShiftState.locked : MedShiftState.off;
      case MedShiftState.locked:
        _shiftState = MedShiftState.off;
        _lastShiftTap = null;
    }
    notifyListeners();
  }

  void togglePasswordVisible() {
    _passwordVisible = !_passwordVisible;
    notifyListeners();
  }

  /// Değeri alana yazar. [applyValue] verildiyse (metin giriş istemcisi) onun
  /// üzerinden: alan bunu kullanıcı girişi sayar, `onChanged` ve biçimleyiciler
  /// çalışır. Yoksa denetleyiciye doğrudan yazılır.
  void _set(TextEditingController ctrl, TextEditingValue value) {
    final apply = _applyValue;
    if (apply != null) {
      apply(value);
    } else {
      ctrl.value = value;
    }
  }

  /// Hedef alanı boşaltır.
  void clear() {
    final ctrl = _activeController;
    if (ctrl == null) return;
    _set(ctrl, const TextEditingValue(text: '', selection: TextSelection.collapsed(offset: 0)));
    notifyListeners();
  }

  /// Bir tuşu işler. Özel değerler: `backspace`, `enter`.
  void pressChar(String char) {
    final ctrl = _activeController;
    if (ctrl == null) return;
    final text = ctrl.text;
    var sel = ctrl.selection;
    if (!sel.isValid) sel = TextSelection.collapsed(offset: text.length);

    if (char == 'backspace') {
      if (!sel.isCollapsed) {
        _set(ctrl, TextEditingValue(
          text: text.substring(0, sel.start) + text.substring(sel.end),
          selection: TextSelection.collapsed(offset: sel.start),
        ));
      } else if (sel.start > 0) {
        // Çok birimli karakterleri (emoji vb.) bölmemek için karakter kümesi bazında sil.
        final before = text.substring(0, sel.start).characters;
        final trimmed = before.skipLast(1).string;
        _set(ctrl, TextEditingValue(
          text: trimmed + text.substring(sel.start),
          selection: TextSelection.collapsed(offset: trimmed.length),
        ));
      }
      notifyListeners();
      return;
    }

    if (char == 'enter') {
      // Alanın gönderme eylemi (onSubmitted) klavye kapanmadan önce çalışır.
      _onSubmit?.call();
      hide();
      return;
    }

    final c = shift && _mode == MedKeyboardMode.alpha ? medTurkishUpper(char) : char;
    _set(ctrl, TextEditingValue(
      text: text.substring(0, sel.start) + c + text.substring(sel.end),
      selection: TextSelection.collapsed(offset: sel.start + c.length),
    ));
    if (_shiftState == MedShiftState.once && _mode == MedKeyboardMode.alpha) {
      _shiftState = MedShiftState.off;
    }
    notifyListeners();
  }
}

// ── InheritedWidget wrapper ───────────────────────────────────────
class MedKeyboardScope extends InheritedNotifier<MedKeyboardController> {
  const MedKeyboardScope({super.key, required MedKeyboardController controller, required super.child})
    : super(notifier: controller);

  static MedKeyboardController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MedKeyboardScope>()?.notifier;
  }

  static MedKeyboardController of(BuildContext context) {
    final ctrl = maybeOf(context);
    assert(ctrl != null, 'MedKeyboardScope bulunamadı');
    return ctrl!;
  }
}

// ── Ana klavye widget'ı ───────────────────────────────────────────
class MedOnScreenKeyboard extends StatelessWidget {
  const MedOnScreenKeyboard({super.key, required this.controller, this.floating = false, this.header});

  final MedKeyboardController controller;

  /// true → ekranın altına yapışık şerit değil, kenarlıklı yüzen kart
  /// (içerik yukarı kaymaz; konumu çağıran belirler).
  final bool floating;

  /// Yüzen kartta en üstte gösterilir (ör. sürükleme tutamacı).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Gizliyken yer kaplamasın; açılışta alttan kayarak gelir.
        return AnimatedSize(
          duration: MedMotion.medium,
          curve: const Cubic(0.4, 0, 0.2, 1),
          alignment: Alignment.bottomCenter,
          child: controller.visible
              ? _KeyboardBody(controller: controller, floating: floating, header: header)
              : SizedBox(width: floating ? 0 : double.infinity),
        );
      },
    );
  }
}

class _KeyboardBody extends StatelessWidget {
  const _KeyboardBody({required this.controller, this.floating = false, this.header});
  final MedKeyboardController controller;
  final bool floating;
  final Widget? header;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: floating
          ? BoxDecoration(
              color: MedColors.surface2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MedColors.border, width: 1.5),
              boxShadow: const [BoxShadow(color: Color(0x331E325A), blurRadius: 40, offset: Offset(0, 12))],
            )
          : const BoxDecoration(
              color: MedColors.surface2,
              border: Border(top: BorderSide(color: MedColors.border, width: 2)),
              boxShadow: [BoxShadow(color: Color(0x1F1E325A), blurRadius: 32, offset: Offset(0, -8))],
            ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: floating ? const EdgeInsets.fromLTRB(16, 6, 16, 16) : const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?header,
              _PreviewStrip(controller: controller),
              const SizedBox(height: _gap),
              ..._rows(context),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final l10n = context.l10n;
    final isEmail = controller.inputType == MedKeyboardInputType.email;
    final shift = controller.shift && controller.mode == MedKeyboardMode.alpha;

    String show(String c) => shift ? medTurkishUpper(c) : c;
    Widget charKey(String c, {String? hint, double flex = 1}) => _flex(
      flex,
      MedKeyCap(label: show(c), hint: hint, onTap: () => controller.pressChar(c)),
    );
    Widget symKey(String c) => _flex(1, MedKeyCap(label: c, onTap: () => controller.pressChar(c)));
    Widget backspace() => _flex(
      1.6,
      MedKeyCap(
        icon: PhosphorIcons.backspace(),
        style: MedKeyCapStyle.special,
        semanticLabel: 'backspace',
        onTap: () => controller.pressChar('backspace'),
      ),
    );
    Widget enter() => _flex(
      2,
      MedKeyCap(
        label: l10n.keyboard_enterLabel,
        style: MedKeyCapStyle.action,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        onTap: () => controller.pressChar('enter'),
      ),
    );
    Widget shiftKey() => _flex(
      1.5,
      MedKeyCap(
        icon: controller.capsLock ? PhosphorIcons.arrowFatLinesUp() : PhosphorIcons.arrowFatUp(),
        style: MedKeyCapStyle.special,
        active: controller.shift,
        semanticLabel: 'shift',
        onTap: controller.toggleShift,
      ),
    );
    Widget modeKey(String label, MedKeyboardMode target, {double flex = 1.7}) => _flex(
      flex,
      MedKeyCap(
        label: label,
        style: MedKeyCapStyle.special,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        onTap: () => controller.switchMode(target),
      ),
    );
    Widget space(double flex) => _flex(
      flex,
      MedKeyCap(
        label: l10n.keyboard_spaceLabel,
        fontSize: 15,
        semanticLabel: 'space',
        onTap: () => controller.pressChar(' '),
      ),
    );
    Widget close() => _flex(
      1.7,
      MedKeyCap(
        label: l10n.keyboard_closeButton,
        style: MedKeyCapStyle.special,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        onTap: controller.hide,
      ),
    );
    Widget spacer(double flex) => _flex(flex, const SizedBox.shrink());

    // Alt satır: e-postada @ ve .com eklenir.
    final bottomRow = [
      if (controller.mode == MedKeyboardMode.alpha)
        modeKey(l10n.keyboard_symbolsKey, MedKeyboardMode.num)
      else
        modeKey(l10n.keyboard_lettersKey, MedKeyboardMode.alpha),
      if (isEmail) symKey('@'),
      space(isEmail ? 6.4 : 8.4),
      if (isEmail) _flex(1, MedKeyCap(label: '.com', fontSize: 17, onTap: () => controller.pressChar('.com'))),
      close(),
    ];

    final List<List<Widget>> rows;
    switch (controller.mode) {
      case MedKeyboardMode.alpha:
        const r1 = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'ı', 'o', 'p'];
        rows = [
          [
            for (var i = 0; i < r1.length; i++) charKey(r1[i], hint: '${(i + 1) % 10}'),
            charKey('ğ'),
            charKey('ü'),
            backspace(),
          ],
          [
            spacer(0.4),
            for (final c in ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'ş', 'i']) charKey(c),
            enter(),
            spacer(0.4),
          ],
          [
            shiftKey(),
            for (final c in ['z', 'x', 'c', 'v', 'b', 'n', 'm', 'ö', 'ç', '.']) charKey(c),
            isEmail ? symKey('@') : symKey(','),
            shiftKey(),
          ],
          bottomRow,
        ];
      case MedKeyboardMode.num:
        rows = [
          [for (final c in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0']) symKey(c), backspace()],
          [
            spacer(0.4),
            for (final c in ['-', '/', ':', ';', '(', ')', '₺', '&', '@', '"']) symKey(c),
            enter(),
            spacer(0.4),
          ],
          [
            modeKey(l10n.keyboard_moreSymbolsKey, MedKeyboardMode.symbols, flex: 1.5),
            for (final c in ['.', ',', '?', '!', '’', '%', '*', '+', '=', '_']) symKey(c),
            modeKey(l10n.keyboard_moreSymbolsKey, MedKeyboardMode.symbols, flex: 1.5),
          ],
          bottomRow,
        ];
      case MedKeyboardMode.symbols:
        rows = [
          [for (final c in ['[', ']', '{', '}', '#', '%', '^', '*', '+', '=']) symKey(c), backspace()],
          [
            spacer(0.4),
            for (final c in ['_', '\\', '|', '~', '<', '>', '€', r'$', '£', '·']) symKey(c),
            enter(),
            spacer(0.4),
          ],
          [
            modeKey(l10n.keyboard_symbolsKey, MedKeyboardMode.num, flex: 1.5),
            for (final c in ['.', ',', '?', '!', "'", '°', '§', '…', '±', '×']) symKey(c),
            modeKey(l10n.keyboard_symbolsKey, MedKeyboardMode.num, flex: 1.5),
          ],
          bottomRow,
        ];
    }

    return [
      for (var i = 0; i < rows.length; i++) ...[
        if (i > 0) const SizedBox(height: _gap),
        Row(children: _spaced(rows[i])),
      ],
    ];
  }

  static Widget _flex(double flex, Widget child) => Expanded(flex: (flex * 10).round(), child: child);

  static List<Widget> _spaced(List<Widget> items) => [
    for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(width: _gap), items[i]],
  ];
}

// ── Önizleme şeridi ───────────────────────────────────────────────
class _PreviewStrip extends StatelessWidget {
  const _PreviewStrip({required this.controller});
  final MedKeyboardController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ctrl = controller.activeController;
    final isPassword = controller.inputType == MedKeyboardInputType.password;

    return Container(
      height: 60,
      padding: const EdgeInsets.fromLTRB(18, 0, 8, 0),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: MedRadius.lgAll,
        border: Border.all(color: MedColors.blue, width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x1F1A6FD8), spreadRadius: 3)],
      ),
      child: Row(
        children: [
          if (controller.targetLabel.isNotEmpty) ...[
            Text(
              controller.targetLabel,
              style: const TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: MedColors.text3,
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: ctrl == null
                ? const SizedBox.shrink()
                : ValueListenableBuilder<TextEditingValue>(
                    valueListenable: ctrl,
                    builder: (context, value, _) {
                      final shown = isPassword && !controller.passwordVisible
                          ? '•' * value.text.characters.length
                          : value.text;
                      return Text(
                        shown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 22, color: MedColors.text),
                      );
                    },
                  ),
          ),
          if (isPassword) ...[
            MedButton(
              label: controller.passwordVisible ? l10n.keyboard_hidePassword : l10n.keyboard_showPassword,
              variant: MedButtonVariant.text,
              size: MedButtonSize.sm,
              onPressed: controller.togglePasswordVisible,
            ),
            const SizedBox(width: 6),
          ],
          MedButton(
            label: l10n.common_clearButton,
            variant: MedButtonVariant.ghost,
            size: MedButtonSize.sm,
            onPressed: controller.clear,
          ),
        ],
      ),
    );
  }
}
