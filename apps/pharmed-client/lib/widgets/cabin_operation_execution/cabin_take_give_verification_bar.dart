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

    final (Color accent, Color background, IconData icon) = _held
        ? (MedColors.red, MedColors.redLight, PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold))
        : isMatched
        ? (MedColors.green, MedColors.greenLight, PhosphorIcons.checkCircle(PhosphorIconsStyle.fill))
        : isWrong
        ? (MedColors.red, MedColors.redLight, PhosphorIcons.xCircle(PhosphorIconsStyle.fill))
        : (MedColors.amber, MedColors.amberLight, PhosphorIcons.warning());

    final retryEntered = widget.retryEntered;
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
        return Container(
          padding: MedSpacing.insetLg,
          decoration: BoxDecoration(
            color: Color.lerp(background, MedColors.amberLight, t),
            border: Border.all(color: accent, width: 1.5 + 1.5 * t),
            borderRadius: MedRadius.mdAll,
            boxShadow: _attention
                ? [BoxShadow(color: accent.withValues(alpha: 0.35 * t), blurRadius: 14 * t, spreadRadius: 2 * t)]
                : null,
          ),
          child: child,
        );
      },
      child: Row(
        children: [
          Icon(icon, size: _attention ? 28 : 22, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.cabinExecution_takeGive_title, style: MedTextStyles.titleSm(color: MedColors.text)),
                const SizedBox(height: 2),
                Text(
                  status,
                  style: _attention
                      ? MedTextStyles.titleSm(color: MedColors.text)
                      : MedTextStyles.bodySm(color: MedColors.text2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${_held ? widget.retryEntered : (reading?.value ?? '—')} / $expected',
            style: MedTextStyles.titleMd(color: accent).copyWith(fontFamily: MedFonts.mono),
          ),
          if (_held && widget.onContinueWithoutEntry != null) ...[
            const SizedBox(width: 12),
            MedButton(
              label: l10n.cabinExecution_takeGive_continueButton,
              variant: MedButtonVariant.secondary,
              size: MedButtonSize.sm,
              onPressed: widget.onContinueWithoutEntry,
            ),
          ],
        ],
      ),
    );
  }
}
