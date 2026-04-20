import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('profile screen renders settings rows', (tester) async {
    await pumpRoute(tester, const ProfileScreen());

    expect(find.byKey(const Key('accountStatusRow')), findsOneWidget);
    expect(find.byKey(const Key('versionRow')), findsOneWidget);
    expect(find.byKey(const Key('deleteAccountRow')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
