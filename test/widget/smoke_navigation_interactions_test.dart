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

  testWidgets(
      'home interactions: language screen open/back and create card opens create sheet',
      (tester) async {
    await pumpCloneApp(tester);

    final languagePill = find.byKey(const Key('languagePill'));
    await tester.ensureVisible(languagePill);
    await tester.tap(languagePill, warnIfMissed: false);
    await advance(tester, 600);
    if (find.byKey(const Key('lang_en')).evaluate().isEmpty) {
      await tester.tapAt(tester.getCenter(languagePill));
      await advance(tester, 600);
    }
    expect(find.byKey(const Key('lang_en')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await advance(tester, 420);
    expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('createNotesCard')),
      warnIfMissed: false,
    );
    await advance(tester, 420);
    expect(find.byKey(const Key('createSheet')), findsOneWidget);
    expect(find.text('Create Note/Game/Learning'), findsOneWidget);
  });
}
