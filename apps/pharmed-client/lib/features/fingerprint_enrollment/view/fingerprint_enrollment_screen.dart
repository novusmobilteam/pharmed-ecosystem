// pharmed-client/lib/features/fingerprint_enrollment/view/fingerprint_enrollment_screen.dart
//
// [SWREQ-FP-100] [SWREQ-FP-101] [SWREQ-FP-102]
// Parmak izi tanıtma dialogu — Ayarlar › Parmak İzi › "Parmak izlerini yönet".
// Tüm akış (şifre, onay, okuma, kaydetme, silme) bu dialogda tamamlanır.
//
// Adımlar: şifre doğrulama → KVKK onayı → parmak okuma (Claude Design C16).
// Kart düzeni: üstte adım göstergesi, ortada adımın içeriği, altta çizgiyle
// ayrılmış eylemler (solda ikincil, sağda birincil).
// Parmak okuma: solda iki el şeması (kayıtlı yeşil, seçili mavi), sağda seçili
// parmağın 3 okuması; altta "Başka parmak seç" ve "Bitir" (kaydet ve kapat).
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:pharmed_client/features/auth/auth.dart';
import 'package:pharmed_client/features/fingerprint_test/view/fingerprint_image_view.dart';

import '../notifier/fingerprint_enrollment_notifier.dart';
import 'fingerprint_labels.dart';

class FingerprintEnrollmentDialog extends ConsumerWidget {
  const FingerprintEnrollmentDialog({super.key});

  /// Dışarı dokunarak kapanmaz: kaydedilmemiş okumalar varsa çıkış onayı istenir.
  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const FingerprintEnrollmentDialog(),
  );

  /// Adıma göre dialog boyutu; ekrandan taşmaz.
  static Size _sizeFor(EnrollmentStep step, Size screen) {
    final (w, h) = switch (step) {
      EnrollmentStep.password => (720.0, 520.0),
      EnrollmentStep.consent => (760.0, 660.0),
      EnrollmentStep.fingers => (1080.0, 740.0),
    };
    final maxW = screen.width - 48, maxH = screen.height - 48;
    return Size(w < maxW ? w : maxW, h < maxH ? h : maxH);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(fingerprintEnrollmentNotifierProvider);
    final size = _sizeFor(n.step, MediaQuery.sizeOf(context));

    return PopScope(
      canPop: !n.hasUnsavedWork && !n.isCapturing && !n.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (n.isCapturing || n.isSaving) return;
        MessageUtils.showConfirmExitDialog(
          context: context,
          onConfirm: () {
            n.discardAllForExit();
            Navigator.of(context).pop();
          },
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => ref.read(authNotifierProvider.notifier).onUserActivity(),
        child: Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: size.width,
            height: size.height,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: MedColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: MedShadows.lg,
            ),
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: MedColors.border),
              borderRadius: BorderRadius.circular(20),
            ),
            // Snackbar'lar dialogun içinde görünsün (arkadaki ekranın altında kalmasın).
            child: ScaffoldMessenger(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StepHeader(n: n),
                      const SizedBox(height: 22),
                      Expanded(
                        child: switch (n.step) {
                          EnrollmentStep.password => _PasswordStep(n: n),
                          EnrollmentStep.consent => _ConsentStep(n: n),
                          EnrollmentStep.fingers => _FingersStep(n: n),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Adım göstergesi
// ─────────────────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.n});

  final FingerprintEnrollmentNotifier n;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = n.step.index;
    final labels = [l10n.fingerprint_enroll_stepPassword, l10n.fingerprint_enroll_stepConsent, l10n.fingerprint_enroll_stepFingers];
    final info = n.scannerInfo;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            Container(
              width: 22,
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: i <= current ? MedColors.green : MedColors.border,
            ),
          _StepDot(index: i, current: current),
          const SizedBox(width: 10),
          Text(
            labels[i],
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: i <= current ? MedColors.text : MedColors.text2,
            ),
          ),
        ],
        const Spacer(),
        if (n.step == EnrollmentStep.fingers) ...[
          if (n.isOpeningScanner)
            const SizedBox(width: 18, height: 18, child: MedLoadingIndicator())
          else if (info != null)
            MedChip(label: info.model, style: MedChipStyle.success, icon: Icons.usb_rounded)
          else ...[
            MedChip(
              label: (n.scannerFailure ?? FingerprintFailureReason.notOpen).label(context),
              style: MedChipStyle.danger,
              mono: false,
            ),
            const SizedBox(width: MedSpacing.md),
            MedButton(
              label: l10n.fingerprint_enroll_scannerRetryButton,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
              onPressed: n.openScanner,
            ),
          ],
          const SizedBox(width: MedSpacing.md),
        ],
        MedIconButton(
          icon: PhosphorIcons.x(),
          tooltip: l10n.common_closeButton,
          // PopScope kaydedilmemiş okuma varsa onay ister.
          onPressed: n.isCapturing || n.isSaving ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.index, required this.current});

  final int index;
  final int current;

  @override
  Widget build(BuildContext context) {
    final done = index < current;
    final active = index == current;
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? MedColors.green : (active ? MedColors.blue : MedColors.surface3),
      ),
      child: done
          ? Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 18, color: Colors.white)
          : Text(
              '${index + 1}',
              style: TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : MedColors.text2,
              ),
            ),
    );
  }
}

