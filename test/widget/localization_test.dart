import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/change_language_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Localization', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('Turkish locale renders localized home strings',
        (tester) async {
      await pumpCloneApp(tester, languageCode: 'tr');
      expect(
        find.text(AppStrings.tr('back_to_school', locale: const Locale('tr'))),
        findsOneWidget,
      );
    });

    testWidgets('change language screen has English selected by default',
        (tester) async {
      await pumpRoute(tester, const ChangeLanguageScreen());
      expect(find.byKey(const Key('lang_en')), findsOneWidget);
      final selectedCheck = find.descendant(
        of: find.byKey(const Key('lang_en')),
        matching: find.byIcon(Icons.check_rounded),
      );
      expect(selectedCheck, findsOneWidget);
    });

    testWidgets('selecting Turkish updates localized home strings',
        (tester) async {
      await pumpRoute(tester, const ChangeLanguageScreen());
      await tester.tap(find.byKey(const Key('lang_tr')));
      await advance(tester, 260);

      await pumpCloneApp(tester, languageCode: LocaleController.instance.code);
      expect(LocaleController.instance.code, 'tr');
      expect(
        find.text(AppStrings.tr('back_to_school', locale: const Locale('tr'))),
        findsOneWidget,
      );
    });

    testWidgets('selection persists across app restart simulation',
        (tester) async {
      await LocaleController.instance.setLanguage('tr');
      await pumpCloneApp(tester, languageCode: LocaleController.instance.code);
      expect(LocaleController.instance.code, 'tr');
      expect(
        find.text(AppStrings.tr('back_to_school', locale: const Locale('tr'))),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await advance(tester, 120);
      await pumpCloneApp(tester, languageCode: LocaleController.instance.code);
      expect(LocaleController.instance.code, 'tr');
      expect(
        find.text(AppStrings.tr('back_to_school', locale: const Locale('tr'))),
        findsOneWidget,
      );
    });

    testWidgets('Arabic RTL layout applies without non-ignorable exceptions',
        (tester) async {
      await LocaleController.instance.setLanguage('ar');
      await pumpCloneApp(tester, languageCode: LocaleController.instance.code);
      expect(LocaleController.instance.code, 'ar');

      final directionality = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(directionality.textDirection, TextDirection.rtl);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('language list renders all required items', (tester) async {
      await pumpRoute(tester, const ChangeLanguageScreen());
      final scrollable = find.byType(Scrollable).first;

      for (final key in const [
        Key('lang_en'),
        Key('lang_tr'),
        Key('lang_es'),
        Key('lang_zh'),
        Key('lang_ar'),
        Key('lang_pt'),
        Key('lang_ru'),
        Key('lang_ja'),
        Key('lang_de'),
        Key('lang_it'),
        Key('lang_vi'),
      ]) {
        int guard = 0;
        while (find.byKey(key).evaluate().isEmpty && guard < 8) {
          await tester.drag(scrollable, const Offset(0, -220));
          await advance(tester, 120);
          guard++;
        }
        expect(find.byKey(key), findsOneWidget);
      }
    });
  });
}
