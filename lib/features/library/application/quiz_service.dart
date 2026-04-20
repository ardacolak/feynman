import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class StudyQuizQuestion {
  final String id;
  final String noteId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String sourceLabel;
  final String sourceSnippet;
  final int sortIndex;

  const StudyQuizQuestion({
    required this.id,
    required this.noteId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.sortIndex,
  });

  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      'id': id,
      'prompt': prompt,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
      'sourceLabel': sourceLabel,
      'sourceSnippet': sourceSnippet,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory StudyQuizQuestion.fromRecord(StoredQuizQuestionRecord record) {
    return StudyQuizQuestion(
      id: record.id,
      noteId: record.noteId,
      prompt: record.prompt,
      options: record.options,
      correctIndex: record.correctIndex,
      explanation: record.explanation,
      sourceLabel: record.sourceLabel,
      sourceSnippet: record.sourceSnippet,
      sortIndex: record.sortIndex,
    );
  }
}

class QuizService {
  QuizService({
    StudyRepository? repository,
    AiRepository? aiRepository,
  })  : _repository = repository ?? StudyRepository.instance,
        _aiRepository = aiRepository ?? AiRepositoryImpl.instance;

  static final QuizService instance = QuizService();

  final StudyRepository _repository;
  final AiRepository _aiRepository;

  Future<List<StudyQuizQuestion>> loadOrCreateForNote(LibraryWork note) async {
    final existing = await _repository.loadQuizQuestionsForNote(note.id);
    if (existing.isNotEmpty) {
      return existing.map(StudyQuizQuestion.fromRecord).toList();
    }

    final generated = await _generateQuestionsWithAiFallback(note);
    await _repository.replaceQuizQuestionsForNote(
      noteId: note.id,
      questions: generated.map((question) => question.toDatabaseMap()).toList(),
    );
    return _repository
        .loadQuizQuestionsForNote(note.id)
        .then((records) => records.map(StudyQuizQuestion.fromRecord).toList());
  }

  Future<List<StudyQuizQuestion>> _generateQuestionsWithAiFallback(
    LibraryWork note,
  ) async {
    try {
      final context = NoteContext.fromLibraryWork(note);
      final result = await _aiRepository.generateQuiz(
        text: context.toPromptContext(),
        title: note.title,
        context: context,
      );
      final questions = result.quizQuestions
          .asMap()
          .entries
          .map(
            (entry) => StudyQuizQuestion(
              id: 'quiz_${note.id}_${entry.key}',
              noteId: note.id,
              prompt: entry.value.prompt,
              options: entry.value.options,
              correctIndex: entry.value.correctIndex,
              explanation: entry.value.explanation,
              sourceLabel: note.source,
              sourceSnippet: entry.value.sourceSnippet.isEmpty
                  ? note.summary
                  : entry.value.sourceSnippet,
              sortIndex: entry.key,
            ),
          )
          .toList(growable: false);
      if (questions.isNotEmpty) return questions;
    } on AiDisabledFailure {
      // Preserve the existing offline quiz behavior when AI is unavailable.
    } on AiProviderFailure {
      // Provider failures fall back to deterministic local questions.
    } on AiNetworkFailure {
      // Network failures should not strand saved notes without practice.
    } on AiParsingFailure {
      // Malformed AI output falls back to the local generator.
    } on AiInputTooLargeFailure {
      // Long notes can still use the local generator.
    }
    return _generateQuestions(note);
  }

