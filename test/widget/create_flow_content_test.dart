import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/voice_upload_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/capture_text_image_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_from_text_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_result_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/generate_from_pdf_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/record_audio_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/screens/youtube_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Create flows content', () {
    setUp(() async {
      await prepareTestPrefs(values: {
        'subscription.current_plan': 'yearly',
      });
    });

    testWidgets('Record Audio toggles and timer advances', (tester) async {
      await pumpRoute(tester, const RecordAudioScreen());

      expect(find.byKey(const Key('recordAudioToggle')), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('recordAudioToggle')));
      await advance(tester, 80);
      expect(find.text('Recording...'), findsOneWidget);

      await advance(tester, 1100);
      expect(find.text('00:01'), findsOneWidget);

      await tester.tap(find.byKey(const Key('recordGenerateButton')));
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Record Audio timer stops after screen disposed',
        (tester) async {
      await pumpRoute(tester, const RecordAudioScreen());
      await tester.tap(find.byKey(const Key('recordAudioToggle')));
      await advance(tester, 1100);
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await advance(tester, 2000);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Upload Audio selects file and generate action is stable',
        (tester) async {
      await pumpRoute(tester, const UploadAudioScreen());

      await tester.tap(find.byKey(const Key('uploadAudioSelect')));
      await advance(tester, 250);
      expect(find.text('lecture_audio_01.mp3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('uploadGenerateButton')));
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Capture Text or Image supports paste and generate action',
        (tester) async {
      await pumpRoute(tester, const CaptureTextImageScreen());

      await tester.tap(find.byKey(const Key('pasteTextButton')));
      await advance(tester, 220);
      expect(find.textContaining('sample captured text'), findsOneWidget);

      await tester.tap(find.byKey(const Key('captureGenerateButton')));
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Capture Text or Image blocks empty generation',
        (tester) async {
      await pumpRoute(tester, const CaptureTextImageScreen());

      await tester.tap(find.byKey(const Key('captureGenerateButton')));
      await advance(tester, 220);

      expect(find.text('Capture an image or enter text first'), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('YouTube validates invalid URL and handles valid URL',
        (tester) async {
      await pumpRoute(tester, const YouTubeScreen());

      await tester.enterText(
        find.byKey(const Key('youtubeUrlField')),
        'https://example.com/video',
      );
      await tester.tap(find.byKey(const Key('youtubeGenerateButton')));
      await advance(tester, 240);
      expect(find.text('Please enter a valid YouTube URL'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('youtubeUrlField')),
        'https://www.youtube.com/watch?v=abc123',
      );
      await tester.tap(find.byKey(const Key('youtubeGenerateButton')));
      await advance(tester, 120);
      await advance(tester, 700);
      expect(find.text('Please enter a valid YouTube URL'), findsNothing);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('premium generation shows paywall gate when locks are enabled',
        (tester) async {
      if (!PremiumAccessPolicy.locksEnabled) return;

      await SubscriptionService.instance.seedCurrentPlanForTesting(
        SubscriptionPlan.free,
      );
      await pumpRoute(tester, const YouTubeScreen());

      await tester.enterText(
        find.byKey(const Key('youtubeUrlField')),
        'https://www.youtube.com/watch?v=abc123',
      );
      await tester.tap(find.byKey(const Key('youtubeGenerateButton')));
      await advance(tester, 300);

      expect(find.text('YouTube Video is Premium'), findsOneWidget);
      expect(find.text('View Premium'), findsOneWidget);

      await tester.tap(find.text('Not now'));
      await advance(tester, 220);

      expect(find.text('YouTube Video is Premium'), findsNothing);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('PDF select and generate action is stable', (tester) async {
      await pumpRoute(tester, const GenerateFromPdfScreen());

      await tester.tap(find.byKey(const Key('generateFromPdfUploadCard')));
      await advance(tester, 250);
      expect(find.text('biology_notes.pdf'), findsOneWidget);

      await tester.tap(find.byKey(const Key('generateFromPdfGenerateButton')));
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Custom text enforces minimum and generate action is stable',
        (tester) async {
      await pumpRoute(tester, const GenerateFromTextScreen());

      final generateFinder = find.byKey(const Key('generateFromTextButton'));
      final initialButton = tester.widget<ElevatedButton>(generateFinder);
      expect(initialButton.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('generateFromTextInput')),
        'too short text',
      );
      await advance(tester, 160);
      final shortButton = tester.widget<ElevatedButton>(generateFinder);
      expect(shortButton.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('generateFromTextInput')),
        'This is a long enough custom text for generation.',
      );
      await advance(tester, 220);
      final validButton = tester.widget<ElevatedButton>(generateFinder);
      expect(validButton.onPressed, isNotNull);

      await tester.tap(generateFinder);
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('Result screen action buttons behave correctly',
        (tester) async {
      await pumpRoute(
        tester,
        const GenerateResultScreen(
          result: GenerationResult(
            source: 'Unit Test',
            title: 'Biology Chapter One',
            summary: 'A structured biology summary for widget tests.',
            keyPoints: ['Cells', 'DNA', 'Energy transfer'],
            transcript: 'biology chapter one transcript',
            noteBody: 'biology chapter one note body',
          ),
        ),
      );
      expect(find.byKey(const Key('resultCreateNotesButton')), findsOneWidget);
      expect(find.byKey(const Key('resultCreateQuizButton')), findsOneWidget);
      expect(find.byKey(const Key('resultBackHomeButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('resultCreateNotesButton')));
      await advance(tester, 220);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(find.byKey(const Key('resultCreateQuizButton')));
      await advance(tester, 220);
      expect(drainWidgetExceptions(tester), isEmpty);

      await tester.tap(find.byKey(const Key('resultBackHomeButton')));
      await advance(tester, 300);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}
