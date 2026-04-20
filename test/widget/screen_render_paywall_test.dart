import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/subscription/presentation/screens/paywall_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('paywall screen renders plans and CTA', (tester) async {
    await pumpRoute(tester, const PaywallScreen());

    expect(find.byKey(const Key('planWeekly')), findsOneWidget);
    expect(find.byKey(const Key('planYearly')), findsOneWidget);
    expect(find.byKey(const Key('planMonthly')), findsOneWidget);
    expect(find.byKey(const Key('paywallCTA')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
