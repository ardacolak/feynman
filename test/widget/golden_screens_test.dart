import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/paywall_screen.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/change_language_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Golden tests', () {
    setUp(() async {
      await prepareTestPrefs();
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('home screen golden', (tester) async {
      await pumpCloneApp(tester);
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/home_screen.png'),
      );
    });

    testWidgets('paywall screen golden', (tester) async {
      await pumpRoute(tester, const PaywallScreen());
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/paywall_screen.png'),
      );
    });

    testWidgets('library screen golden', (tester) async {
      await pumpRoute(tester, const LibraryScreen());
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/library_screen.png'),
      );
    });

    testWidgets('profile screen golden', (tester) async {
      await pumpRoute(tester, const ProfileScreen());
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/profile_screen.png'),
      );
    });

    testWidgets('change language screen golden', (tester) async {
      await pumpRoute(tester, const ChangeLanguageScreen());
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('goldens/change_language_screen.png'),
      );
    });

    testWidgets('create sheet opened golden', (tester) async {
      await pumpCloneApp(tester);
      final context = tester.element(find.byType(Scaffold).first);
      showCreateSheet(context);
      await advance(tester, 420);
      await expectLater(
        find.byKey(const Key('createSheet')),
        matchesGoldenFile('goldens/create_sheet.png'),
      );
    });
  });
}
