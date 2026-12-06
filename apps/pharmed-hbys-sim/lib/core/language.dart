// Arayüz dili (TR / EN / FR). Seçim Hive'da saklanır, uygulama açılışında geri
// yüklenir. Riverpod yalnızca DI/yaşam döngüsü içindir (ADR 0001); bu küçük
// ayar oturum gibi tek değerli bir Notifier'dır.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../l10n/l10n.dart';

/// Ayar kutusu; main.dart'ta runApp'ten önce açılır.
const settingsBoxName = 'hbyssim_settings';
const _languageKey = 'language';

Future<void> openSettingsBox() => Hive.openBox<String>(settingsBoxName);

class LanguageNotifier extends Notifier<AppLanguage> {
  Box<String>? get _box => Hive.isBoxOpen(settingsBoxName) ? Hive.box<String>(settingsBoxName) : null;

  @override
  AppLanguage build() => AppLanguage.fromCode(_box?.get(_languageKey));

  Future<void> set(AppLanguage language) async {
    if (language == state) return;
    state = language;
    await _box?.put(_languageKey, language.code);
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);

/// Dil seçici (giriş kartı ve üst bar). Dil adları her dilde kendi adıyla gösterilir.
class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(languageProvider);
    final theme = Theme.of(context);
    return PopupMenuButton<AppLanguage>(
      tooltip: context.sim.language_menuTooltip,
      initialValue: current,
      onSelected: (l) => ref.read(languageProvider.notifier).set(l),
      itemBuilder: (_) => [
        for (final l in AppLanguage.values)
          CheckedPopupMenuItem(value: l, checked: l == current, child: Text(l.nativeName)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate, size: 18),
            const SizedBox(width: 6),
            Text(current.displayCode, style: theme.textTheme.labelLarge),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}
