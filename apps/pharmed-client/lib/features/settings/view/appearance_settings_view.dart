part of 'settings_view.dart';

/// Ayarlar › Görünüm (C04): arayüz dili. Seçenekler kurumun dil listesinden;
/// değişiklik hemen uygulanır.
class AppearanceSettingsView extends ConsumerWidget {
  const AppearanceSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          SettingsSectionHeader(title: l10n.settingsView_appearanceNav),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                SettingsGroupLabel(l10n.settings_languageTitle),
                Text(
                  l10n.settingsPage_languageHint,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
                ),
                for (final lang in AppLanguage.values)
                  SettingsChoiceTile(
                    title: lang.nativeName,
                    subtitle: lang.displayCode,
                    selected: state.language == lang,
                    onTap: () => notifier.setLanguage(lang),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
