import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/auth/auth_service.dart';
import 'package:ogrenme_ui_clone/screens/auth/welcome_login_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Welcome login screen', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    testWidgets('skip for now button continues without Google sign-in',
        (tester) async {
      var guestContinued = false;

      await pumpRoute(
        tester,
        WelcomeLoginScreen(
          authService: AuthService.instance,
          onContinueAsGuest: () async {
            guestContinued = true;
          },
        ),
      );

      final skipButton = find.byKey(const Key('skipForNowButton'));
      expect(skipButton, findsOneWidget);

      await tester.tap(skipButton, warnIfMissed: false);
      await advance(tester, 250);

      expect(guestContinued, isTrue);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
