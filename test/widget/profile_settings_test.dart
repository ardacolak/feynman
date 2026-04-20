import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';

import '../support/test_utils.dart';

class _PushObserver extends NavigatorObserver {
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

  group('Profile settings navigation', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('all profile rows navigate to correct screens', (tester) async {
      final observer = _PushObserver();
      await pumpRoute(
        tester,
        const ProfileScreen(),
        navigatorObservers: [observer],
      );
      expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);

      const routes = <String>[
        'accountStatusRow',
        'versionRow',
        'rateRow',
        'shareRow',
        'changeLanguageRow',
        'helpRow',
        'privacyRow',
        'termsRow',
        'deleteAccountRow',
      ];

      for (final rowKey in routes) {
        final rowFinder = find.byKey(Key(rowKey));
        await tester.ensureVisible(rowFinder);
        await advance(tester, 180);
        final pushBeforeTap = observer.pushCount;
        await tester.tap(rowFinder, warnIfMissed: false);
        await advance(tester, 900);
        expect(observer.pushCount, greaterThan(pushBeforeTap));

        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.pop();
        await advance(tester, 520);
        expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);
      }
    });

    testWidgets('logout row opens confirmation dialog and closes properly',
        (tester) async {
      await pumpRoute(tester, const ProfileScreen());

      final logoutFinder = find.byKey(const Key('logoutRow'));
      await tester.ensureVisible(logoutFinder);
      await advance(tester, 200);
      await tester.tap(logoutFinder, warnIfMissed: false);
      await advance(tester, 250);

      final l10n = appLocalizationsForLocale(LocaleController.instance.locale);
      expect(find.text(l10n.logoutQuestion), findsOneWidget);
      expect(find.text(l10n.logoutPrompt), findsOneWidget);

      await tester.tap(find.text(l10n.cancel));
      await advance(tester, 260);
      expect(find.text(l10n.logoutQuestion), findsNothing);
      expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);
    });

    testWidgets('profile keeps goals row without inline streak card',
        (tester) async {
      await pumpRoute(tester, const ProfileScreen());

      expect(find.byKey(const Key('goalsStreakRow')), findsOneWidget);
      expect(find.byKey(const Key('streakSummaryCard')), findsNothing);
    });

    testWidgets('plus button opens create sheet on profile', (tester) async {
      await pumpRoute(tester, const ProfileScreen());

      final plusFinder = find.byKey(const Key('plusButton'));
      expect(plusFinder, findsOneWidget);

      await tester.tap(plusFinder, warnIfMissed: false);
      await advance(tester, 420);

      expect(find.byKey(const Key('createSheet')), findsOneWidget);
    });
  });
}