/// Adım içeriği + çizgiyle ayrılmış alt eylemler.
class _StepBody extends StatelessWidget {
  const _StepBody({required this.child, required this.leading, required this.trailing, this.middle});

  final Widget child;
  final Widget leading;
  final Widget? middle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: child),
        const Divider(height: 1, thickness: 1, color: MedColors.border2),
        const SizedBox(height: 14),
        Row(
          children: [
            leading,
            const SizedBox(width: MedSpacing.lg),
            Expanded(child: middle ?? const SizedBox.shrink()),
            const SizedBox(width: MedSpacing.lg),
            trailing,
          ],
        ),
      ],
    );
  }
}

TextStyle get _stepTitleStyle =>
    const TextStyle(fontFamily: MedFonts.title, fontSize: 24, fontWeight: FontWeight.w600, color: MedColors.text);

// ─────────────────────────────────────────────────────────────────
// 1. Şifre
// ─────────────────────────────────────────────────────────────────

class _PasswordStep extends StatefulWidget {
  const _PasswordStep({required this.n});

  final FingerprintEnrollmentNotifier n;

  @override
  State<_PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends State<_PasswordStep> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.n.verifyPassword(_password.text);
    if (mounted && widget.n.step != EnrollmentStep.password) _password.clear();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.n;
    final l10n = context.l10n;
    return _StepBody(
      leading: MedButton(
        label: l10n.common_dismissButton,
        size: MedButtonSize.lg,
        variant: MedButtonVariant.secondary,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      trailing: MedButton(
        label: l10n.fingerprint_enroll_verifyButton,
        size: MedButtonSize.lg,
        prefixIcon: Icon(PhosphorIcons.check()),
        isLoading: n.isVerifying,
        onPressed: n.isVerifying ? null : _submit,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.fingerprint_enroll_passwordTitle, style: _stepTitleStyle),
              const SizedBox(height: 14),
              Text(
                l10n.fingerprint_enroll_passwordDescription(n.user?.fullName ?? ''),
                style: MedTextStyles.bodyMd(color: MedColors.text2),
              ),
              const SizedBox(height: 22),
              MedTextInputField(
                controller: _password,
                label: l10n.fingerprint_enroll_passwordLabel,
                obscureText: true,
                autoFocus: true,
                validator: (v) => (v == null || v.isEmpty) ? l10n.fingerprint_enroll_passwordRequired : null,
                onChanged: (_) {},
                onFieldSubmitted: (_) => _submit(),
              ),
              if (n.passwordError != null) ...[
                const SizedBox(height: MedSpacing.md),
                _Banner.error(n.passwordError!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 2. KVKK
// ─────────────────────────────────────────────────────────────────

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({required this.n});
  final FingerprintEnrollmentNotifier n;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StepBody(
      leading: MedButton(
        label: l10n.fingerprint_enroll_backButton,
        size: MedButtonSize.lg,
        variant: MedButtonVariant.secondary,
        prefixIcon: Icon(PhosphorIcons.caretLeft()),
        onPressed: n.isSavingConsent ? null : n.backToPassword,
      ),
      trailing: MedButton(
        label: l10n.fingerprint_enroll_consentConfirmButton,
        size: MedButtonSize.lg,
        prefixIcon: Icon(PhosphorIcons.caretRight()),
        isLoading: n.isSavingConsent,
        onPressed: n.consentAccepted && !n.isSavingConsent ? n.continueAfterConsent : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.fingerprint_enroll_consentTitle, style: _stepTitleStyle),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: MedColors.surface2, borderRadius: MedRadius.mdAll),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: MedColors.border2),
                borderRadius: MedRadius.mdAll,
              ),
              child: SingleChildScrollView(
                child: Text(
                  l10n.fingerprint_enroll_consentBody,
                  style: MedTextStyles.bodyMd(color: MedColors.text2).copyWith(height: 1.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          MedCheckboxField(
            value: n.consentAccepted,
            onChanged: n.setConsent,
            label: l10n.fingerprint_enroll_consentCheckbox,
          ),
          if (n.consentError != null) ...[
            const SizedBox(height: MedSpacing.md),
            _Banner.error(n.consentError!),
          ],
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// 3. Parmak okuma
// ─────────────────────────────────────────────────────────────────

class _FingersStep extends StatelessWidget {
  const _FingersStep({required this.n});

  final FingerprintEnrollmentNotifier n;

  Future<void> _finish(BuildContext context) async {
    final error = await n.save();
    if (!context.mounted) return;
    if (error != null) {
      MessageUtils.showErrorSnackbar(context, error);
      return;
    }
    final navigator = Navigator.of(context);
    final outer = navigator.context;
    navigator.pop();
    if (outer.mounted) MessageUtils.showSuccessSnackbar(outer, outer.l10n.fingerprint_enroll_saveSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pending = n.pendingFingers;
    return _StepBody(
      leading: MedButton(
        label: l10n.fingerprint_enroll_otherFingerButton,
        size: MedButtonSize.lg,
        variant: MedButtonVariant.secondary,
        onPressed: n.selected != null && !n.isCapturing ? n.clearSelection : null,
      ),
      middle: pending.isEmpty
          ? null
          : Wrap(
              spacing: MedSpacing.sm,
              runSpacing: MedSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.fingerprint_enroll_pendingCount(pending.length),
                  style: MedTextStyles.bodySm(color: MedColors.text2, weight: FontWeight.w600),
                ),
                for (final p in pending) MedChip(label: p.label(context), style: MedChipStyle.info, mono: false),
              ],
            ),
      trailing: MedButton(
        label: l10n.fingerprint_enroll_finishButton,
        size: MedButtonSize.lg,
        prefixIcon: Icon(PhosphorIcons.check()),
        isLoading: n.isSaving,
        onPressed: n.canSave ? () => _finish(context) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!FingerprintApi.isAvailable) ...[
            _Banner.info(l10n.fingerprint_settings_simulatedNotice),
            const SizedBox(height: MedSpacing.md),
          ],
          if (n.loadError != null) ...[
            _Banner.error(n.loadError!),
            const SizedBox(height: MedSpacing.md),
          ],
          if (n.isLoadingEnrolled) const LinearProgressIndicator(minHeight: 2, color: MedColors.blue),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _HandsDiagram(n: n)),
                const SizedBox(width: 28),
                Expanded(flex: 4, child: _CapturePanel(n: n)),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// El şeması
// ─────────────────────────────────────────────────────────────────

class _HandsDiagram extends StatelessWidget {
  const _HandsDiagram({required this.n});

  final FingerprintEnrollmentNotifier n;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(
          child: FittedBox(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kullanıcının karşısından bakış: sol el solda.
                _Hand(n: n, hand: FingerHand.left),
                const SizedBox(width: 24),
                _Hand(n: n, hand: FingerHand.right),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _LegendDot(color: MedColors.green, label: l10n.fingerprint_enroll_statusEnrolled),
            _LegendDot(color: MedColors.blue, label: l10n.fingerprint_enroll_legendSelected),
            _LegendDot(color: MedColors.blueLight, border: MedColors.blue, label: l10n.fingerprint_enroll_statusReady),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label, this.border});

  final Color color;
  final Color? border;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: border == null ? null : Border.all(color: border!),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: MedTextStyles.bodySm(color: MedColors.text2)),
      ],
    );
  }
}

/// Tek el: dört parmak üstte, başparmak avuç yanında eğik. Parmaklar avucun
/// arkasında çizilir; avuç üstlerini örter.
class _Hand extends StatelessWidget {
  const _Hand({required this.n, required this.hand});

  final FingerprintEnrollmentNotifier n;
  final FingerHand hand;

  static const _w = 220.0;
  static const _h = 300.0;
  static const _palmTop = 138.0;
  static const _fingerW = 30.0;

  @override
  Widget build(BuildContext context) {
    final left = hand == FingerHand.left;
    final fingers = fingersOf(hand); // başparmak, işaret, orta, yüzük, serçe
    final thumb = fingers.first;
    // Dört parmak soldan sağa: sol elde serçe → işaret, sağ elde işaret → serçe.
    final four = left ? fingers.sublist(1).reversed.toList() : fingers.sublist(1);
    final heights = left ? const [92.0, 118.0, 128.0, 116.0] : const [116.0, 128.0, 118.0, 92.0];
    final palmLeft = left ? 4.0 : 51.0;
    const palmW = 165.0;

    return SizedBox(
      width: _w,
      height: _h + 28,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < 4; i++)
            Positioned(
              left: palmLeft + 6 + i * (_fingerW + 9),
              top: _palmTop + 18 - heights[i],
              child: _Finger(n: n, position: four[i], width: _fingerW, height: heights[i]),
            ),
          Positioned(
            left: left ? palmLeft + palmW - 24 : palmLeft - 30,
            top: _palmTop + 22,
            child: Transform.rotate(
              angle: left ? -0.6 : 0.6,
              alignment: Alignment.bottomCenter,
              child: _Finger(n: n, position: thumb, width: _fingerW, height: 80),
            ),
          ),
          Positioned(
            left: palmLeft,
            top: _palmTop,
            child: Container(
              width: palmW,
              height: 142,
              decoration: BoxDecoration(
                color: MedColors.surface,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: MedColors.text4, width: 1.5),
              ),
            ),
          ),
          Positioned(
            left: palmLeft,
            top: _palmTop + 150,
            width: palmW,
            child: Text(
              left ? context.l10n.fingerprint_enroll_leftHand : context.l10n.fingerprint_enroll_rightHand,
              textAlign: TextAlign.center,
              style: MedTextStyles.bodySm(color: MedColors.text3, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Finger extends StatelessWidget {
  const _Finger({required this.n, required this.position, required this.width, required this.height});

  final FingerprintEnrollmentNotifier n;
  final FingerPosition position;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final selected = n.selected == position;
    final (fill, border) = selected
        ? (MedColors.blue, MedColors.blue)
        : n.isDraftComplete(position)
        ? (MedColors.blueLight, MedColors.blue)
        : n.isEnrolled(position)
        ? (MedColors.green, MedColors.green)
        : (MedColors.surface2, MedColors.text4);
    return GestureDetector(
      onTap: () => n.select(position),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.vertical(top: Radius.circular(width / 2), bottom: const Radius.circular(6)),
          border: Border.all(color: border, width: 1.5),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Okuma paneli
// ─────────────────────────────────────────────────────────────────

class _CapturePanel extends StatelessWidget {
  const _CapturePanel({required this.n});
  final FingerprintEnrollmentNotifier n;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = n.selected;
    if (position == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: MedColors.surface3, shape: BoxShape.circle),
              child: Icon(PhosphorIcons.handPointing(), size: 30, color: MedColors.text3),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.fingerprint_enroll_selectFingerHint,
              textAlign: TextAlign.center,
              style: MedTextStyles.bodyMd(color: MedColors.text2),
            ),
          ],
        ),
      );
    }

    final failure = n.lastFailure;
    if (failure != null && !n.isCapturing) return _FailureBlock(n: n, failure: failure);

    final samples = n.samplesOf(position);
    final total = FingerprintEnrollmentRules.samplesPerFinger;
    final enrolledInfo = n.enrolled[position];
    final promptText = switch (n.prompt) {
      EnrollmentPrompt.placeFinger => l10n.fingerprint_enroll_placeFinger,
      EnrollmentPrompt.liftFinger => l10n.fingerprint_enroll_liftFinger,
      EnrollmentPrompt.none when n.isDraftComplete(position) => l10n.fingerprint_enroll_fingerReady,
      EnrollmentPrompt.none => null,
    };

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(position.label(context), style: _stepTitleStyle.copyWith(fontSize: 22)),
          if (enrolledInfo?.enrolledAt != null) ...[
            const SizedBox(height: 2),
            Text(
              l10n.fingerprint_enroll_enrolledAt(DateFormat('dd.MM.yyyy HH:mm').format(enrolledInfo!.enrolledAt!)),
              style: MedTextStyles.bodySm(color: MedColors.text3),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            promptText ?? l10n.fingerprint_enroll_placeFinger,
            style: MedTextStyles.bodyMd(
              color: n.isCapturing ? MedColors.blue : (promptText == null ? MedColors.text2 : MedColors.green),
              weight: n.isCapturing ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < total; i++) ...[
                Expanded(
                  child: _SampleBar(
                    index: i,
                    sample: i < samples.length ? samples[i] : null,
                    active: n.isCapturing && i == samples.length,
                  ),
                ),
                if (i < total - 1) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 170,
            child: FingerprintImageView(image: n.lastImage, placeholder: promptText ?? l10n.fingerprint_enroll_startButton),
          ),
          const SizedBox(height: 18),
          _CaptureActions(n: n, position: position),
        ],
      ),
    );
  }
}

class _SampleBar extends StatelessWidget {
  const _SampleBar({required this.index, required this.sample, required this.active});
  final int index;
  final FingerprintSample? sample;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final done = sample != null;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: done ? MedColors.green : (active ? MedColors.blue : MedColors.border),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          done
              ? l10n.fingerprint_enroll_sampleDoneLabel('${index + 1}', '${sample!.quality}')
              : l10n.fingerprint_enroll_samplePendingLabel('${index + 1}'),
          style: MedTextStyles.bodySm(color: MedColors.text2),
        ),
      ],
    );
  }
}

