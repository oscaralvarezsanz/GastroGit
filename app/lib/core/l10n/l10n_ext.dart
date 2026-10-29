import 'package:flutter/widgets.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';

/// Extension on [BuildContext] to access [AppLocalizations] concisely.
extension AppLocalizationsX on BuildContext {
  /// The [AppLocalizations] instance from the nearest ancestor.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
