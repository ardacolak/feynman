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

  testWidgets('rapid paywall open-close does not duplicate routes',
      (tester) async {
    await pumpCloneApp(tester);

    for (int i = 0; i < 3; i++) {
      final card = tester
          .widgetList<GestureDetector>(
            find.byKey(const Key('backToSchoolCard')),
          )
          .first;
      card.onTap?.call();
      await advance(tester, 180);
    }
    await advance(tester, 520);

    int guard = 0;
    while (find.byKey(const Key('paywallClose')).evaluate().isNotEmpty &&
        guard < 5) {
      final closeButton = tester
          .widgetList<IconButton>(
            find.byKey(const Key('paywallClose')),
          )
          .first;
      closeButton.onPressed?.call();
      await advance(tester, 420);
      guard++;
    }

    expect(find.byKey(const Key('paywallClose')), findsNothing);
    expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
