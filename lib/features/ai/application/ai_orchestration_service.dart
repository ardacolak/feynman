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
  }) async {
    final preparedSourceText = await _prepareSourceForNote(
      sourceText: sourceText,
      sourceChunks: sourceChunks,
    );
    final result = await _repository.generateNoteFromSource(
      sourceText: preparedSourceText,
      sourceLabel: sourceLabel,
      outputLanguage: outputLanguage,
    );
    return NoteOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : 'Generated note',
      summary: result.summary?.trim() ?? '',
      keyPoints: result.keyPoints,
      noteBody: result.text.trim(),
    );
  }

  Future<FlashcardSetOutput> generateFlashcardsFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    final result = await _repository.generateFlashcards(
      text: context.toPromptContext(),
      title: context.title,
      context: context,
      responseLanguage: responseLanguage,
    );
    return FlashcardSetOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : context.title,
      cards: result.flashcards
          .map(
            (card) => FlashcardOutput(
              front: card.prompt,
              back: card.answer,
              hint: card.hint.trim().isEmpty ? null : card.hint,
            ),
          )
          .toList(growable: false),
    );
  }

  Future<QuizOutput> generateQuizFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    final result = await _repository.generateQuiz(
      text: context.toPromptContext(),
      title: context.title,
      context: context,
      responseLanguage: responseLanguage,
    );
    return QuizOutput(
      title: result.title?.trim().isNotEmpty == true
          ? result.title!.trim()
          : context.title,
      questions: result.quizQuestions
          .map(
            (question) => QuizQuestionOutput(
              prompt: question.prompt,
              options: question.options,
              correctIndex: question.correctIndex,
              explanation: question.explanation,
            ),
          )
          .toList(growable: false),
    );
  }

  Future<FeynmanOutput> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) async {
    final result = await _repository.generateFeynmanExplanationFromNote(
      context: context,
      responseLanguage: responseLanguage,
    );
    final structured = result.feynmanOutput;
    if (structured != null) return structured;
    return FeynmanOutput(
      simpleExplanation: result.text,
      keyConcepts: const <String>[],
      misunderstandings: const <String>[],
      knowledgeGaps: const <String>[],
      checkQuestions: const <String>[],
      nextStep: '',
    );
  }

  Future<String> _prepareSourceForNote({
    required String sourceText,
    required List<String> sourceChunks,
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
      return _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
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
        return _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
      }
      return [
        'Adaptive source synthesis input.',
        'Use the chunk summaries as the primary coverage map. Use excerpts only as grounding.',
        '',
        'Chunk summaries:',
        ...summaries,
        '',
        'Representative source excerpts:',
        _clipPreservingEdges(cleanedSource, _synthesisExcerptLimit),
      ].join('\n');
    } on AiFailure {
      return _clipPreservingEdges(cleanedSource, _singleCallSourceLimit);
    }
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
