// [SWREQ-CLI-CABINEXEC-002] [IEC 62304 §5.5]
// Serum avadanlığında Al-Ver doğrulaması: kilit kartındaki Al-Ver tuş
// değerini beklenen adetle birlikte gösterir. Eşleşme kuralı kuyruk
// mixin'inde (isTakeGiveSatisfied) — bu widget yalnızca durumu yansıtır.
// Renk (#448): eşleşti → yeşil; tuşlarla girilmiş ama farklı → kırmızı;
// henüz girilmedi / okunuyor → sarı.
// Dikkat uyarısı (#448): avadanlık çekili ve tuşlara hâlâ dokunulmadıysa
// kısa bir süre sonra çubuk nabız gibi yanıp söner ve "itmeden önce girin"
// uyarısı büyür.
// Yeniden açma (#475): avadanlık yanlış değerle itildiyse yeniden açılır;
// avadanlık çekilene kadar çubuk yanıp söner, itildiğindeki değeri gösterip
// avadanlığı çekip tam adedi girmesini ister. 0 ile itildiyse "Devam Et"
// ([onContinueWithoutEntry]) ile kayıt atmadan geçilebilir.
//
// Sınıf: Class B

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CabinTakeGiveVerificationBar extends StatefulWidget {
  const CabinTakeGiveVerificationBar({
    super.key,
    required this.expected,
    required this.reading,
    this.isTrayPulled = false,
    this.retryEntered,
    this.onContinueWithoutEntry,
  });

  /// Kullanıcının Al-Ver tuşlarıyla girmesi gereken adet.
  final int expected;

  /// Son okunan tuş değeri — ilk okuma gelene kadar null.
  final TrayKeypadReading? reading;

  /// Avadanlık şu an çekili (Al-Ver girişi yapılabilir durumda).
  final bool isTrayPulled;

  /// Avadanlık yanlış değerle itilip yeniden açıldıysa itildiğindeki değer (#475).
  final int? retryEntered;

  /// Yeniden açmada değer 0 iken "Devam Et" — null ise buton gösterilmez.
  final VoidCallback? onContinueWithoutEntry;

  /// Avadanlık çekili ve giriş yokken dikkat uyarısının başlamasına kadar geçen süre.
  static const attentionDelay = Duration(seconds: 3);

  @override
  State<CabinTakeGiveVerificationBar> createState() => _CabinTakeGiveVerificationBarState();
}

