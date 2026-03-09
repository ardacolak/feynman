import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

void main() {
  group('AppFormatters', () {
    setUpAll(() async {
      await initializeDateFormatting('en');
      await initializeDateFormatting('tr');
    });

    test('short date uses locale aware formatting', () {
      final value = DateTime(2026, 3, 8, 14, 35);

      final english =
          AppFormatters.shortDateForLocale(const Locale('en'), value);
      final turkish =
          AppFormatters.shortDateForLocale(const Locale('tr'), value);

      expect(english, contains('2026'));
      expect(turkish, contains('2026'));
      expect(english, isNot(turkish));
    });

    test('relative dates are localized in english and turkish', () {
      final value = DateTime.now().subtract(const Duration(minutes: 5));

      expect(
        AppFormatters.relativeDateForLocale(const Locale('en'), value),
        '5 min ago',
      );
      expect(
        AppFormatters.relativeDateForLocale(const Locale('tr'), value),
        '5 dk \u00f6nce',
      );
    });

    test('count labels are localized', () {
      final english = appLocalizationsForLocale(const Locale('en'));
      final turkish = appLocalizationsForLocale(const Locale('tr'));

      expect(english.dayCountLabel(3), '3 days');
      expect(english.minuteCountLabel(12), '12 min');
      expect(turkish.dayCountLabel(3), '3 g\u00fcn');
      expect(turkish.minuteCountLabel(12), '12 dk');
      expect(english.today, 'Today');
      expect(turkish.overdue, 'Gecikmi\u015f');
    });
  });
}
