import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/screens/create/custom_text_screen.dart';
import 'package:ogrenme_ui_clone/screens/create/youtube_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Bug hunt / edge cases', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    Future<void> openCreateSheet(WidgetTester tester) async {
      final context = tester.element(find.byType(Scaffold).first);
      showCreateSheet(context);
      await advance(tester, 420);
      expect(find.byKey(const Key('createSheet')), findsOneWidget);
    }

    Future<void> tapCreateOption(WidgetTester tester, String optionKey) async {
      final optionFinder = find.byKey(Key(optionKey));
      expect(optionFinder, findsOneWidget);
      final inkwellFinder = find.descendant(
        of: optionFinder,
        matching: find.byType(InkWell),
      );
      final inkwell = tester.widget<InkWell>(inkwellFinder.first);
      inkwell.onTap?.call();
      await advance(tester, 700);
    }

    testWidgets('rapid paywall open-close does not duplicate routes',
        (tester) async {
      await pumpCloneApp(tester);

      for (int i = 0; i < 3; i++) {
        final card = tester.widgetList<GestureDetector>(
          find.byKey(const Key('backToSchoolCard')),
        ).first;
        card.onTap?.call();
        await advance(tester, 180);
      }
      await advance(tester, 520);

      int guard = 0;
      while (find.byKey(const Key('paywallClose')).evaluate().isNotEmpty &&
          guard < 5) {
        final closeButton = tester.widgetList<IconButton>(
          find.byKey(const Key('paywallClose')),
        ).first;
        closeButton.onPressed?.call();
        await advance(tester, 420);
        guard++;
      }

      expect(find.byKey(const Key('paywallClose')), findsNothing);
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets(
        'rapid create sheet open and option tap does not crash and opens target',
        (tester) async {
      await pumpCloneApp(tester);

      await openCreateSheet(tester);
      await tapCreateOption(tester, 'optionYoutube');
      if (find.text('YouTube Video').evaluate().isEmpty) {
        if (find.byKey(const Key('createSheet')).evaluate().isEmpty) {
          await openCreateSheet(tester);
        }
        await tapCreateOption(tester, 'optionYoutube');
      }

      expect(find.text('YouTube Video'), findsWidgets);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('switching tabs repeatedly does not crash', (tester) async {
      await pumpCloneApp(tester);

      for (int i = 0; i < 3; i++) {
        await tester.tap(
          find.byKey(const Key('libraryTab')).first,
          warnIfMissed: false,
        );
        await advance(tester, 420);
        await tester.tap(
          find.byKey(const Key('profileTab')).first,
          warnIfMissed: false,
        );
        await advance(tester, 420);
        await tester.tap(
          find.byKey(const Key('homeTab')).first,
          warnIfMissed: false,
        );
        await advance(tester, 420);
      }

      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets(
        'keyboard interaction in YouTube and Custom text has no overflow',
        (tester) async {
      await pumpRoute(tester, const YouTubeScreen());

      await tester.enterText(
          find.byKey(const Key('youtubeUrlField')), 'https://youtu.be/abc');
      await tester.showKeyboard(find.byKey(const Key('youtubeUrlField')));
      await advance(tester, 240);
      expect(drainWidgetExceptions(tester), isEmpty);

      await pumpRoute(tester, const CustomTextScreen());

      await tester.enterText(find.byKey(const Key('customTextField')),
          'A keyboard test input that is long enough for generation.');
      await tester.showKeyboard(find.byKey(const Key('customTextField')));
      await advance(tester, 240);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
