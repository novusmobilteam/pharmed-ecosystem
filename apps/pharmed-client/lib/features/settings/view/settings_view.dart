import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/dev_identity/dev_device_identity.dart';
import '../../../core/dev_identity/dev_device_identity_button.dart';
import '../../../core/logging/app_logging.dart';
import '../../change_password/change_password.dart';
import '../../fingerprint_enrollment/fingerprint_enrollment.dart';
import '../../fingerprint_test/fingerprint_test.dart';
import '../../printer_settings/printer_settings.dart';
import '../notifier/settings_notifier.dart';
import '../notifier/settings_state.dart';
import 'settings_section_widgets.dart';

part 'appearance_settings_view.dart';
part 'debug_settings_view.dart';

/// [SWREQ-CLI-SET-001] Ayarlar sayfası (Claude Design C03/C04): dashboard'da
/// `settings` rotası. Üst bar altında başlık (geri · "Ayarlar"), solda bölüm
/// listesi (Görünüm · Şifre · Parmak izi · Yazıcı · Debug), sağda bölüm içeriği.
/// Her bölüm kendi kaydetme akışını taşır (dil hemen uygulanır, şifre ve
/// yazıcı kendi Kaydet'i ile).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.onBack});

  /// Başlıktaki geri düğmesi — ana sayfaya döner.
  final VoidCallback onBack;

  static Widget _content(SettingsSection section) {
    return switch (section) {
      SettingsSection.appearance => const AppearanceSettingsView(),
      SettingsSection.password => const ChangePasswordSettingsView(),
      SettingsSection.fingerprint => const FingerprintSettingsView(),
      SettingsSection.printer => const PrinterSettingsView(),
      SettingsSection.debug => const DebugSettingsView(),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);

    final sections = <(SettingsSection, String, IconData)>[
      (SettingsSection.appearance, l10n.settingsView_appearanceNav, PhosphorIcons.slidersHorizontal()),
      (SettingsSection.password, l10n.settingsView_passwordNav, PhosphorIcons.lockKey()),
      (SettingsSection.fingerprint, l10n.settingsView_fingerprintNav, PhosphorIcons.fingerprint()),
      (SettingsSection.printer, l10n.settingsView_printerNav, PhosphorIcons.printer()),
      (SettingsSection.debug, l10n.settingsView_debugNav, PhosphorIcons.bug()),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 16,
          children: [
            Material(
              color: MedColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: MedColors.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onBack,
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(PhosphorIcons.arrowLeft(), size: 24, color: MedColors.text2),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.settingsView_title,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.settingsPage_subtitle,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 340,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: MedColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: MedColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    for (final (section, label, icon) in sections)
                      _NavButton(
                        label: label,
                        icon: icon,
                        selected: state.activeSection == section,
                        badge: section == SettingsSection.debug ? 'DEV' : null,
                        onTap: () => notifier.setSection(section),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                  decoration: BoxDecoration(
                    color: MedColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: MedColors.border),
                  ),
                  child: KeyedSubtree(key: ValueKey(state.activeSection), child: _content(state.activeSection)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.icon, required this.selected, required this.onTap, this.badge});

  final String label;
  final IconData icon;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? MedColors.blueText : MedColors.text2;
    return Material(
      color: selected ? MedColors.blueLight : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            spacing: 12,
            children: [
              Icon(icon, size: 22, color: color),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: FontWeight.w600, color: color),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: MedColors.amberLight, borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      fontFamily: MedFonts.mono,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MedColors.amberText,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
