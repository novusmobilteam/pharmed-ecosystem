import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../notifier/section_ids.dart';
import '../notifier/settings_notifier.dart';

part 'settings_rows.dart';

/// Manager tarafında Ayarlar modal'ını açan giriş noktası.
///
/// Kabuk (`MedSettingsModal`) pharmed_ui'da yaşıyor ve state-management
/// bilmiyor; burada yaptığımız tek şey onu `SettingsNotifier` (Provider) ile
/// bağlamak. Client tarafı aynı kabuğu kendi Riverpod notifier'ıyla,
/// muhtemelen aynı şablonla ama ayrı bir dosyada bağlayacak.
class SettingsView {
  const SettingsView._();

  static Future<void> show(BuildContext context) {
    return MedSettingsModal.show(context, builder: (context) => const _SettingsModalBody());
  }
}

class _SettingsModalBody extends StatefulWidget {
  const _SettingsModalBody();

  static List<MedSettingsNavGroup> _navGroups(BuildContext context) {
    return [
      MedSettingsNavGroup(
        items: [
          MedSettingsNavItem(
            id: SettingsSectionIds.general,
            label: context.l10n.settingsView_generalNav,
            icon: PhosphorIcons.house(),
          ),
          MedSettingsNavItem(
            id: SettingsSectionIds.appearance,
            label: context.l10n.settingsView_appearanceNav,
            icon: PhosphorIcons.slidersHorizontal(),
          ),
        ],
      ),
      MedSettingsNavGroup(
        items: [
          MedSettingsNavItem(
            id: SettingsSectionIds.cabin,
            label: context.l10n.settingsView_cabinNav,
            icon: PhosphorIcons.dresser(),
          ),
          MedSettingsNavItem(
            id: SettingsSectionIds.prescription,
            label: context.l10n.settingsView_prescriptionNav,
            icon: PhosphorIcons.prescription(),
          ),
        ],
      ),

      // Debug section sadece debug build'lerde görünür.
      if (kDebugMode)
        MedSettingsNavGroup(
          items: [
            MedSettingsNavItem(
              id: SettingsSectionIds.debug,
              label: context.l10n.settingsView_debugNav,
              icon: Icons.bug_report_outlined,
              badge: const MedSettingsNavBadge(text: 'DEV', color: MedColors.amber, background: MedColors.amberLight),
            ),
          ],
        ),
    ];
  }

  static Widget _content(String sectionId) {
    return switch (sectionId) {
      SettingsSectionIds.general => const _GeneralSection(),
      // Önceden Kabin Ayarları da Görünüm'ü (dil) gösteriyordu.
      SettingsSectionIds.cabin => const _CabinSection(),
      SettingsSectionIds.appearance => const _AppearanceSection(),
      SettingsSectionIds.prescription => const _PrescriptionSection(),
      _ => const SizedBox.shrink(),
    };
  }

  @override
  State<_SettingsModalBody> createState() => _SettingsModalBodyState();
}

class _SettingsModalBodyState extends State<_SettingsModalBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = context.read<SettingsNotifier>();
      settings.discardChanges();
      settings.getSettings();
    });
  }

  /// Kaydedilmemiş satır varsa kapatmadan önce sor.
  Future<void> _close(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();
    if (!settings.isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => MedAlertDialog(
        icon: PhosphorIcons.warning(),
        tone: MedTone.warning,
        title: l10n.settingsMgr_unsavedTitle,
        message: l10n.settingsMgr_unsavedMessage,
        cancelLabel: l10n.common_dismissButton,
        confirmLabel: l10n.settingsMgr_discardAndClose,
        confirmVariant: MedButtonVariant.danger,
        onConfirm: () => Navigator.of(dialogContext).pop(true),
      ),
    );
    if (discard != true || !context.mounted) return;
    settings.discardChanges();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();

    // Parametreler yüklenmeden satırlar boş değerle çizilmesin.
    final Widget content;
    if (settings.isLoading(settings.fetchOp) && settings.systemParameters.isEmpty) {
      content = const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    } else if (settings.isFailed(settings.fetchOp) && settings.systemParameters.isEmpty) {
      content = MedBanner(
        title: settings.message(settings.fetchOp) ?? context.l10n.common_genericErrorMessage,
        tone: MedTone.error,
        actionLabel: context.l10n.common_retryButton,
        onAction: settings.getSettings,
      );
    } else {
      content = _SettingsModalBody._content(settings.activeSectionId);
    }

    return PopScope(
      canPop: !settings.isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(context);
      },
      child: MedSettingsModal(
        title: context.l10n.settingsView_title,
        navGroups: _SettingsModalBody._navGroups(context),
        activeSectionId: settings.activeSectionId,
        onSectionSelected: settings.goToSection,
        content: content,
        onClose: () => _close(context),
        // G03: satır satır kaydedilir, alt çubuk yok.
        showFooter: false,
        onCancel: () => _close(context),
        onSave: () {},
      ),
    );
  }
}
