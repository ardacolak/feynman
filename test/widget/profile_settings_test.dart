import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';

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
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      final observer = _PushObserver();
      await tester.pumpWidget(
        MaterialApp(
          home: const ProfileScreen(),
          navigatorObservers: [observer],
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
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

      expect(find.text('Logout?'), findsOneWidget);
      expect(find.text('You will need to sign in again.'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await advance(tester, 260);
      expect(find.text('Logout?'), findsNothing);
      expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);
    });
  });
}
