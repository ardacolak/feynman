import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

class AppStrings {
  const AppStrings._();

  static String tr(
    String key, {
    Map<String, String>? args,
    Locale? locale,
  }) {
    final l10n = appLocalizationsForLocale(
      locale ?? LocaleController.instance.locale,
    );

    switch (key) {
      case 'hi_name':
        return l10n.hiName(args?['name'] ?? '');
      case 'my_library':
        return l10n.myLibrary;
      case 'all_notes':
        return l10n.allNotes;
      case 'settings':
        return l10n.settings;
      case 'change_language':
        return l10n.changeLanguage;
      case 'change_language_helper':
        return l10n.changeLanguageHelper;
      case 'back':
        return l10n.back;
      case 'restore':
        return l10n.restore;
      case 'get_now':
        return l10n.getNow;
      case 'start_learning':
        return l10n.startLearning;
      case 'create_notes':
        return l10n.createNotes;
      case 'back_to_school':
        return l10n.backToSchool;
      case 'sale_50_off':
        return l10n.sale50Off;
      default:
        return key;
    }
  }

  static String of(
    BuildContext context,
    String key, {
    Map<String, String>? args,
  }) {
    return tr(
      key,
      args: args,
      locale: Localizations.localeOf(context),
    );
  }
}
