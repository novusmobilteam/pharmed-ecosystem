// [SWREQ-UI-ORG-KB-001] [IEC 62304 §5.5]
// Pharmed ekran klavyesi (#506).
//
// Client dokunmatik kabin bilgisayarında çalışır. Windows'un dokunmatik
// klavyesi (TabTip) her dokunuşta açılıp ekranın yarısını kapatıyordu. Bu
// dosya Flutter'ın metin giriş denetimini kendi klavyemizle değiştirir:
//
//   - [PharmedTextInputControl] `TextInput.setInputControl` ile kurulur.
//     Metin alanı klavye istediğinde ("show") sistem klavyesi yerine
//     [MedOnScreenKeyboard] açılır. Sistemin giriş denetimi durum
//     güncellemelerini almaya devam eder; fiziksel klavye (bakım/servis)
//     yine çalışır.
//   - Klavye yalnızca kullanıcı alana dokunduğunda açılır: ekran açılırken
//     kendiliğinden odak alan (autofocus) alanlar klavyeyi açmaz; odak yine
//     alandadır, fiziksel klavye ve barkod okuyucu yazabilir.
//   - Tuşlar alana metin giriş istemcisi üzerinden yazar; alan bunu kullanıcı
//     girişi sayar (onChanged, ör. hasta araması, ve biçimleyiciler çalışır).
//   - Sayısal alanlar (kendi tuş takımı [MedNumpad] açılır) ve görünmez
//     karekod okuma alanı (`TextInputType.none`) klavye açmaz.
//   - Çekmece fiziksel olarak açıkken klavye açılmaz (Claude Design Bileşen-07).
//   - Klavye ekranın üstünde yüzen bir karttır; içerik yerinden oynamaz.
//     Varsayılan konumu alt orta; üstteki tutamaçtan sürüklenerek alanın
//     üstünden çekilebilir. Klavye [TextFieldTapRegion] içinde olduğu için
//     tuşa basmak alanın odağını düşürmez; alan dışına dokunmak odağı ve
//     klavyeyi kapatır.
//
// `--dart-define=PHARMED_KEYBOARD=false` ile kapatılabilir (geliştirici makinesi).
// Windows tarafında dokunmatik klavyenin kendiliğinden açılması ayrıca
// kurulumda kapatılır (README › Windows kurulumu).
//
// Sınıf: Class B

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../hardware/cabin/master_drawer/master_drawer_session_notifier.dart';
import '../hardware/cabin/master_drawer/master_drawer_stage.dart';
import '../hardware/cabin/mobile_drawer/mobile_drawer_session_notifier.dart';
import '../hardware/cabin/mobile_drawer/mobile_drawer_stage.dart';

/// Ekran klavyesi açık mı (derleme ayarı)?
const kPharmedKeyboardEnabled = bool.fromEnvironment('PHARMED_KEYBOARD', defaultValue: true);

/// Klavyenin açılmayacağı giriş türleri: sayısal alanlar ve karekod okuma.
bool pharmedKeyboardSkips(TextInputType type) =>
    type.index == TextInputType.none.index ||
    type.index == TextInputType.number.index ||
    type.index == TextInputType.phone.index ||
    type.index == TextInputType.datetime.index;

/// Hedef alanın türü (şifre / e-posta / metin).
MedKeyboardInputType pharmedKeyboardInputType(TextInputConfiguration config) {
  if (config.obscureText) return MedKeyboardInputType.password;
  if (config.inputType.index == TextInputType.emailAddress.index) return MedKeyboardInputType.email;
  return MedKeyboardInputType.text;
}

/// Flutter'ın metin giriş denetimi: sistem klavyesi yerine Pharmed klavyesi.
class PharmedTextInputControl with TextInputControl {
  PharmedTextInputControl({required this.keyboard, required this.isBlocked});

  final MedKeyboardController keyboard;

  /// true → klavye açılmaz (çekmece açık).
  final bool Function() isBlocked;

  TextInputClient? _client;
  TextInputConfiguration? _config;

  /// Son dokunuş (genel konum, zaman). Klavye yalnızca alana yeni dokunulduysa açılır.
  Offset? _lastDownPosition;
  DateTime? _lastDownAt;

