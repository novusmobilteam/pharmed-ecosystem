// Uygulamanın kendi metinleri (TR / EN / FR). Kaynak: app_*.arb; sim_localizations*.dart
// `flutter gen-l10n` çıktısıdır (bkz. l10n.yaml), elle düzenlenmez. Simülatör metinleri
// paylaşılan pharmed_ui ARB'lerine girmez.

import 'package:flutter/widgets.dart';

import 'sim_localizations.dart';

export 'sim_localizations.dart';

const _supportedCodes = ['tr', 'en', 'fr'];

/// Etkin dil. MaterialApp'i kuran yer (main.dart) dil değişince günceller.
Locale _currentLocale = const Locale('tr');

void setSimLocale(Locale locale) => _currentLocale = locale;

/// BuildContext'i olmayan sınıflar (notifier, veri kaynağı) için metinler.
SimLocalizations simL10n() {
  final code = _currentLocale.languageCode;
  return lookupSimLocalizations(Locale(_supportedCodes.contains(code) ? code : 'tr'));
}

extension SimL10nX on BuildContext {
  SimLocalizations get sim => SimLocalizations.of(this);
}