class _CabinTakeGiveVerificationBarState extends State<CabinTakeGiveVerificationBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Timer? _attentionTimer;
  bool _attention = false;

  /// Avadanlık çekili ama tuşlara bu açılışta hiç dokunulmadı.
  bool get _awaitingEntry => widget.isTrayPulled && !(widget.reading?.hasChanged ?? false);

  /// Hemen dikkat çekilecek durum: yanlış değerle itilip yeniden açıldı,
  /// avadanlık henüz tekrar çekilmedi.
  bool get _held => widget.retryEntered != null && !widget.isTrayPulled;

  @override
  void initState() {
    super.initState();
    _syncAttention();
  }

  @override
  void didUpdateWidget(covariant CabinTakeGiveVerificationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAttention();
  }

  void _syncAttention() {
    if (_held) {
      _attentionTimer?.cancel();
      _attentionTimer = null;
      if (!_attention) {
        _attention = true;
        _pulse.repeat(reverse: true);
      }
      return;
    }
    if (!_awaitingEntry) {
      _attentionTimer?.cancel();
      _attentionTimer = null;
      if (_attention) {
        _attention = false;
        _pulse
          ..stop()
          ..value = 0;
      }
      return;
    }
    if (_attention || _attentionTimer != null) return;
    _attentionTimer = Timer(CabinTakeGiveVerificationBar.attentionDelay, () {
      _attentionTimer = null;
      if (!mounted || !_awaitingEntry) return;
      setState(() => _attention = true);
      _pulse.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _attentionTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expected = widget.expected;
    final reading = widget.reading;
    final isMatched = reading?.matches(expected) ?? false;

    // Önceki işlemden kalan değer beklenenle aynı olabilir — dokunulmadıkça geçerli değil.
    final isStale = reading != null && !reading.hasChanged && reading.value == expected;

    // Kullanıcı bu açılışta tuşlarla bir değer girdi ama beklenenden farklı.
    final isWrong = reading != null && reading.hasChanged && !isMatched;

    final retryEntered = widget.retryEntered;
    final heldZero = _held && retryEntered == 0;

    // M09 renkleri: talimat/okuma mavi · eşleşti yeşil · yanlış ve yanlışla
    // itildi kırmızı · eski değer, dikkat ve 0 ile itildi amber.
    final (Color accent, Color background, IconData icon) = heldZero
        ? (MedColors.amberText, MedColors.amberLight, PhosphorIcons.info())
        : _held
        ? (MedColors.red, MedColors.redLight, PhosphorIcons.arrowsClockwise())
        : _attention
        ? (MedColors.amberText, MedColors.amberLight, PhosphorIcons.warning())
        : isMatched
        ? (MedColors.green, MedColors.greenLight, PhosphorIcons.checkCircle())
        : isWrong
        ? (MedColors.red, MedColors.redLight, PhosphorIcons.xCircle())
        : isStale
        ? (MedColors.amberText, MedColors.amberLight, PhosphorIcons.arrowsClockwise())
        : (MedColors.blue, MedColors.blueLight, PhosphorIcons.handPointing());
    final int? shownValue = _held ? retryEntered : (isMatched || isWrong || isStale ? reading?.value : null);

    final String status = _held && retryEntered != null
        ? (retryEntered == 0
              ? l10n.cabinExecution_takeGive_retryZero(expected)
              : l10n.cabinExecution_takeGive_retryWrong(retryEntered, expected))
        : _attention
        ? l10n.cabinExecution_takeGive_enterBeforePush(expected)
        : reading == null
        ? l10n.cabinExecution_takeGive_reading
        : isMatched
        ? l10n.cabinExecution_takeGive_matched
        : isStale
        ? l10n.cabinExecution_takeGive_staleValue
        : isWrong
        ? l10n.cabinExecution_takeGive_wrongValue(expected)
        : l10n.cabinExecution_takeGive_instruction(expected);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _attention ? _pulse.value : 0.0;
        // M06: açık zeminli bant, solda durum ikonu + metin, sağda AL-VER kutusu.
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Color.lerp(background, MedColors.amberLight, t),
            border: Border.all(color: accent.withValues(alpha: 0.3 + 0.7 * t), width: 1 + 2 * t),
            borderRadius: BorderRadius.circular(12),
            boxShadow: _attention
                ? [BoxShadow(color: accent.withValues(alpha: 0.35 * t), blurRadius: 14 * t, spreadRadius: 2 * t)]
                : null,
          ),
          child: child,
        );
      },
      child: Row(
        children: [
          if (reading == null && !_held)
            SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: accent),
            )
          else
            Icon(icon, size: _attention ? 30 : 24, color: accent),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              status,
              style: TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: _attention ? 17 : 15,
                fontWeight: _attention ? FontWeight.w600 : FontWeight.w400,
                color: MedColors.text,
              ),
            ),
          ),
          if (_held && widget.onContinueWithoutEntry != null) ...[
            const SizedBox(width: 12),
            MedButton(
              label: l10n.cabinExecution_takeGive_continueButton,
              variant: MedButtonVariant.secondary,
              prefixIcon: Icon(PhosphorIcons.caretRight()),
              onPressed: widget.onContinueWithoutEntry,
            ),
          ],
          if (shownValue != null) ...[
            const SizedBox(width: 14),
            Container(
              constraints: const BoxConstraints(minWidth: 72),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: MedColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'AL-VER',
                    style: TextStyle(fontFamily: MedFonts.mono, fontSize: 10, letterSpacing: 1, color: MedColors.text2),
                  ),
                  Text(
                    '$shownValue',
                    style: TextStyle(fontFamily: MedFonts.title, fontSize: 22, fontWeight: FontWeight.w600, color: accent),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
