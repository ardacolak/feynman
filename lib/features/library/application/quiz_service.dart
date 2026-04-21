import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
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
    AiOrchestrationService? orchestrator,
  })  : _repository = repository ?? StudyRepository.instance,
        _orchestrator =
            orchestrator ?? AiOrchestrationService(repository: aiRepository);

  static final QuizService instance = QuizService();

  final StudyRepository _repository;
  final AiOrchestrationService _orchestrator;

  Future<List<StudyQuizQuestion>> loadOrCreateForNote(LibraryWork note) async {
    final existing = await _repository.loadQuizQuestionsForNote(note.id);
    if (existing.isNotEmpty) {
      final storedQuestions =
          existing.map(StudyQuizQuestion.fromRecord).toList(growable: false);
      if (!_shouldRegenerateStoredQuiz(storedQuestions)) {
        _debugLogQuestions(
          noteId: note.id,
          origin: 'persisted',
          questions: storedQuestions,
        );
        return storedQuestions;
      }
      final regenerated = await _generateQuestionsWithAiFallback(note);
      await _repository.replaceQuizQuestionsForNote(
        noteId: note.id,
        questions:
            regenerated.map((question) => question.toDatabaseMap()).toList(),
      );
      final refreshed = await _repository.loadQuizQuestionsForNote(note.id);
      final refreshedQuestions =
          refreshed.map(StudyQuizQuestion.fromRecord).toList(growable: false);
      _debugLogQuestions(
        noteId: note.id,
        origin: 'regenerated',
        questions: refreshedQuestions,
      );
      return refreshedQuestions;
    }

    final generated = await _generateQuestionsWithAiFallback(note);
    await _repository.replaceQuizQuestionsForNote(
      noteId: note.id,
      questions: generated.map((question) => question.toDatabaseMap()).toList(),
    );
    final stored = await _repository.loadQuizQuestionsForNote(note.id);
    final storedQuestions =
        stored.map(StudyQuizQuestion.fromRecord).toList(growable: false);
    _debugLogQuestions(
      noteId: note.id,
      origin: 'generated',
      questions: storedQuestions,
    );
    return storedQuestions;
  }

  Future<List<StudyQuizQuestion>> _generateQuestionsWithAiFallback(
    LibraryWork note,
  ) async {
    try {
      final context = NoteContext.fromLibraryWork(note);
      final result = await _orchestrator.generateQuizFromNote(
        context: context,
      );
      final questions = _dedupeAiQuestions(result.questions)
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
              sourceSnippet: note.summary,
              sortIndex: entry.key,
            ),
          )
          .toList(growable: false);
      if (questions.isNotEmpty) {
        _debugLogQuestions(
          noteId: note.id,
          origin: 'ai_parse',
          questions: questions,
        );
        return questions;
      }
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
    final evidence = _collectEvidence(note);
    final drafts = <_QuizDraft>[
      _buildDefinitionDraft(note, evidence),
      _buildCauseEffectDraft(note, evidence),
      _buildTrueFalseDraft(note, evidence),
      _buildKnowledgeDraft(note, evidence),
      _buildScenarioDraft(note, evidence),
    ];
    final questions = <StudyQuizQuestion>[];
    final seenPrompts = <String>{};
    for (final draft in drafts) {
      final normalizedPrompt =
          draft.prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalizedPrompt.isEmpty || !seenPrompts.add(normalizedPrompt)) {
        continue;
      }
      questions.add(
        StudyQuizQuestion(
          id: 'quiz_${note.id}_${questions.length}',
          noteId: note.id,
          prompt: draft.prompt,
          options: draft.options,
          correctIndex: draft.correctIndex,
          explanation: draft.explanation,
          sourceLabel: draft.sourceLabel,
          sourceSnippet: draft.sourceSnippet,
          sortIndex: questions.length,
        ),
      );
    }
    return questions;
  }

  List<QuizQuestionOutput> _dedupeAiQuestions(List<QuizQuestionOutput> input) {
    final seen = <String>{};
    final unique = <QuizQuestionOutput>[];
    for (final question in input) {
      final normalizedPrompt =
          question.prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      final normalizedOptions = question.options
          .map((option) =>
              option.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim())
          .join('|');
      final fingerprint = '$normalizedPrompt::$normalizedOptions';
      if (normalizedPrompt.isEmpty || !seen.add(fingerprint)) {
        continue;
      }
      unique.add(question);
    }
    return unique;
  }

  bool _shouldRegenerateStoredQuiz(List<StudyQuizQuestion> questions) {
    if (questions.length < 5) return true;
    final openings = <String>{};
    final prompts = <String>{};
    for (final question in questions) {
      final normalizedPrompt =
          question.prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (!prompts.add(normalizedPrompt)) return true;
      final opening = normalizedPrompt
          .split(RegExp(r'[^a-z0-9]+'))
          .where((word) => word.isNotEmpty)
          .take(4)
          .join(' ');
      if (!openings.add(opening)) return true;
      if (normalizedPrompt.contains('which key point is included')) {
        return true;
      }
    }
    return false;
  }

  List<_QuizEvidence> _collectEvidence(LibraryWork note) {
    final collected = <_QuizEvidence>[];
    if (note.summary.trim().isNotEmpty) {
      collected.add(
        _QuizEvidence(
          text: note.summary.trim(),
          sourceLabel: note.source,
          explanation:
              'This answer is grounded in the saved summary of the note.',
        ),
      );
    }
    for (final point in note.keyPoints) {
      final cleaned = point.trim();
      if (cleaned.isEmpty) continue;
      collected.add(
        _QuizEvidence(
          text: cleaned,
          sourceLabel: note.source,
          explanation:
              'This answer comes from a key point stored with the note.',
        ),
      );
    }
    for (final citation in note.citations.take(2)) {
      final snippet = citation.snippet.trim();
      if (snippet.isEmpty) continue;
      collected.add(
        _QuizEvidence(
          text: snippet,
          sourceLabel:
              citation.label.trim().isEmpty ? note.source : citation.label,
          explanation:
              'This answer is supported by a saved source snippet from the note.',
        ),
      );
    }
    if (collected.isEmpty) {
      final fallbackFacts = note.editableBody
          .split(RegExp(r'[\n\.]'))
          .map((item) => item.trim())
          .where((item) => item.length > 24)
          .take(5);
      for (final fact in fallbackFacts) {
        collected.add(
          _QuizEvidence(
            text: fact,
            sourceLabel: note.source,
            explanation:
                'This answer comes from the saved note body because richer structured data was unavailable.',
          ),
        );
      }
    }
    if (collected.isEmpty) {
      collected.add(
        _QuizEvidence(
          text: note.editableBody.trim().isEmpty
              ? 'Review the source again and add more note detail.'
              : note.editableBody.trim(),
          sourceLabel: note.source,
          explanation: 'This fallback answer uses the current note body.',
        ),
      );
    }
    return collected;
  }

  _QuizDraft _buildDefinitionDraft(
    LibraryWork note,
    List<_QuizEvidence> evidence,
  ) {
    final answer = evidence.first;
    return _QuizDraft(
      prompt: 'In this note, what best defines ${note.title}?',
      options: _optionsForAnswer(
        answer.text,
        const <String>[
          'A topic described only by interface colors and layout choices.',
          'An idea that the note says has no real-world meaning.',
          'A label for unrelated material outside the saved source.',
        ],
        correctIndex: 0,
      ),
      correctIndex: 0,
      explanation: answer.explanation,
      sourceLabel: answer.sourceLabel,
      sourceSnippet: answer.text,
    );
  }

  _QuizDraft _buildCauseEffectDraft(
    LibraryWork note,
    List<_QuizEvidence> evidence,
  ) {
    final answer = evidence.length > 1 ? evidence[1] : evidence.first;
    return _QuizDraft(
      prompt:
          'What outcome follows from the main idea in ${note.title}, based on the note?',
      options: _optionsForAnswer(
        answer.text,
        const <String>[
          'The note says the idea has no effect on anything else.',
          'The material claims causes and results are impossible to identify.',
          'The note treats the concept as decorative rather than functional.',
        ],
        correctIndex: 1,
      ),
      correctIndex: 1,
      explanation: answer.explanation,
      sourceLabel: answer.sourceLabel,
      sourceSnippet: answer.text,
    );
  }

  _QuizDraft _buildTrueFalseDraft(
    LibraryWork note,
    List<_QuizEvidence> evidence,
  ) {
    final answer = evidence.length > 2 ? evidence[2] : evidence.first;
    return _QuizDraft(
      prompt: 'True or false: ${answer.text}',
      options: const <String>[
        'True',
        'False',
        'Cannot be verified from the note',
        'Only true in the opposite case',
      ],
      correctIndex: 0,
      explanation: answer.explanation,
      sourceLabel: answer.sourceLabel,
      sourceSnippet: answer.text,
    );
  }

  _QuizDraft _buildKnowledgeDraft(
    LibraryWork note,
    List<_QuizEvidence> evidence,
  ) {
    final answer = evidence.length > 3 ? evidence[3] : evidence.first;
    return _QuizDraft(
      prompt: 'Which detail is explicitly supported in ${note.title}?',
      options: _optionsForAnswer(
        answer.text,
        const <String>[
          'The note recommends memorizing without understanding.',
          'The source says examples should always be ignored.',
          'The topic is presented as unrelated to the saved material.',
        ],
        correctIndex: 2,
      ),
      correctIndex: 2,
      explanation: answer.explanation,
      sourceLabel: answer.sourceLabel,
      sourceSnippet: answer.text,
    );
  }

  _QuizDraft _buildScenarioDraft(
    LibraryWork note,
    List<_QuizEvidence> evidence,
  ) {
    final answer = evidence.length > 4 ? evidence[4] : evidence.last;
    return _QuizDraft(
      prompt:
          'A student applies the note about ${note.title}. Which result best fits that scenario?',
      options: _optionsForAnswer(
        answer.text,
        const <String>[
          'The student should ignore the note and use unrelated assumptions.',
          'The scenario proves the note cannot be applied in practice.',
          'The student should focus only on the file format instead of the idea.',
        ],
        correctIndex: 3,
      ),
      correctIndex: 3,
      explanation: answer.explanation,
      sourceLabel: answer.sourceLabel,
      sourceSnippet: answer.text,
    );
  }

  List<String> _optionsForAnswer(
    String answer,
    List<String> distractors, {
    required int correctIndex,
  }) {
    final safeDistractors = distractors
        .where(
          (item) => item.trim().toLowerCase() != answer.trim().toLowerCase(),
        )
        .take(3)
        .toList(growable: true);
    while (safeDistractors.length < 3) {
      safeDistractors.add('This option is not supported by the saved note.');
    }
    final options = <String>[];
    int distractorIndex = 0;
    for (int index = 0; index < 4; index++) {
      if (index == correctIndex) {
        options.add(answer);
      } else {
        options.add(safeDistractors[distractorIndex]);
        distractorIndex++;
      }
    }
    return options;
  }

  void _debugLogQuestions({
    required String noteId,
    required String origin,
    required List<StudyQuizQuestion> questions,
  }) {
    if (!kDebugMode) return;
    final uniquePrompts = questions
        .map((question) => question.prompt.trim().toLowerCase())
        .toSet()
        .length;
    final summary = questions
        .asMap()
        .entries
        .map((entry) => '[${entry.key}] ${entry.value.prompt}')
        .join(' || ');
    debugPrint(
      '[quiz.service] note=$noteId origin=$origin count=${questions.length} '
      'unique=$uniquePrompts prompts=$summary',
    );
  }
}

class _QuizEvidence {
  final String text;
  final String sourceLabel;
  final String explanation;

  const _QuizEvidence({
    required this.text,
    required this.sourceLabel,
    required this.explanation,
  });
}

class _QuizDraft {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String sourceLabel;
  final String sourceSnippet;

  const _QuizDraft({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.sourceLabel,
    required this.sourceSnippet,
  });
}
