import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('create sheet renders available source options', (tester) async {
    await pumpCloneApp(tester);
    final context = tester.element(find.byType(Scaffold).first);
    showCreateSheet(context);
    await advance(tester, 420);

    expect(find.byKey(const Key('createSheet')), findsOneWidget);
    expect(find.byKey(const Key('optionPdf')), findsOneWidget);
    expect(find.byKey(const Key('optionYoutube')), findsOneWidget);
    expect(find.byKey(const Key('optionCustom')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
