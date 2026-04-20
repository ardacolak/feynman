import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/auth/presentation/screens/welcome_login_screen.dart';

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
      expect(find.byKey(const Key('googleSignInButton')), findsOneWidget);

      await tester.tap(skipButton, warnIfMissed: false);
      await advance(tester, 250);

      expect(guestContinued, isTrue);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('legal links trigger their actions', (tester) async {
      var termsTapped = false;
      var privacyTapped = false;

      await pumpRoute(
        tester,
        WelcomeLoginScreen(
          authService: AuthService.instance,
          onTermsTap: () {
            termsTapped = true;
          },
          onPrivacyTap: () {
            privacyTapped = true;
          },
        ),
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('termsOfServiceLink')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await advance(tester, 150);

      await tester.tap(find.byKey(const Key('termsOfServiceLink')));
      await advance(tester, 250);
      expect(termsTapped, isTrue);

      await tester.tap(find.byKey(const Key('privacyPolicyLink')));
      await advance(tester, 250);
      expect(privacyTapped, isTrue);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
