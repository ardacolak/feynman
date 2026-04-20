import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/change_language_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('change language screen renders locale options', (tester) async {
    await pumpRoute(tester, const ChangeLanguageScreen());

    expect(find.byKey(const Key('lang_en')), findsOneWidget);
    expect(find.byKey(const Key('lang_tr')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
