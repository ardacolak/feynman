import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/feynman/presentation/screens/feynman_explore_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Feynman explore flow', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    testWidgets('supports topic selection, analysis, rewrite and final summary',
        (tester) async {
      final topicInput = find.byKey(const Key('feynmanTopicInput'));
      final topicSubmitButton = find.byKey(const Key('feynmanSubmitButton'));
      final startButton = find.byKey(const Key('feynmanStartButton'));
      final firstExplanationInput =
          find.byKey(const Key('feynmanFirstExplanationInput'));
      final analyzeButton = find.byKey(const Key('feynmanAnalyzeButton'));
      final analysisCard = find.byKey(const Key('feynmanAnalysisCard'));
      final rewriteStartButton =
          find.byKey(const Key('feynmanRewriteStartButton'));
      final rewriteInput = find.byKey(const Key('feynmanRewriteInput'));
      final rewriteSubmitButton =
          find.byKey(const Key('feynmanRewriteSubmitButton'));
      final finalSummaryCard = find.byKey(const Key('feynmanFinalSummaryCard'));

      await pumpRoute(tester, const FeynmanExploreScreen());

      expect(find.byKey(const Key('feynmanSectionTitle')), findsOneWidget);
      expect(find.byKey(const Key('feynmanTopicCard')), findsNothing);

      await tester.enterText(topicInput, 'Fotosentez');
      await advance(tester, 120);
      await tester.ensureVisible(topicSubmitButton);
      await tester.tap(topicSubmitButton, warnIfMissed: false);
      await advance(tester, 500);

      expect(find.byKey(const Key('feynmanTopicCard')), findsOneWidget);
      expect(startButton, findsOneWidget);

      await tester.ensureVisible(startButton);
      await tester.tap(startButton, warnIfMissed: false);
      await advance(tester, 650);

      expect(firstExplanationInput, findsOneWidget);
      await tester.ensureVisible(firstExplanationInput);
      await tester.enterText(
        firstExplanationInput,
        'Fotosentez, bitkinin gunes isigini kullanarak yiyecek hazirlamasidir. '
        'Cunku bitki buyumek icin enerjiye ihtiyac duyar. '
        'Ornegin yaprak bunu mutfak gibi kullanir.',
      );
      await advance(tester, 120);
      await tester.ensureVisible(analyzeButton);
      tester.widget<ElevatedButton>(analyzeButton).onPressed!.call();
      await advance(tester, 3500);
      await advance(tester, 120);

      expect(analysisCard, findsOneWidget);
      expect(rewriteStartButton, findsOneWidget);

      await tester.ensureVisible(rewriteStartButton);
      tester.widget<ElevatedButton>(rewriteStartButton).onPressed!.call();
      await advance(tester, 450);

      expect(rewriteInput, findsOneWidget);
      await tester.ensureVisible(rewriteInput);
      await tester.enterText(
        rewriteInput,
        'Fotosentez, bitkinin gunes isigini kullanarak kendine yiyecek '
        'hazirlamasidir. Yaprak bunu kucuk bir mutfak gibi yapar. '
        'Boylece bitki buyumek icin enerji toplar.',
      );
      await advance(tester, 120);
      await tester.ensureVisible(rewriteSubmitButton);
      tester.widget<ElevatedButton>(rewriteSubmitButton).onPressed!.call();
      await advance(tester, 3000);
      await advance(tester, 120);

      expect(finalSummaryCard, findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
