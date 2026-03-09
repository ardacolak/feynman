import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

class _TestNavigatorObserver extends NavigatorObserver {
  int pushCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushCount++;
    super.didPush(route, previousRoute);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Smoke / Navigation', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('app boots and home base widgets render', (tester) async {
      await pumpCloneApp(tester);

      expect(find.byKey(const Key('homeTab')), findsWidgets);
      expect(find.byKey(const Key('libraryTab')), findsWidgets);
      expect(find.byKey(const Key('profileTab')), findsWidgets);
      expect(find.byKey(const Key('plusButton')), findsWidgets);
      expect(find.byKey(const Key('profileHeaderButton')), findsOneWidget);
      expect(find.byKey(const Key('languagePill')), findsOneWidget);
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
      expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
      expect(find.textContaining('Hi,'), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('no overflow exceptions in common phone sizes', (tester) async {
      const sizes = [
        Size(390, 844),
        Size(393, 852),
        Size(430, 932),
      ];

      for (final size in sizes) {
        await pumpCloneApp(tester, size: size);
        await tester.pump(const Duration(milliseconds: 300));
        expect(drainWidgetExceptions(tester), isEmpty);
      }
    });

    testWidgets('bottom nav taps do not crash and controls stay available',
        (tester) async {
      await pumpCloneApp(tester);

      await tester.tap(
        find.byKey(const Key('libraryTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 1200);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(
        find.byKey(const Key('profileTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 1200);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(
        find.byKey(const Key('homeTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 1000);
      expect(find.byKey(const Key('homeTab')), findsWidgets);
      expect(find.byKey(const Key('libraryTab')), findsWidgets);
      expect(find.byKey(const Key('profileTab')), findsWidgets);
    });

    testWidgets(
        'home interactions: language screen open/back and create card opens create sheet',
        (tester) async {
      await pumpCloneApp(tester);

      final languagePill = find.byKey(const Key('languagePill'));
      await tester.ensureVisible(languagePill);
      await tester.tap(languagePill, warnIfMissed: false);
      await advance(tester, 600);
      if (find.byKey(const Key('lang_en')).evaluate().isEmpty) {
        await tester.tapAt(tester.getCenter(languagePill));
        await advance(tester, 600);
      }
      expect(find.byKey(const Key('lang_en')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await advance(tester, 420);
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);

      await tester.tap(
        find.byKey(const Key('createNotesCard')),
        warnIfMissed: false,
      );
      await advance(tester, 420);
      expect(find.byKey(const Key('createSheet')), findsOneWidget);
      expect(find.text('Create Note/Game/Learning'), findsOneWidget);
    });

    testWidgets('home profile header opens profile screen', (tester) async {
      final observer = _TestNavigatorObserver();
      await pumpRoute(
        tester,
        const HomeScreen(),
        navigatorObservers: [observer],
      );
      await advance(tester, 900);

      final profileHeader = find.byKey(const Key('profileHeaderButton'));
      final profileHeaderButton = tester.widget<InkWell>(profileHeader);
      final initialPushCount = observer.pushCount;
      profileHeaderButton.onTap?.call();
      await advance(tester, 200);

      expect(observer.pushCount, greaterThan(initialPushCount));
      expect(find.byKey(const Key('profileTab')), findsWidgets);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