/// Başarısız okuma (C16 "Okuma kalitesi yetersiz"): uyarı, açıklama, "Tekrar oku".
class _FailureBlock extends StatelessWidget {
  const _FailureBlock({required this.n, required this.failure});

  final FingerprintEnrollmentNotifier n;
  final FingerprintFailureReason failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = failure == FingerprintFailureReason.lowQuality && n.lastQuality != null
        ? '${failure.label(context)} · ${l10n.fingerprint_enroll_qualityLabel(n.lastQuality!)}'
        : failure.label(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: MedColors.amberLight, shape: BoxShape.circle),
            child: Icon(PhosphorIcons.warning(), size: 40, color: MedColors.amber),
          ),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: _stepTitleStyle.copyWith(fontSize: 22)),
          const SizedBox(height: 8),
          Text(
            l10n.fingerprint_enroll_retryHint,
            textAlign: TextAlign.center,
            style: MedTextStyles.bodyMd(color: MedColors.text2),
          ),
          const SizedBox(height: 18),
          MedButton(
            label: l10n.fingerprint_enroll_retryButton,
            size: MedButtonSize.lg,
            prefixIcon: Icon(PhosphorIcons.arrowsClockwise()),
            onPressed: n.scannerInfo != null && !n.isSaving ? n.startCapture : null,
          ),
        ],
      ),
    );
  }
}

