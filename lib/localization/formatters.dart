import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class AppFormatters {
  const AppFormatters._();

  static String localeName(Locale locale) {
    final countryCode = locale.countryCode?.trim();
    if (countryCode == null || countryCode.isEmpty) {
      return locale.languageCode;
    }
    return '${locale.languageCode}_$countryCode';
  }

  static String shortDateTime(BuildContext context, DateTime value) {
    return shortDateTimeForLocale(Localizations.localeOf(context), value);
  }

  static String shortDateTimeForLocale(Locale locale, DateTime value) {
    final name = localeName(locale);
    return DateFormat.yMMMd(name).add_Hm().format(value);
  }

  static String shortDate(BuildContext context, DateTime value) {
    return shortDateForLocale(Localizations.localeOf(context), value);
  }

  static String shortDateForLocale(Locale locale, DateTime value) {
    return DateFormat.yMMMd(localeName(locale)).format(value);
  }

  static String joinedDate(BuildContext context, DateTime? value) {
    if (value == null) return context.l10n.joinDateUnavailable;
    return context.l10n.joinedOn(shortDate(context, value));
  }

  static String relativeDateForLocale(Locale locale, DateTime value) {
    final l10n = appLocalizationsForLocale(locale);
    final difference = DateTime.now().difference(value);
    if (difference.inMinutes < 1) return l10n.relativeJustNow;
    if (difference.inHours < 1) {
      return l10n.relativeMinutesAgo(difference.inMinutes);
    }
    if (difference.inDays < 1) {
      return l10n.relativeHoursAgo(difference.inHours);
    }
    if (difference.inDays == 1) return l10n.relativeOneDayAgo;
    return l10n.relativeDaysAgo(difference.inDays);
  }

  static String relativeDate(BuildContext context, DateTime value) {
    return relativeDateForLocale(Localizations.localeOf(context), value);
  }

  static String weekdayCompact(BuildContext context, DateTime value) {
    final label =
        DateFormat.E(localeName(Localizations.localeOf(context))).format(value);
    final compact = label.characters.take(2).toString();
    return compact.isEmpty ? label : compact;
  }

  static String durationClock(Duration? value) {
    if (value == null) return '--:--';
    final minutes = (value.inSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (value.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
