import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/feynman/feynman_hero_art.dart';
import 'package:ogrenme_ui_clone/screens/feynman/feynman_topic_prompt_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Feynman topic prompt screen', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    testWidgets('renders the animated hero and composer', (tester) async {
      final composer = find.byKey(const Key('feynmanPromptComposer'));
      final topicInput = find.byKey(const Key('feynmanPromptTopicInput'));
      final submitButton = find.byKey(const Key('feynmanPromptSubmitButton'));

      await pumpRoute(tester, const FeynmanTopicPromptScreen());

      expect(find.byType(FeynmanPromptHeroBadge), findsOneWidget);
      expect(composer, findsOneWidget);
      expect(topicInput, findsOneWidget);
      expect(submitButton, findsOneWidget);
      expect(tester.widget<IconButton>(submitButton).onPressed, isNull);

      await tester.tap(composer);
      await advance(tester, 120);

      expect(tester.widget<TextField>(topicInput).focusNode?.hasFocus, isTrue);

      await tester.enterText(topicInput, 'Momentum');
      await advance(tester, 120);

      expect(tester.widget<IconButton>(submitButton).onPressed, isNotNull);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
