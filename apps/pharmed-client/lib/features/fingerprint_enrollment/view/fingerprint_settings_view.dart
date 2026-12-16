// pharmed-client/lib/features/fingerprint_enrollment/view/fingerprint_settings_view.dart
//
// [SWREQ-FP-100]
// Ayarlar › Parmak İzi bölümü: kayıtlı parmakların özeti + tanıtma ekranına geçiş.
// Tanıtma işlemi alan gerektirdiği için tam ekran ayrı bir sayfada yapılır.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:pharmed_client/core/providers/fingerprint_providers.dart';
import 'package:pharmed_client/features/auth/auth.dart';

import '../../settings/view/settings_section_widgets.dart';
import 'fingerprint_enrollment_screen.dart';
import 'fingerprint_labels.dart';

class FingerprintSettingsView extends ConsumerStatefulWidget {
  const FingerprintSettingsView({super.key});

  @override
  ConsumerState<FingerprintSettingsView> createState() => _FingerprintSettingsViewState();
}

class _FingerprintSettingsViewState extends ConsumerState<FingerprintSettingsView> {
  bool _loading = false;
  String? _error;
  List<EnrolledFinger> _enrolled = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (ref.read(authNotifierProvider) is! AuthLoggedIn) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await ref.read(getEnrolledFingersUseCaseProvider).call();
    if (!mounted) return;
    setState(() {
      _loading = false;
      result.when(
        ok: (list) {
          _enrolled = list;
        },
        error: (e) {
          _error = e.userMessage;
        },
      );
    });
  }

  /// [SWREQ-FP-100] Kayıtlı bir parmağı onayla siler.
  Future<void> _delete(EnrolledFinger finger) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => MedAlertDialog(
        icon: PhosphorIcons.trash(),
        tone: MedTone.error,
        title: l10n.settingsPage_fingerDeleteTitle,
        message: l10n.settingsPage_fingerDeleteMessage(finger.position.label(context)),
        cancelLabel: l10n.common_dismissButton,
        confirmLabel: l10n.common_deleteTooltip,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _loading = true);
    final result = await ref.read(deleteEnrolledFingerUseCaseProvider).call(finger.position);
    if (!mounted) return;
    result.when(
      ok: (_) => _load(),
      error: (e) => setState(() {
        _loading = false;
        _error = e.userMessage;
      }),
    );
  }

  Future<void> _openEnrollment() async {
    await FingerprintEnrollmentDialog.show(context);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    // Pencere açıkken giriş/çıkış yapılırsa liste güncellensin.
    ref.listen(authNotifierProvider, (prev, next) {
      final prevId = prev is AuthLoggedIn ? prev.user.id : null;
      final nextId = next is AuthLoggedIn ? next.user.id : null;
      if (prevId == nextId) return;
      if (nextId != null) {
        _load();
      } else {
        setState(() => _enrolled = const []);
      }
    });
    final loggedIn = ref.watch(authNotifierProvider) is AuthLoggedIn;

    final l10n = context.l10n;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            title: l10n.fingerprint_settings_title,
            description: l10n.settingsPage_fingerprintDescription,
          ),
          const SizedBox(height: 24),
          if (!loggedIn)
            SettingsNotice(tone: MedTone.info, title: l10n.fingerprint_settings_loginRequired)
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (!FingerprintApi.isAvailable)
                    SettingsNotice(tone: MedTone.info, title: l10n.fingerprint_settings_simulatedNotice),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  else if (_error != null)
                    SettingsNotice(tone: MedTone.error, title: _error!)
                  else if (_enrolled.isEmpty)
                    SettingsNotice(tone: MedTone.info, title: l10n.fingerprint_settings_noneEnrolled)
                  else
                    for (final f in _enrolled)
                      _FingerRow(finger: f, onDelete: () => _delete(f)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (_error != null) ...[
                        MedButton(
                          label: l10n.common_retryButton,
                          size: MedButtonSize.lg,
                          variant: MedButtonVariant.secondary,
                          onPressed: _load,
                        ),
                        const SizedBox(width: 12),
                      ],
                      MedButton(
                        label: l10n.settingsPage_fingerEnrollButton,
                        size: MedButtonSize.lg,
                        prefixIcon: const Icon(Icons.fingerprint),
                        onPressed: _loading ? null : _openEnrollment,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Kayıtlı parmak satırı: parmak · "Kaydedildi gg.aa.yyyy" · Sil.
class _FingerRow extends StatelessWidget {
  const _FingerRow({required this.finger, required this.onDelete});

  final EnrolledFinger finger;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = finger.enrolledAt;
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MedColors.border2),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(color: MedColors.greenLight, shape: BoxShape.circle),
            child: const Icon(Icons.fingerprint, size: 26, color: MedColors.greenText),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  finger.position.label(context),
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  at == null
                      ? l10n.settingsPage_fingerSaved
                      : l10n.settingsPage_fingerSavedOn(DateFormat('dd.MM.yyyy').format(at.toLocal())),
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.greenText),
                ),
              ],
            ),
          ),
          MedButton(
            label: l10n.common_deleteTooltip,
            variant: MedButtonVariant.secondary,
            prefixIcon: Icon(PhosphorIcons.trash()),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