class _CaptureActions extends StatelessWidget {
  const _CaptureActions({required this.n, required this.position});
  final FingerprintEnrollmentNotifier n;
  final FingerPosition position;

  Future<void> _delete(BuildContext context) async {
    MessageUtils.showConfirmDeleteDialog(
      context: context,
      itemName: position.label(context),
      onConfirm: () async {
        final error = await n.deleteEnrolled(position);
        if (!context.mounted) return;
        if (error != null) MessageUtils.showErrorSnackbar(context, error);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scannerReady = n.scannerInfo != null;

    if (n.isCapturing) {
      return MedButton(
        label: l10n.fingerprint_enroll_cancelButton,
        size: MedButtonSize.lg,
        variant: MedButtonVariant.secondary,
        fullWidth: true,
        onPressed: n.cancelCapture,
      );
    }

    final hasDraft = n.isDraftComplete(position);
    final enrolled = n.isEnrolled(position);
    final busy = n.isSaving || n.isDeleting;

    return Row(
      children: [
        Expanded(
          child: MedButton(
            label: hasDraft || enrolled ? l10n.fingerprint_enroll_retakeButton : l10n.fingerprint_enroll_startButton,
            size: MedButtonSize.lg,
            fullWidth: true,
            prefixIcon: Icon(PhosphorIcons.fingerprint()),
            onPressed: scannerReady && !busy ? n.startCapture : null,
          ),
        ),
        if (hasDraft) ...[
          const SizedBox(width: MedSpacing.md),
          MedButton(
            label: l10n.fingerprint_enroll_discardDraftButton,
            size: MedButtonSize.lg,
            variant: MedButtonVariant.secondary,
            onPressed: busy ? null : () => n.discardDraft(position),
          ),
        ] else if (enrolled) ...[
          const SizedBox(width: MedSpacing.md),
          MedButton(
            label: l10n.fingerprint_enroll_deleteButton,
            size: MedButtonSize.lg,
            variant: MedButtonVariant.danger,
            isLoading: n.isDeleting,
            onPressed: busy ? null : () => _delete(context),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Yardımcılar
// ─────────────────────────────────────────────────────────────────

class _Banner extends StatelessWidget {
  const _Banner._(this.text, this.color, this.background, this.icon);

  factory _Banner.error(String text) => _Banner._(text, MedColors.red, MedColors.redLight, Icons.error_outline);
  factory _Banner.info(String text) => _Banner._(text, MedColors.blue, MedColors.blueLight, Icons.info_outline);

  final String text;
  final Color color;
  final Color background;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: MedSpacing.insetLg,
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: color.withAlpha(60)),
        borderRadius: MedRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: MedSpacing.md),
          Expanded(
            child: Text(
              text,
              style: MedTextStyles.bodySm(color: color, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
