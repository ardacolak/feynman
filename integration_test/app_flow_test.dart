import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../test/support/test_utils.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('App integration flows', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('core navigation and create flows', (tester) async {
      await pumpCloneApp(tester);

      await tester.tap(find.byKey(const Key('libraryTab')).hitTestable().first);
      await advance(tester, 520);
      expect(find.text('My Library'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profileTab')).hitTestable().first);
      await advance(tester, 520);
      expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);

      await tester.tap(find.byKey(const Key('homeTab')).hitTestable().first);
      await advance(tester, 520);
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);

      await tester.tap(find.byKey(const Key('plusButton')).hitTestable().first);
      await advance(tester, 420);
      expect(find.byKey(const Key('createSheet')), findsOneWidget);

      await tester.tap(find.byKey(const Key('optionYoutube')));
      await advance(tester, 650);
      expect(find.text('YouTube Video'), findsWidgets);

      await tester.enterText(
        find.byKey(const Key('youtubeUrlField')),
        'invalid-link',
      );
      await tester.tap(find.byKey(const Key('youtubeGenerateButton')));
      await advance(tester, 240);
      expect(find.text('Please enter a valid YouTube URL'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('youtubeUrlField')),
        'https://www.youtube.com/watch?v=test123',
      );
      await tester.tap(find.byKey(const Key('youtubeGenerateButton')));
      await advance(tester, 750);
      expect(find.text('Generated Topic'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resultBackHomeButton')));
      await advance(tester, 420);
      expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
    });

    testWidgets('rapid actions and stack correctness', (tester) async {
      await pumpCloneApp(tester);

      for (int i = 0; i < 2; i++) {
        await tester.tap(find.byKey(const Key('backToSchoolCard')));
        await advance(tester, 220);
        if (find.byKey(const Key('paywallClose')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const Key('paywallClose')));
          await advance(tester, 300);
        }
      }
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);

      await tester.tap(find.byKey(const Key('languagePill')));
      await advance(tester, 420);
      await tester.tap(find.byKey(const Key('lang_es')));
      await advance(tester, 260);
      await tester.binding.handlePopRoute();
      await advance(tester, 420);
      expect(LocaleController.instance.code, 'es');

      await tester.tap(find.byKey(const Key('plusButton')).hitTestable().first);
      await advance(tester, 300);
      await tester.tap(find.byKey(const Key('optionCustom')));
      await advance(tester, 500);

      await tester.enterText(
        find.byKey(const Key('generateFromTextInput')),
        'Integration keyboard scenario with enough text for generation.',
      );
      await tester.showKeyboard(find.byKey(const Key('generateFromTextInput')));
      await advance(tester, 260);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(find.byKey(const Key('generateFromTextButton')));
      await advance(tester, 500);
      expect(find.text('Generated Topic'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resultBackHomeButton')));
      await advance(tester, 420);
      expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
    });
  });
}
