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

  Future<void> openCreateSheet(WidgetTester tester) async {
    final context = tester.element(find.byType(Scaffold).first);
    showCreateSheet(context);
    await advance(tester, 420);
    expect(find.byKey(const Key('createSheet')), findsOneWidget);
  }

  Future<void> tapCreateOption(WidgetTester tester, String optionKey) async {
    final optionFinder = find.byKey(Key(optionKey));
    expect(optionFinder, findsOneWidget);
    final inkwellFinder = find.descendant(
      of: optionFinder,
      matching: find.byType(InkWell),
    );
    final inkwell = tester.widget<InkWell>(inkwellFinder.first);
    inkwell.onTap?.call();
    await advance(tester, 700);
  }

  testWidgets(
      'rapid create sheet open and option tap does not crash and opens target',
      (tester) async {
    await pumpCloneApp(tester);

    await openCreateSheet(tester);
    await tapCreateOption(tester, 'optionYoutube');
    if (find.text('YouTube Video').evaluate().isEmpty) {
      if (find.byKey(const Key('createSheet')).evaluate().isEmpty) {
        await openCreateSheet(tester);
      }
      await tapCreateOption(tester, 'optionYoutube');
    }

    expect(find.text('YouTube Video'), findsWidgets);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
