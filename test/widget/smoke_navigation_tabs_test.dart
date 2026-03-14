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

  testWidgets('bottom nav taps do not crash and controls stay available',
      (tester) async {
    await pumpCloneApp(tester);

    await tester.tap(
      find.byKey(const Key('libraryTab')).first,
      warnIfMissed: false,
    );
    await advance(tester, 1200);
    expect(drainWidgetExceptions(tester), isEmpty);

    await tester.tap(
      find.byKey(const Key('profileTab')).first,
      warnIfMissed: false,
    );
    await advance(tester, 1200);
    expect(drainWidgetExceptions(tester), isEmpty);

    await tester.tap(
      find.byKey(const Key('homeTab')).first,
      warnIfMissed: false,
    );
    await advance(tester, 1000);
    expect(find.byKey(const Key('homeTab')), findsWidgets);
    expect(find.byKey(const Key('libraryTab')), findsWidgets);
    expect(find.byKey(const Key('profileTab')), findsWidgets);
  });
}
