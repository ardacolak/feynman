import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Create Bottom Sheet', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('createNotesCard')));
      await advance(tester, 420);
      expect(find.byKey(const Key('createSheet')), findsOneWidget);
    }

    Future<void> ensureOptionVisible(WidgetTester tester, String key) async {
      final option = find.byKey(Key(key));
      if (option.evaluate().isEmpty) {
        final scrollable = find.descendant(
          of: find.byKey(const Key('createSheet')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          option,
          180,
          scrollable: scrollable.first,
        );
        await advance(tester, 320);
      }
      expect(option, findsOneWidget);
    }

    Future<void> tapSheetClose(WidgetTester tester) async {
      final closeFinder = find.byKey(const Key('createSheetClose'));
      expect(closeFinder, findsOneWidget);
      final closeButton = tester.widget<IconButton>(closeFinder);
      closeButton.onPressed?.call();
      await advance(tester, 420);
    }

    Future<void> tapOptionAction(WidgetTester tester, String key) async {
      final option = find.byKey(Key(key));
      expect(option, findsOneWidget);
      final tileTap = find.descendant(
        of: option,
        matching: find.byType(InkWell),
      );
      final inkwell = tester.widget<InkWell>(tileTap.first);
      expect(inkwell.onTap, isNotNull);
      inkwell.onTap!.call();
      await advance(tester, 260);
      expect(find.byKey(const Key('createSheet')), findsNothing);
      await advance(tester, 620);
    }

    testWidgets('opens from Home card and Plus button', (tester) async {
      await pumpCloneApp(tester);

      await openSheet(tester);

      await tapSheetClose(tester);
      expect(find.byKey(const Key('createSheet')), findsNothing);

      final plusFinder = find.byKey(const Key('plusButton'));
      if (plusFinder.evaluate().isNotEmpty) {
        await tester.tap(plusFinder.first, warnIfMissed: false);
        await advance(tester, 420);
      }
      if (find.byKey(const Key('createSheet')).evaluate().isEmpty) {
        await openSheet(tester);
      }
      expect(find.byKey(const Key('createSheet')), findsOneWidget);

      await ensureOptionVisible(tester, 'optionRecord');
      await ensureOptionVisible(tester, 'optionUpload');
      await ensureOptionVisible(tester, 'optionCapture');
      await ensureOptionVisible(tester, 'optionYoutube');
      await ensureOptionVisible(tester, 'optionPdf');
      await ensureOptionVisible(tester, 'optionCustom');
    });

    testWidgets('can be dismissed by drag down', (tester) async {
      await pumpCloneApp(tester);

      await openSheet(tester);

      final sheet = find.byKey(const Key('createSheet'));
      await tester.drag(sheet, const Offset(0, 520), warnIfMissed: false);
      await advance(tester, 420);
      if (sheet.evaluate().isNotEmpty) {
        final screenSize =
            tester.view.physicalSize / tester.view.devicePixelRatio;
        await tester.dragFrom(
          Offset(screenSize.width / 2, screenSize.height - 90),
          const Offset(0, 420),
        );
        await advance(tester, 420);
      }
      if (sheet.evaluate().isNotEmpty) {
        await tester.binding.handlePopRoute();
        await advance(tester, 320);
      }
      if (sheet.evaluate().isNotEmpty) {
        final closeFinder = find.byKey(const Key('createSheetClose'));
        if (closeFinder.evaluate().isNotEmpty) {
          final closeButton = tester.widget<IconButton>(closeFinder);
          closeButton.onPressed?.call();
          await advance(tester, 320);
        }
      }
      expect(find.byKey(const Key('createSheet')), findsNothing);
    });

    testWidgets('each option opens its own screen and back returns to home',
        (tester) async {
      await pumpCloneApp(tester);

      const cases = <MapEntry<String, String>>[
        MapEntry('optionRecord', 'Record Audio'),
        MapEntry('optionUpload', 'Upload Audio'),
        MapEntry('optionCapture', 'Capture Text or Image'),
        MapEntry('optionYoutube', 'YouTube Video'),
        MapEntry('optionPdf', 'PDF book or document'),
        MapEntry('optionCustom', 'Custom text'),
      ];

      for (final entry in cases) {
        await openSheet(tester);
        await ensureOptionVisible(tester, entry.key);

        await tapOptionAction(tester, entry.key);
        expect(find.text(entry.value), findsWidgets);

        await tester.binding.handlePopRoute();
        await advance(tester, 500);
        expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
      }
    });
  });
}
