import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:spend_spent_spent/l10n/generated/app_localizations.dart';

export 'package:spend_spent_spent/l10n/generated/app_localizations.dart';

extension LocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Localizations for code that has no [BuildContext], such as background isolates and notifications.
/// Uses the device locale and falls back to English when it isn't supported.
AppLocalizations l10nWithoutContext() {
  final locale = PlatformDispatcher.instance.locale;
  final supported = AppLocalizations.supportedLocales.map((l) => l.languageCode);
  return lookupAppLocalizations(
    supported.contains(locale.languageCode) ? Locale(locale.languageCode) : const Locale('en'),
  );
}
