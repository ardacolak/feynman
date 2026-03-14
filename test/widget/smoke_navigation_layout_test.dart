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

  testWidgets('no overflow exceptions in common phone sizes', (tester) async {
    const sizes = [
      Size(390, 844),
      Size(393, 852),
      Size(430, 932),
    ];

    for (final size in sizes) {
      await pumpCloneApp(tester, size: size);
      await tester.pump(const Duration(milliseconds: 300));
      expect(drainWidgetExceptions(tester), isEmpty);
    }
  });
}
