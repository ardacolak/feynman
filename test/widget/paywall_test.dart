import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Paywall', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('renders and close/restore are interactive', (tester) async {
      await pumpRoute(tester, const PaywallScreen());

      expect(find.byKey(const Key('paywallClose')), findsOneWidget);
      expect(find.byKey(const Key('paywallRestore')), findsOneWidget);
      expect(find.byKey(const Key('paywallCTA')), findsOneWidget);
      expect(find.byKey(const Key('planWeekly')), findsOneWidget);
      expect(find.byKey(const Key('planYearly')), findsOneWidget);
      expect(find.byKey(const Key('planMonthly')), findsOneWidget);

      await tester.tap(find.byKey(const Key('paywallRestore')));
      await advance(tester, 220);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.ensureVisible(find.byKey(const Key('paywallCTA')));
      await tester.tap(
        find.byKey(const Key('paywallCTA')),
        warnIfMissed: false,
      );
      await advance(tester, 220);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(find.byKey(const Key('paywallClose')));
      await advance(tester, 220);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('default selected plan is yearly and changes on tap',
        (tester) async {
      await pumpRoute(tester, const PaywallScreen());

      Finder checkedIn(Key planKey) => find.descendant(
            of: find.byKey(planKey),
            matching: find.byIcon(Icons.check_rounded),
          );

      expect(checkedIn(const Key('planYearly')), findsOneWidget);
      expect(checkedIn(const Key('planWeekly')), findsNothing);
      expect(checkedIn(const Key('planMonthly')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('planWeekly')));
      await tester.tap(
        find.byKey(const Key('planWeekly')),
        warnIfMissed: false,
      );
      await advance(tester, 260);
      expect(checkedIn(const Key('planWeekly')), findsOneWidget);
      expect(checkedIn(const Key('planYearly')), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('planMonthly')));
      await tester.tap(
        find.byKey(const Key('planMonthly')),
        warnIfMissed: false,
      );
      await advance(tester, 260);
      expect(checkedIn(const Key('planMonthly')), findsOneWidget);
      expect(checkedIn(const Key('planWeekly')), findsNothing);
    });
  });
}
