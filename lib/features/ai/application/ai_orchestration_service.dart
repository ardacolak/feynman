import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class AiOrchestrationService {
  AiOrchestrationService({
    AiRepository? repository,
  }) : _repository = repository ?? AiRepositoryImpl.instance;

  static final AiOrchestrationService instance = AiOrchestrationService();

  final AiRepository _repository;

  static const int _singleCallSourceLimit = 9000;
  static const int _chunkSummaryThreshold = 16000;
  static const int _maxSummaryChunks = 4;
  static const int _summaryChunkLimit = 4200;
  static const int _synthesisExcerptLimit = 3600;

  Future<NoteOutput> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? outputLanguage,
    List<String> sourceChunks = const <String>[],
    String? sourceKind,
  }) async {
    final preparedSourceText = await _prepareSourceForNote(
      sourceText: sourceText,
      sourceChunks: sourceChunks,
      sourceKind: sourceKind,
    );
    final result = await _repository.generateNoteFromSource(
      sourceText: preparedSourceText,
      sourceLabel: sourceLabel,
      sourceKind: sourceKind,
      outputLanguage: outputLanguage,
    );
    final output = NoteOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : 'Generated note',
      summary: result.summary?.trim() ?? '',
      keyPoints: result.keyPoints,
      noteBody: result.text.trim(),
    );
    if (kDebugMode) {
      debugPrint('[ai.note] final_title=${output.title}');
      debugPrint(
        '[ai.note] final_summary=${StudyContentHeuristics.openingExcerpt(output.summary, maxChars: 900)}',
      );
    }
    return output;
  }

  Future<FlashcardSetOutput> generateFlashcardsFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    _debugNoteContext(kind: 'flashcards', context: context);
    final result = await _repository.generateFlashcards(
      text: context.toPromptContext(),
      title: context.effectiveTitle,
      context: context,
      responseLanguage: responseLanguage,
    );
    return FlashcardSetOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : context.effectiveTitle,
      cards: result.flashcards
          .map(
            (card) => FlashcardOutput(
              front: card.prompt,
              back: card.answer,
              hint: card.hint.trim().isEmpty ? null : card.hint,
              sourceSnippet:
                  card.sourceSnippet.trim().isEmpty ? null : card.sourceSnippet,
            ),
          )
          .toList(growable: false),
    );
  }

  Future<QuizOutput> generateQuizFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    _debugNoteContext(kind: 'quiz', context: context);
    final result = await _repository.generateQuiz(
      text: context.toPromptContext(),
      title: context.effectiveTitle,
      context: context,
      responseLanguage: responseLanguage,
    );
    return QuizOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : context.effectiveTitle,
      questions: result.quizQuestions
          .map(
            (question) => QuizQuestionOutput(
              prompt: question.prompt,
              options: question.options,
              correctIndex: question.correctIndex,
              explanation: question.explanation,
              sourceSnippet: question.sourceSnippet.trim().isEmpty
                  ? null
                  : question.sourceSnippet,
            ),
          )
          .toList(growable: false),
    );
  }

  Future<FeynmanOutput> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    _debugNoteContext(kind: 'feynman', context: context);
    final result = await _repository.generateFeynmanExplanationFromNote(
      context: context,
      responseLanguage: responseLanguage,
    );
    final structured = result.feynmanOutput;
    final output = structured ??
        FeynmanOutput(
          simpleExplanation: result.text,
          keyConcepts: const <String>[],
          misunderstandings: const <String>[],
          knowledgeGaps: const <String>[],
          checkQuestions: const <String>[],
          nextStep: '',
        );
    if (kDebugMode) {
      debugPrint(
        '[ai.feynman] simple_explanation=${StudyContentHeuristics.openingExcerpt(output.simpleExplanation, maxChars: 1200)}',
      );
    }
    return output;
  }

  Future<String> _prepareSourceForNote({
    required String sourceText,
    required List<String> sourceChunks,
    String? sourceKind,
  }) async {
    final cleanedSource = sourceText.trim();
    final providedChunks = sourceChunks
        .map((chunk) => chunk.trim())
        .where((chunk) => chunk.isNotEmpty)
        .toList(growable: false);
    final cleanedChunks = providedChunks.isEmpty
        ? _splitText(cleanedSource, _summaryChunkLimit)
        : providedChunks;
    final totalChunkChars = cleanedChunks.fold<int>(
      0,
      (sum, chunk) => sum + chunk.length,
    );

    if (totalChunkChars < _chunkSummaryThreshold) {
      final prepared =
          _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
      _debugPreparedSource(
        sourceKind: sourceKind,
        preparedSourceText: prepared,
      );
      return prepared;
    }

    try {
      final summaries = <String>[];
      final selectedChunks = _representativeTexts(
        cleanedChunks,
        maxItems: _maxSummaryChunks,
      );
      for (int index = 0; index < selectedChunks.length; index++) {
        final result = await _repository.summarizeText(
          text: _clipPreservingEdges(
            selectedChunks[index],
            _summaryChunkLimit,
          ),
          title: 'Source chunk ${index + 1}',
        );
        final summary = (result.summary ?? result.text).trim();
        if (summary.isNotEmpty) {
          summaries.add('Chunk ${index + 1}: $summary');
        }
      }
      if (summaries.isEmpty) {
        final prepared =
            _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
        _debugPreparedSource(
          sourceKind: sourceKind,
          preparedSourceText: prepared,
        );
        return prepared;
      }
      final prepared = [
        'Adaptive source synthesis input.',
        'Use the chunk summaries as the primary coverage map. Use excerpts only as grounding.',
        '',
        'Chunk summaries:',
        ...summaries,
        '',
        'Representative source excerpts:',
        _clipPreservingEdges(cleanedSource, _synthesisExcerptLimit),
      ].join('\n');
      _debugPreparedSource(
        sourceKind: sourceKind,
        preparedSourceText: prepared,
      );
      return prepared;
    } on AiFailure {
      final prepared =
          _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
      _debugPreparedSource(
        sourceKind: sourceKind,
        preparedSourceText: prepared,
      );
      return prepared;
    }
  }

  void _debugPreparedSource({
    required String? sourceKind,
    required String preparedSourceText,
  }) {
    if (!kDebugMode || sourceKind != 'pdf') return;
    debugPrint(
      '[ai.pdf] final_ai_context=${StudyContentHeuristics.openingExcerpt(preparedSourceText, maxChars: 2400)}',
    );
  }

  void _debugNoteContext({
    required String kind,
    required NoteContext context,
  }) {
    if (!kDebugMode) return;
    debugPrint('[ai.$kind] title=${context.effectiveTitle}');
    debugPrint(
      '[ai.$kind] concept_summary=${StudyContentHeuristics.openingExcerpt(context.conceptSummary, maxChars: 900)}',
    );
    if (context.sourceChunks.isNotEmpty) {
      debugPrint(
        '[ai.$kind] retrieved_chunks=${context.sourceChunks.map((chunk) => '${chunk.id}:${chunk.label}').join(' || ')}',
      );
      debugPrint(
        '[ai.$kind] retrieved_pages=${context.sourceChunks.map((chunk) => chunk.pageLabel.isEmpty ? '?' : chunk.pageLabel).join(', ')}',
      );
    }
    debugPrint(
      '[ai.$kind] final_context=${StudyContentHeuristics.openingExcerpt(context.toPromptContext(), maxChars: 2200)}',
    );
  }

  List<String> _representativeTexts(
    List<String> texts, {
    required int maxItems,
  }) {
    if (texts.length <= maxItems) return texts;
    final indexes = <int>{0, texts.length - 1};
    for (int slot = 1; indexes.length < maxItems; slot++) {
      final index = ((slot * (texts.length - 1)) / (maxItems - 1)).round();
      indexes.add(index.clamp(0, texts.length - 1).toInt());
    }
    final ordered = indexes.toList()..sort();
    return ordered.map((index) => texts[index]).toList(growable: false);
  }

  List<String> _splitText(String text, int chunkSize) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const <String>[];
    final chunks = <String>[];
    for (int start = 0; start < trimmed.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, trimmed.length).toInt();
      chunks.add(trimmed.substring(start, end));
    }
    return chunks;
  }

  String _clipPreservingEdges(String text, int maxLength) {
    final trimmed = text.trim();
    if (trimmed.length <= maxLength) return trimmed;
    if (maxLength < 128) return trimmed.substring(0, maxLength).trim();
    final headLength = (maxLength * 0.72).round();
    final tailLength = maxLength - headLength;
    final head = trimmed.substring(0, headLength).trimRight();
    final tail = trimmed.substring(trimmed.length - tailLength).trimLeft();
    return '$head\n[...]\n$tail';
  }
}
