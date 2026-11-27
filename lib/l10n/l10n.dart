import 'package:flutter/widgets.dart';
import 'package:frame/l10n/gen/app_localizations.dart';

export 'package:frame/l10n/gen/app_localizations.dart';

/// Extension on [BuildContext] to access [AppLocalizations] conveniently.
extension AppLocalizationsX on BuildContext {
  /// The localized strings for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The 11 canonical supported locales for Frame.
const List<Locale> kFrameSupportedLocales = [
  Locale('en'),
  Locale('zh'),
  Locale('hi'),
  Locale('es'),
  Locale('fr'),
  Locale('ar'),
  Locale('bn'),
  Locale('pt'),
  Locale('ru'),
  Locale('ja'),
  Locale('it'),
];

/// Native display names for each supported locale code.
const Map<String, String> kFrameLocaleLabels = {
  'en': 'English',
  'zh': '简体中文',
  'hi': 'हिन्दी',
  'es': 'Español',
  'fr': 'Français',
  'ar': 'العربية',
  'bn': 'বাংলা',
  'pt': 'Português',
  'ru': 'Русский',
  'ja': '日本語',
  'it': 'Italiano',
};
