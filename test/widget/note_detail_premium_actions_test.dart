import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_ai_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/note_detail_screen.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

import '../support/test_utils.dart';

class _PushObserver extends NavigatorObserver {
  int pushCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushCount += 1;
    super.didPush(route, previousRoute);
  }
}

LibraryWork _detailNote() {
  return LibraryWork(
    id: 'detail_note',
    title: 'Momentum Basics',
    dateTime: DateTime.utc(2026, 3, 5, 10),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: LibraryStore.allNotesId,
    source: 'Lesson',
    transcript: 'Momentum equals mass times velocity.',
    editableBody: 'Momentum depends on mass and velocity.',
    summary: 'A note about momentum.',
    keyPoints: <String>['Momentum depends on velocity'],
    citations: <SourceCitation>[
      const SourceCitation(
        label: 'Lesson',
        snippet: 'Momentum equals mass times velocity.',
      ),
    ],
  );
}

LibraryAiService _fakeAiService() {
  var askCount = 0;
  return LibraryAiService(
    enabled: true,
    model: 'test-model',
    useVertexBackend: false,
    location: 'us-central1',
    requestRunner: (request) async {
      if (request.prompt.contains('Translate the supplied note')) {
        return LibraryAiResponse(
          text: jsonEncode(<String, Object>{
            'title': 'Momentum Basics (Translated)',
            'summary': 'An English preview for the translated note.',
            'keyPoints': <String>[
              'Momentum depends on mass',
              'Momentum depends on velocity',
            ],
            'editableBody': 'Translated body for the note.',
            'transcript': 'Translated transcript for the note.',
          }),
        );
      }

      askCount += 1;
      return LibraryAiResponse(
        text: jsonEncode(<String, Object>{
          'answer': 'Answer $askCount based on the saved note.',
        }),
      );
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await SubscriptionService.instance.resetForTesting();
    await LibraryStore.instance.ensureInitialized();
  });

  testWidgets('free users can open translate while premium locks are passive', (
    tester,
  ) async {
    final observer = _PushObserver();
    await pumpRoute(
      tester,
      NoteDetailScreen(note: _detailNote()),
      navigatorObservers: <NavigatorObserver>[observer],
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('noteActionTranslate')),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('noteActionTranslate')));
    await tester.pumpAndSettle();

    expect(find.text('Translate is Premium'), findsNothing);
    expect(find.text('View Premium'), findsNothing);
    expect(find.byKey(const Key('translateGenerateButton')), findsOneWidget);
    expect(observer.pushCount, greaterThan(1));
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('premium translate flow saves a translated note copy', (
    tester,
  ) async {
    final original = _detailNote();
    final initialCount = libraryWorksNotifier.value.length;

    await pumpRoute(
      tester,
      TranslateNoteScreen(
        note: original,
        aiService: _fakeAiService(),
      ),
    );
    expect(find.byKey(const Key('translateGenerateButton')), findsOneWidget);
    await tester.tap(find.byKey(const Key('translateGenerateButton')));
    await advance(tester, 900);

    expect(find.text('Translation Preview'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('translateSaveCopyButton')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('translateSaveCopyButton')));
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 800));
    });
    await tester.pumpAndSettle();
    await advance(tester, 700);

    final translated = libraryWorksNotifier.value.firstWhere(
      (work) => work.title == 'Momentum Basics (English)',
    );

    expect(
        libraryWorksNotifier.value.length, greaterThanOrEqualTo(initialCount));
    expect(translated.source, 'AI Translation');
    expect(
      translated.sourceMetadata['Translated from note'],
      original.id,
    );
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('ask ai history persists while note detail stays open', (
    tester,
  ) async {
    await pumpRoute(
      tester,
      NoteDetailScreen(
        note: _detailNote(),
        aiService: _fakeAiService(),
        premiumFeatureAccessHandler: (_, __) async => true,
      ),
    );

    await tester.tap(find.byKey(const Key('noteBottomAskAi')));
    await advance(tester, 700);
    await tester.enterText(
        find.byKey(const Key('askAiInput')), 'What is momentum?');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await advance(tester, 900);

    expect(find.text('What is momentum?'), findsOneWidget);
    expect(find.text('Answer 1 based on the saved note.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await advance(tester, 500);
    await tester.tap(find.byKey(const Key('noteBottomAskAi')));
    await advance(tester, 500);

    expect(find.text('What is momentum?'), findsOneWidget);
    expect(find.text('Answer 1 based on the saved note.'), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
