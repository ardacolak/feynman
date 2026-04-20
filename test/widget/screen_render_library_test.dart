import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('library screen renders search shell', (tester) async {
    await pumpRoute(tester, const LibraryScreen());

    expect(find.byKey(const Key('librarySearch')), findsOneWidget);
    expect(find.byKey(const Key('librarySearchInput')), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
