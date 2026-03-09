import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocaleController', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      LocaleController.instance.resetForTesting();
    });

    test('saved override wins over device locale', () {
      final locale = LocaleController.resolveInitialLocale(
        savedCode: 'tr',
        deviceLocales: const [Locale('es')],
      );

      expect(locale, const Locale('tr'));
    });

    test('supported device locale wins on first launch', () {
      final locale = LocaleController.resolveInitialLocale(
        savedCode: null,
        deviceLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      );

      expect(locale, const Locale('tr'));
    });

    test('unsupported device locale falls back to english', () {
      final locale = LocaleController.resolveInitialLocale(
        savedCode: null,
        deviceLocales: const [Locale('fr', 'FR')],
      );

      expect(locale, const Locale('en'));
    });

    test('turkish selection persists to preferences', () async {
      await LocaleController.instance.setLanguage('tr');
      final prefs = await SharedPreferences.getInstance();

      expect(LocaleController.instance.code, 'tr');
      expect(prefs.getString('app_language_code'), 'tr');
    });
  });
}
