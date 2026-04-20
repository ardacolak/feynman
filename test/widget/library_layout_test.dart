import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';

import '../support/test_utils.dart';

List<Object> _allExceptions(WidgetTester tester) {
  final errors = <Object>[];
  Object? error = tester.takeException();
  while (error != null) {
    errors.add(error);
    error = tester.takeException();
  }
  return errors;
}

Future<void> _pumpLibraryScreen(
  WidgetTester tester, {
  required Size size,
  required String languageCode,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await LocaleController.instance.setLanguage(languageCode);
  await tester.pumpWidget(
    MaterialApp(
      locale: LocaleController.instance.locale,
      supportedLocales: LocaleController.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const LibraryScreen(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await prepareTestPrefs();
    await LibraryStore.instance.ensureInitialized();
    for (var index = 0; index < 12; index++) {
      await LibraryStore.instance.addGeneratedWork(
        title: 'Scroll Note $index',
        source: 'Widget Test',
        editableBody: 'Body for scroll note $index',
      );
    }
  });

  testWidgets('library screen stays overflow-free on narrow Turkish layouts', (
    tester,
  ) async {
    await _pumpLibraryScreen(
      tester,
      size: const Size(320, 640),
      languageCode: 'tr',
    );

    expect(find.text('Kütüphanem'), findsOneWidget);
    expect(_allExceptions(tester), isEmpty);

    await tester.scrollUntilVisible(
      find.text('Scroll Note 11'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Scroll Note 11'), findsOneWidget);
    expect(_allExceptions(tester), isEmpty);
  });

  testWidgets('library screen stays overflow-free on common English layouts', (
    tester,
  ) async {
    await _pumpLibraryScreen(
      tester,
      size: const Size(390, 844),
      languageCode: 'en',
    );

    expect(find.text('My Library'), findsOneWidget);
    expect(find.byKey(const Key('libraryFolderFilterButton')), findsOneWidget);
    expect(_allExceptions(tester), isEmpty);
  });
}