  List<StudyQuizQuestion> _generateQuestions(LibraryWork note) {
    final facts = <_QuizFact>[];

    if (note.summary.trim().isNotEmpty) {
      facts.add(
        _QuizFact(
          prompt: 'Which option best summarizes ${note.title}?',
          answer: note.summary.trim(),
          sourceLabel: note.source,
          sourceSnippet: note.summary.trim(),
          explanation:
              'This summary comes directly from the saved note and captures the main takeaway.',
        ),
      );
    }

    for (final point in note.keyPoints) {
      final cleaned = point.trim();
      if (cleaned.isEmpty) continue;
      facts.add(
        _QuizFact(
          prompt: 'Which key point is included in ${note.title}?',
          answer: cleaned,
          sourceLabel: note.source,
          sourceSnippet: cleaned,
          explanation:
              'This line was saved as a key point, so it should be remembered during review.',
        ),
      );
    }

    for (final citation in note.citations.take(2)) {
      final snippet = citation.snippet.trim();
      if (snippet.isEmpty) continue;
      facts.add(
        _QuizFact(
          prompt: 'Which source-backed detail supports ${note.title}?',
          answer: snippet,
          sourceLabel:
              citation.label.trim().isEmpty ? note.source : citation.label,
          sourceSnippet: snippet,
          explanation:
              'This option is grounded in a stored source snippet from the original material.',
        ),
      );
    }

    if (facts.isEmpty) {
      final fallbackFacts = note.editableBody
          .split(RegExp(r'[\n\.]'))
          .map((item) => item.trim())
          .where((item) => item.length > 24)
          .take(4);
      for (final fact in fallbackFacts) {
        facts.add(
          _QuizFact(
            prompt: 'Which statement belongs to ${note.title}?',
            answer: fact,
            sourceLabel: note.source,
            sourceSnippet: fact,
            explanation:
                'This option comes from the saved note body, so it reflects the generated material.',
          ),
        );
      }
    }

    if (facts.isEmpty) {
      facts.add(
        _QuizFact(
          prompt: 'What is the main takeaway from ${note.title}?',
          answer: note.editableBody.trim().isEmpty
              ? 'Review the note again and add more content to generate a stronger quiz.'
              : note.editableBody.trim(),
          sourceLabel: note.source,
          sourceSnippet: note.editableBody.trim(),
          explanation: 'This fallback question uses the current note body.',
        ),
      );
    }

    final questions = <StudyQuizQuestion>[];
    final seenAnswers = <String>{};

    for (final fact in facts) {
      final normalized =
          fact.answer.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalized.isEmpty || !seenAnswers.add(normalized)) {
        continue;
      }
      final optionSet = _buildOptions(
        note: note,
        answer: fact.answer,
        questionIndex: questions.length,
      );
      questions.add(
        StudyQuizQuestion(
          id: 'quiz_${note.id}_${questions.length}',
          noteId: note.id,
          prompt: fact.prompt,
          options: optionSet.options,
          correctIndex: optionSet.correctIndex,
          explanation: fact.explanation,
          sourceLabel: fact.sourceLabel,
          sourceSnippet: fact.sourceSnippet,
          sortIndex: questions.length,
        ),
      );
      if (questions.length == 5) break;
    }

    return questions;
  }

  _QuizOptionSet _buildOptions({
    required LibraryWork note,
    required String answer,
    required int questionIndex,
  }) {
    final distractorPool = <String>[
      'The note says repetition without understanding is the best learning strategy.',
      'The material focuses only on app colors and visual styling.',
      'The source claims examples and citations are not useful for review.',
      'The note explains that the topic has no practical applications.',
      'The content is unrelated to the uploaded source material.',
      'The note recommends skipping summaries and key points entirely.',
      if (note.source.toLowerCase().contains('youtube'))
        'The video is described as a purely entertainment clip with no study value.',
      if (note.source.toLowerCase().contains('pdf'))
        'The document is described as a blank PDF with no extractable content.',
    ];

    final distractors = distractorPool
        .where(
          (item) => item.trim().toLowerCase() != answer.trim().toLowerCase(),
        )
        .take(3)
        .toList();

    while (distractors.length < 3) {
      distractors.add('This option does not match the saved note content.');
    }

    final correctIndex = questionIndex % 4;
    final options = <String>[];
    int distractorIndex = 0;
    for (int index = 0; index < 4; index++) {
      if (index == correctIndex) {
        options.add(answer);
      } else {
        options.add(distractors[distractorIndex]);
        distractorIndex++;
      }
    }

    return _QuizOptionSet(options: options, correctIndex: correctIndex);
  }
}

class _QuizFact {
  final String prompt;
  final String answer;
  final String sourceLabel;
  final String sourceSnippet;
  final String explanation;

  const _QuizFact({
    required this.prompt,
    required this.answer,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.explanation,
  });
}

class _QuizOptionSet {
  final List<String> options;
  final int correctIndex;

  const _QuizOptionSet({
    required this.options,
    required this.correctIndex,
  });
}