  /// Uygulamadaki tüm dokunuşları izlemeye başlar.
  void startPointerTracking() => GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);

  void stopPointerTracking() => GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      _lastDownPosition = event.position;
      _lastDownAt = DateTime.now();
    }
  }

  /// Son dokunuş, kısa süre önce [context]'in kutusunun içinde mi oldu?
  bool _tappedOn(BuildContext context) {
    final at = _lastDownAt;
    final pos = _lastDownPosition;
    if (at == null || pos == null) return false;
    if (DateTime.now().difference(at) > const Duration(milliseconds: 1500)) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    return (Offset.zero & box.size).contains(box.globalToLocal(pos));
  }

  @override
  void attach(TextInputClient client, TextInputConfiguration configuration) {
    _client = client;
    _config = configuration;
  }

  @override
  void detach(TextInputClient client) {
    if (identical(_client, client)) {
      _client = null;
      _config = null;
    }
  }

  @override
  void updateConfig(TextInputConfiguration configuration) => _config = configuration;

  @override
  void show() {
    final config = _config;
    if (config == null || pharmedKeyboardSkips(config.inputType) || isBlocked()) return;
    // Odaktaki alanın denetleyicisi: odak düğümü EditableText'in içindedir.
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    final editable = context?.findAncestorWidgetOfExactType<EditableText>();
    if (focus == null || context == null || editable == null || editable.readOnly) return;
    // Autofocus ile gelen odakta açılmaz; kullanıcı alana dokunmalı.
    if (!_tappedOn(context)) return;
    final decoration = context.findAncestorWidgetOfExactType<TextField>()?.decoration;
    final action = config.inputAction;
    keyboard.show(
      controller: editable.controller,
      focusNode: focus,
      inputType: pharmedKeyboardInputType(config),
      label: decoration?.labelText ?? decoration?.hintText ?? '',
      onSubmit: () => _client?.performAction(action),
      applyValue: (value) => _client?.updateEditingValue(value),
    );
  }

  @override
  void hide() {
    if (keyboard.visible) keyboard.hide();
  }
}

/// Uygulama kökü: klavye kapsamı, giriş denetimi ve altta klavye.
class PharmedKeyboardHost extends ConsumerStatefulWidget {
  const PharmedKeyboardHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PharmedKeyboardHost> createState() => _PharmedKeyboardHostState();
}

class _PharmedKeyboardHostState extends ConsumerState<PharmedKeyboardHost> {
  final _keyboard = MedKeyboardController();
  late final _control = PharmedTextInputControl(keyboard: _keyboard, isBlocked: _isDrawerOpen);

  bool _isDrawerOpen() {
    final master = ref.read(masterDrawerSessionProvider).stage;
    final mobile = ref.read(mobileDrawerSessionProvider).stage;
    return master is MasterDrawerOpened || master is MasterDrawerWaitingForClose || mobile is MobileDrawerOpened;
  }

  @override
  void initState() {
    super.initState();
    if (kPharmedKeyboardEnabled) {
      TextInput.setInputControl(_control);
      _control.startPointerTracking();
    }
  }

  @override
  void dispose() {
    if (kPharmedKeyboardEnabled) {
      _control.stopPointerTracking();
      TextInput.restorePlatformInputControl();
    }
    _keyboard.dispose();
    super.dispose();
  }

  /// Sürüklenmiş konum (sol üst köşe); null → alt orta.
  Offset? _position;

  static const _margin = 16.0;

  double _widthFor(Size screen) => math.min((screen.width * 0.72).clamp(640.0, 1180.0), math.max(0.0, screen.width - 2 * _margin));

  @override
  Widget build(BuildContext context) {
    if (!kPharmedKeyboardEnabled) return widget.child;
    return MedKeyboardScope(
      controller: _keyboard,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          final width = _widthFor(screen);
          final pos = _position;
          return Stack(
            textDirection: TextDirection.ltr,
            children: [
              widget.child,
              Positioned(
                left: pos?.dx ?? (screen.width - width) / 2,
                top: pos?.dy,
                bottom: pos == null ? _margin : null,
                width: width,
                child: TextFieldTapRegion(
                  child: Material(
                    type: MaterialType.transparency,
                    child: MedOnScreenKeyboard(
                      controller: _keyboard,
                      floating: true,
                      header: _DragHandle(
                        onDrag: (delta) => setState(() {
                          final keyboardHeight = _keyboardKey.currentContext?.size?.height ?? 0;
                          final start = _position ?? Offset((screen.width - width) / 2, screen.height - _margin - keyboardHeight);
                          final next = start + delta;
                          _position = Offset(
                            next.dx.clamp(0.0, math.max(0.0, screen.width - width)),
                            next.dy.clamp(0.0, math.max(0.0, screen.height - keyboardHeight)),
                          );
                        }),
                        onReset: () => setState(() => _position = null),
                      ),
                      key: _keyboardKey,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  final _keyboardKey = GlobalKey();
}

/// Yüzen klavyenin sürükleme tutamacı; çift dokunuş alt ortaya döndürür.
class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.onDrag, required this.onReset});

  final ValueChanged<Offset> onDrag;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => onDrag(d.delta),
      onDoubleTap: onReset,
      child: MouseRegion(
        cursor: SystemMouseCursors.move,
        child: SizedBox(
          height: 26,
          child: Center(
            child: Container(
              width: 64,
              height: 6,
              decoration: BoxDecoration(color: MedColors.text4, borderRadius: BorderRadius.circular(3)),
            ),
          ),
        ),
      ),
    );
  }
}
