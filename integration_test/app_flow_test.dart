import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../test/support/test_utils.dart';

Future<Finder> waitForAnyVisible(
  WidgetTester tester,
  List<Finder> candidates, {
  int attempts = 40,
  int stepMilliseconds = 250,
}) async {
  for (int i = 0; i < attempts; i++) {
    for (final candidate in candidates) {
      if (candidate.evaluate().isNotEmpty) return candidate;
    }
    await advance(tester, stepMilliseconds);
  }
  fail(
    'Timed out waiting for one of: '
    '${candidates.map((finder) => finder.toString()).join(', ')}',
  );
}

Future<void> returnHomeFromCreateOutcome(WidgetTester tester) async {
  final resultBack = find.byKey(const Key('resultBackHomeButton'));
  if (resultBack.evaluate().isNotEmpty) {
    await tester.tap(resultBack);
    await advance(tester, 420);
    return;
  }

  final dialog = find.byType(AlertDialog);
  if (dialog.evaluate().isNotEmpty) {
    await tester.binding.handlePopRoute();
    await advance(tester, 260);
  }

  await tester.binding.handlePopRoute();
  await advance(tester, 420);
}

Future<void> tapCreateSheetOption(WidgetTester tester, String optionKey) async {
  final option = find.byKey(Key(optionKey));
  if (option.hitTestable().evaluate().isEmpty) {
    final scrollable = find.descendant(
      of: find.byKey(const Key('createSheet')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      option,
      180,
      scrollable: scrollable.first,
    );
    await advance(tester, 260);
  }
  final tileTap = find.descendant(
    of: option,
    matching: find.byType(InkWell),
  );
  final inkwell = tester.widget<InkWell>(tileTap.first);
  inkwell.onTap?.call();
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 220)),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
}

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

      await tapCreateSheetOption(tester, 'optionYoutube');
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
      await waitForAnyVisible(tester, [
        find.byKey(const Key('resultBackHomeButton')),
        find.text('Transcript not available for this video.'),
        find.byType(AlertDialog),
      ]);

      await returnHomeFromCreateOutcome(tester);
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
      await tapCreateSheetOption(tester, 'optionCustom');
      await advance(tester, 500);

      await tester.enterText(
        find.byKey(const Key('generateFromTextInput')),
        'Integration keyboard scenario with enough text for generation.',
      );
      await tester.showKeyboard(find.byKey(const Key('generateFromTextInput')));
      await advance(tester, 260);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(find.byKey(const Key('generateFromTextButton')));
      await waitForAnyVisible(tester, [
        find.byKey(const Key('resultBackHomeButton')),
        find.byType(AlertDialog),
      ]);

      await returnHomeFromCreateOutcome(tester);
      expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
    });
  });
}
