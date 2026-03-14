import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('switching tabs repeatedly does not crash', (tester) async {
    await pumpCloneApp(tester);

    for (int i = 0; i < 3; i++) {
      await tester.tap(
        find.byKey(const Key('libraryTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 420);
      await tester.tap(
        find.byKey(const Key('profileTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 420);
      await tester.tap(
        find.byKey(const Key('homeTab')).first,
        warnIfMissed: false,
      );
      await advance(tester, 420);
    }

    expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
