import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_from_text_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/youtube_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LocaleController.instance.setLanguage('en');
  });

  testWidgets('keyboard interaction in YouTube and Custom text has no overflow',
      (tester) async {
    await pumpRoute(tester, const YouTubeScreen());

    await tester.enterText(
      find.byKey(const Key('youtubeUrlField')),
      'https://youtu.be/abc',
    );
    await tester.showKeyboard(find.byKey(const Key('youtubeUrlField')));
    await advance(tester, 240);
    expect(drainWidgetExceptions(tester), isEmpty);

    await pumpRoute(tester, const GenerateFromTextScreen());

    await tester.enterText(
      find.byKey(const Key('generateFromTextInput')),
      'A keyboard test input that is long enough for generation.',
    );
    await tester.showKeyboard(find.byKey(const Key('generateFromTextInput')));
    await advance(tester, 240);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
