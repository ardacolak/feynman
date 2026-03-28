import 'package:flutter/widgets.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

extension AppLocalizationsBuildContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

AppLocalizations appLocalizationsForLocale(Locale locale) {
  return lookupAppLocalizations(
    LocaleController.resolveSupportedLocale(locale),
  );
}
