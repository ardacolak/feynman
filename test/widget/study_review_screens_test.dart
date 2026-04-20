import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/application/quiz_service.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/flashcards_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/note_quiz_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/study_review_ui.dart';

import '../support/test_utils.dart';

class _FakeFlashcardService extends FlashcardService {
  _FakeFlashcardService(this.cards);

  final List<StudyFlashcard> cards;

  @override
  Future<List<StudyFlashcard>> loadOrCreateForNote(LibraryWork note) async {
    return cards;
  }
}

class _FakeQuizService extends QuizService {
  _FakeQuizService(this.questions);

  final List<StudyQuizQuestion> questions;

  @override
  Future<List<StudyQuizQuestion>> loadOrCreateForNote(LibraryWork note) async {
    return questions;
  }
}

LibraryWork _studyNote() {
  return LibraryWork(
    id: 'study_note',
    title: 'Momentum Basics',
    dateTime: DateTime.utc(2026, 3, 5, 10),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: LibraryStore.allNotesId,
    source: 'Physics Lesson',
    transcript: 'Momentum equals mass times velocity.',
    editableBody:
        'Momentum depends on mass and velocity. It changes when force is applied over time.',
    summary: 'Momentum is the product of mass and velocity.',
    keyPoints: const <String>[
      'Momentum depends on velocity',
      'Force applied over time changes momentum',
    ],
  );
}

List<StudyFlashcard> _flashcards() {
  return const <StudyFlashcard>[
    StudyFlashcard(
      id: 'card_0',
      noteId: 'study_note',
      prompt: 'What is momentum?',
      answer: 'Momentum is mass multiplied by velocity.',
      hint: 'Starts with mass multiplied by...',
      sourceLabel: 'Physics Lesson',
      sourceSnippet: 'Momentum equals mass times velocity.',
      sortIndex: 0,
    ),
    StudyFlashcard(
      id: 'card_1',
      noteId: 'study_note',
      prompt: 'Why does momentum change?',
      answer: 'Momentum changes when force acts over time.',
      hint: 'Think about impulse.',
      sourceLabel: 'Physics Lesson',
      sourceSnippet:
          'Force applied over time changes the momentum of an object.',
      sortIndex: 1,
    ),
  ];
}

List<StudyQuizQuestion> _quizQuestions() {
  return const <StudyQuizQuestion>[
    StudyQuizQuestion(
      id: 'quiz_0',
      noteId: 'study_note',
      prompt: 'Which option best defines momentum?',
      options: <String>[
        'Mass multiplied by velocity',
        'Force divided by time',
        'Energy stored in motion',
        'Acceleration multiplied by distance',
      ],
      correctIndex: 0,
      explanation: 'Momentum is defined as mass times velocity.',
      sourceLabel: 'Physics Lesson',
      sourceSnippet: 'Momentum equals mass times velocity.',
      sortIndex: 0,
    ),
    StudyQuizQuestion(
      id: 'quiz_1',
      noteId: 'study_note',
      prompt: 'What changes momentum according to the note?',
      options: <String>[
        'Color and shape',
        'Force acting over time',
        'Temperature alone',
        'Only the object name',
      ],
      correctIndex: 1,
      explanation: 'A force applied over time changes momentum.',
      sourceLabel: 'Physics Lesson',
      sourceSnippet:
          'Force applied over time changes the momentum of an object.',
      sortIndex: 1,
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
  });

  testWidgets(
      'flashcards screen renders deck layout and resets reveal on swipe',
      (tester) async {
    await pumpRoute(
      tester,
      FlashcardsScreen(
        note: _studyNote(),
        flashcardService: _FakeFlashcardService(_flashcards()),
      ),
      size: const Size(390, 844),
      languageCode: 'en',
    );
    await advance(tester, 700);

    expect(find.byKey(const Key('flashcardsHero')), findsOneWidget);
    expect(find.byKey(const Key('flashcardsDeckPageView')), findsOneWidget);
    expect(find.byKey(const Key('flashcardsStudyDock')), findsOneWidget);
    expect(find.text('What is momentum?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('flashcardsToggleAnswerButton')));
    await advance(tester, 320);

    expect(
        find.text('Momentum is mass multiplied by velocity.'), findsOneWidget);

    await tester.drag(
      find.byKey(const Key('flashcardsDeckPageView')),
      const Offset(-320, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Why does momentum change?'), findsOneWidget);
    expect(find.text('Momentum is mass multiplied by velocity.'), findsNothing);
    expect(find.text('Show answer'), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('quiz screen renders feed layout, advances, and shows summary',
      (tester) async {
    await pumpRoute(
      tester,
      NoteQuizScreen(
        note: _studyNote(),
        quizService: _FakeQuizService(_quizQuestions()),
      ),
      size: const Size(390, 844),
      languageCode: 'en',
    );
    await advance(tester, 700);

    expect(find.byKey(const Key('quizHero')), findsOneWidget);
    expect(find.byKey(const Key('quizMetricRow')), findsOneWidget);
    expect(find.byKey(const Key('quizActiveCard')), findsOneWidget);

    await tester.tap(find.byKey(const Key('quizOption_0')));
    await advance(tester, 260);

    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Momentum is defined as mass times velocity.'),
        findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('quizContinueButton')));
    await tester.pumpAndSettle();
    tester
        .widget<StudyDockButton>(find.byKey(const Key('quizContinueButton')))
        .onTap
        ?.call();
    await tester.pumpAndSettle();

    expect(find.text('What changes momentum according to the note?'),
        findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('quizOption_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quizOption_1')));
    await advance(tester, 260);
    await tester.ensureVisible(find.byKey(const Key('quizContinueButton')));
    await tester.pumpAndSettle();
    tester
        .widget<StudyDockButton>(find.byKey(const Key('quizContinueButton')))
        .onTap
        ?.call();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('quizCompletedSummary')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quizCompletedSummary')), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets(
      'redesigned review screens stay overflow free on common phone sizes',
      (tester) async {
    const sizes = <Size>[
      Size(390, 844),
      Size(430, 932),
    ];

    for (final size in sizes) {
      await pumpRoute(
        tester,
        FlashcardsScreen(
          note: _studyNote(),
          flashcardService: _FakeFlashcardService(_flashcards()),
        ),
        size: size,
        languageCode: 'en',
      );
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);

      await pumpRoute(
        tester,
        NoteQuizScreen(
          note: _studyNote(),
          quizService: _FakeQuizService(_quizQuestions()),
        ),
        size: size,
        languageCode: 'en',
      );
      await advance(tester, 500);
      expect(drainWidgetExceptions(tester), isEmpty);
    }
  });

  testWidgets('review screens honor the selected locale', (tester) async {
    await pumpRoute(
      tester,
      FlashcardsScreen(
        note: _studyNote(),
        flashcardService: _FakeFlashcardService(_flashcards()),
      ),
      size: const Size(390, 844),
      languageCode: 'es',
    );
    await advance(tester, 700);

    expect(find.text('Mostrar respuesta'), findsOneWidget);
    expect(find.textContaining('Desliza a la izquierda'), findsOneWidget);

    await pumpRoute(
      tester,
      NoteQuizScreen(
        note: _studyNote(),
        quizService: _FakeQuizService(_quizQuestions()),
      ),
      size: const Size(390, 844),
      languageCode: 'es',
    );
    await advance(tester, 700);

    await tester.tap(find.byKey(const Key('quizOption_0')));
    await advance(tester, 260);

    expect(find.text('Correcto'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
