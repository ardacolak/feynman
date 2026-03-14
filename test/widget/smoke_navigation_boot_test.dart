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

  testWidgets('app boots and home base widgets render', (tester) async {
    await pumpCloneApp(tester);

    expect(find.byKey(const Key('homeTab')), findsWidgets);
    expect(find.byKey(const Key('libraryTab')), findsWidgets);
    expect(find.byKey(const Key('profileTab')), findsWidgets);
    expect(find.byKey(const Key('plusButton')), findsWidgets);
    expect(find.byKey(const Key('profileHeaderButton')), findsOneWidget);
    expect(find.byKey(const Key('languagePill')), findsOneWidget);
    expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
    expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
    expect(find.textContaining('Hi,'), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
