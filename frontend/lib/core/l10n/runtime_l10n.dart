import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Resolves localized strings outside the widget tree: network fallbacks in
/// the API client and provider-level validation messages.
///
/// The application updates [locale] whenever the selected market changes.
/// French is the default so tests and the very first frame stay deterministic.
class RuntimeL10n {
  RuntimeL10n._();

  static Locale locale = const Locale('fr');

  static AppLocalizations get current => lookupAppLocalizations(locale);
}
