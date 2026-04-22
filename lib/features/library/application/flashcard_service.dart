import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/flashcard_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/long_document_note_context_builder.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class StudyFlashcard {
  final String id;
  final String noteId;
  final String prompt;
  final String answer;
  final String hint;
  final String sourceLabel;
  final String sourceSnippet;
  final int sortIndex;

  const StudyFlashcard({
    required this.id,
    required this.noteId,
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.sortIndex,
  });

  Map<String, Object?> toDatabaseMap() {
    return <String, Object?>{
      'id': id,
      'prompt': prompt,
      'answer': answer,
      'hint': hint,
      'sourceLabel': sourceLabel,
      'sourceSnippet': sourceSnippet,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory StudyFlashcard.fromRecord(StoredFlashcardRecord record) {
    return StudyFlashcard(
      id: record.id,
      noteId: record.noteId,
      prompt: record.prompt,
      answer: record.answer,
      hint: record.hint,
      sourceLabel: record.sourceLabel,
      sourceSnippet: record.sourceSnippet,
      sortIndex: record.sortIndex,
    );
  }
}

class FlashcardService {
  FlashcardService({
    StudyRepository? repository,
    AiRepository? aiRepository,
    AiOrchestrationService? orchestrator,
  })  : _repository = repository ?? StudyRepository.instance,
        _orchestrator =
            orchestrator ?? AiOrchestrationService(repository: aiRepository);

  static final FlashcardService instance = FlashcardService();

  final StudyRepository _repository;
  final AiOrchestrationService _orchestrator;

  Future<List<StudyFlashcard>> loadOrCreateForNote(LibraryWork note) async {
    final existing = await _repository.loadFlashcardsForNote(note.id);
    if (existing.isNotEmpty) {
      return existing.map(StudyFlashcard.fromRecord).toList();
    }

    final generated = await _generateFlashcardsWithAiFallback(note);
    await _repository.replaceFlashcardsForNote(
      noteId: note.id,
      flashcards: generated.map((card) => card.toDatabaseMap()).toList(),
    );
    return _repository
        .loadFlashcardsForNote(note.id)
        .then((records) => records.map(StudyFlashcard.fromRecord).toList());
  }

  Future<List<StudyFlashcard>> _generateFlashcardsWithAiFallback(
    LibraryWork note,
  ) async {
    final context = await LongDocumentNoteContextBuilder.build(
      note: note,
      repository: _repository,
      targetChunks: 6,
      debugFlow: 'flashcard.service',
    );
    try {
      final result = await _orchestrator.generateFlashcardsFromNote(
        context: context,
      );
      final cards = _dedupeAiCards(result.cards)
          .asMap()
          .entries
          .map(
            (entry) => StudyFlashcard(
              id: 'flashcard_${note.id}_${entry.key}',
              noteId: note.id,
              prompt: entry.value.front,
              answer: entry.value.back,
              hint: entry.value.hint ?? '',
              sourceLabel: note.source,
              sourceSnippet: entry.value.sourceSnippet ?? entry.value.back,
              sortIndex: entry.key,
            ),
          )
          .toList(growable: false);
      if (cards.isNotEmpty) {
        _debugLogCards(
          noteId: note.id,
          origin: 'ai',
          cards: cards,
          context: context,
        );
        return cards;
      }
    } on AiDisabledFailure {
      // Preserve the existing offline flashcard behavior when AI is unavailable.
    } on AiProviderFailure {
      // Provider failures fall back to deterministic local cards.
    } on AiNetworkFailure {
      // Network failures should not strand saved notes without review cards.
    } on AiParsingFailure {
      // Malformed AI output falls back to the local generator.
    } on AiInputTooLargeFailure {
      // Long notes can still use the local generator.
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[flashcard.service] ai_unexpected_error=$error');
      }
    }
    final fallbackCards = _generateFlashcards(note, context: context);
    _debugLogCards(
      noteId: note.id,
      origin: 'fallback',
      cards: fallbackCards,
      context: context,
    );
    return fallbackCards;
  }

  List<StudyFlashcard> _generateFlashcards(
    LibraryWork note, {
    NoteContext? context,
  }) {
    final resolvedContext = context ?? NoteContext.fromLibraryWork(note);
    final safeTitle = resolvedContext.effectiveTitle;
    final profile = resolvedContext.contentProfile;
    final seeds = <_FlashcardSeed>[];

    for (final chunk in resolvedContext.sourceChunks.take(6)) {
      final evidence = chunk.summary.trim().isNotEmpty
          ? chunk.summary.trim()
          : chunk.text.trim();
      if (evidence.isEmpty) continue;
      final concept = chunk.concepts.isNotEmpty
          ? chunk.concepts.first
          : _conceptLabel(evidence);
      final prompt = switch (seeds.length % 4) {
        0 => 'What does $concept mean in this document?',
        1 => 'Why is $concept important for $safeTitle?',
        2 => 'How does $concept work in the source material?',
        _ => 'How is $concept connected to another idea in the document?',
      };
      seeds.add(
        _FlashcardSeed(
          prompt: prompt,
          answer: _answerFromChunk(chunk),
          hint: _buildHint(evidence),
          sourceLabel: chunk.label,
          sourceSnippet:
              '[${chunk.id}] ${chunk.summary.trim().isNotEmpty ? chunk.summary : chunk.text}',
        ),
      );
    }

    if (profile.problem.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'What problem does $safeTitle address?',
          answer: profile.problem,
          hint: _buildHint(profile.problem),
          sourceLabel: note.source,
          sourceSnippet: profile.problem,
        ),
      );
    }

    if (profile.goal.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'What is the main goal of $safeTitle?',
          answer: profile.goal,
          hint: _buildHint(profile.goal),
          sourceLabel: note.source,
          sourceSnippet: profile.goal,
        ),
      );
    }

    if (profile.proposedApproach.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'How does the note approach $safeTitle?',
          answer: profile.proposedApproach,
          hint: _buildHint(profile.proposedApproach),
          sourceLabel: note.source,
          sourceSnippet: profile.proposedApproach,
        ),
      );
    }

    if (profile.architectureComponents.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'Which components or stages are central to the note?',
          answer: profile.architectureComponents.join(', '),
          hint: _buildHint(profile.architectureComponents.join(', ')),
          sourceLabel: note.source,
          sourceSnippet: profile.architectureComponents.join(', '),
        ),
      );
    }

    if (profile.technologiesTools.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'Which technologies or tools appear in the note?',
          answer: profile.technologiesTools.join(', '),
          hint: _buildHint(profile.technologiesTools.join(', ')),
          sourceLabel: note.source,
          sourceSnippet: profile.technologiesTools.join(', '),
        ),
      );
    }

    if (profile.performanceEvaluation.isNotEmpty) {
      seeds.add(
        _FlashcardSeed(
          prompt: 'What result or evaluation finding should you remember?',
          answer: profile.performanceEvaluation,
          hint: _buildHint(profile.performanceEvaluation),
          sourceLabel: note.source,
          sourceSnippet: profile.performanceEvaluation,
        ),
      );
    }

    for (final point in note.keyPoints) {
      final cleaned = point.trim();
      if (cleaned.isEmpty) continue;
      seeds.add(
        _FlashcardSeed(
          prompt:
              'What role does ${_conceptLabel(cleaned)} play in $safeTitle?',
          answer: cleaned,
          hint: _buildHint(cleaned),
          sourceLabel: note.source,
          sourceSnippet: cleaned,
        ),
      );
    }

    for (final citation in note.citations.take(3)) {
      final snippet = citation.snippet.trim();
      if (snippet.isEmpty) continue;
      seeds.add(
        _FlashcardSeed(
          prompt: 'How does ${_conceptLabel(snippet)} support $safeTitle?',
          answer: snippet,
          hint: _buildHint(snippet),
          sourceLabel:
              citation.label.trim().isEmpty ? note.source : citation.label,
          sourceSnippet: snippet,
        ),
      );
    }

    if (seeds.isEmpty) {
      final fallbackFacts = resolvedContext.contentProfile.highlights.isNotEmpty
          ? resolvedContext.contentProfile.highlights
          : note.editableBody
              .split(RegExp(r'[\n\.]'))
              .map((item) => item.trim())
              .where((item) => item.length > 24)
              .take(4)
              .toList(growable: false);
      for (final fact in fallbackFacts) {
        seeds.add(
          _FlashcardSeed(
            prompt: 'How does ${_conceptLabel(fact)} fit into $safeTitle?',
            answer: fact,
            hint: _buildHint(fact),
            sourceLabel: note.source,
            sourceSnippet: fact,
          ),
        );
      }
    }

    final uniqueAnswers = <String>{};
    final cards = <StudyFlashcard>[];
    for (final seed in seeds) {
      final normalized =
          seed.answer.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      if (normalized.isEmpty || !uniqueAnswers.add(normalized)) {
        continue;
      }
      cards.add(
        StudyFlashcard(
          id: 'flashcard_${note.id}_${cards.length}',
          noteId: note.id,
          prompt: seed.prompt,
          answer: seed.answer,
          hint: seed.hint,
          sourceLabel: seed.sourceLabel,
          sourceSnippet: seed.sourceSnippet,
          sortIndex: cards.length,
        ),
      );
      if (cards.length == 6) break;
    }

    if (cards.isNotEmpty) return cards;

    return <StudyFlashcard>[
      StudyFlashcard(
        id: 'flashcard_${note.id}_0',
        noteId: note.id,
        prompt: 'What is the main takeaway from $safeTitle?',
        answer: note.editableBody.trim().isEmpty
            ? 'Review the source again and add a summary to generate stronger flashcards.'
            : note.editableBody.trim(),
        hint: 'Use the note body to explain the topic simply.',
        sourceLabel: note.source,
        sourceSnippet: note.editableBody.trim(),
        sortIndex: 0,
      ),
    ];
  }

  String _answerFromChunk(SourceChunk chunk) {
    final summary = chunk.summary.trim();
    if (summary.isEmpty) return chunk.text.trim();
    final mainIdea = RegExp(r'Main idea:\s*(.+)', caseSensitive: false)
        .firstMatch(summary)
        ?.group(1)
        ?.trim();
    if (mainIdea != null && mainIdea.isNotEmpty) return mainIdea;
    return summary.split('\n').first.trim();
  }

  List<FlashcardOutput> _dedupeAiCards(List<FlashcardOutput> input) {
    final unique = <FlashcardOutput>[];
    for (final card in input) {
      final normalizedFront = card.front.trim();
      final normalizedBack = card.back.trim();
      if (normalizedFront.isEmpty ||
          normalizedBack.isEmpty ||
          FlashcardPrompts.bannedFrontPatterns.any(
            (pattern) => normalizedFront.toLowerCase().contains(pattern),
          ) ||
          StudyContentHeuristics.looksLikeMetadataLine(normalizedBack) ||
          unique.any(
            (existing) =>
                StudyContentHeuristics.areSemanticallySimilar(
                  existing.front,
                  normalizedFront,
                ) ||
                StudyContentHeuristics.areSemanticallySimilar(
                  existing.back,
                  normalizedBack,
                ),
          )) {
        continue;
      }
      unique.add(card);
    }
    return unique;
  }

  void _debugLogCards({
    required String noteId,
    required String origin,
    required List<StudyFlashcard> cards,
    NoteContext? context,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '[flashcard.service] note=$noteId origin=$origin fronts=${cards.map((card) => card.prompt).join(' || ')}',
    );
    debugPrint(
      '[flashcard.service] note=$noteId origin=$origin sources=${cards.map((card) => '${card.sourceLabel}: ${StudyContentHeuristics.openingExcerpt(card.sourceSnippet, maxChars: 120)}').join(' || ')}',
    );
    if (context == null || context.sourceChunks.isEmpty) return;
    final mappings = <String>[];
    final pageDistribution = <String, int>{};
    for (int index = 0; index < cards.length; index++) {
      final match = _matchChunk(context, cards[index].sourceSnippet);
      if (match == null) {
        mappings.add('[$index] unmapped');
        continue;
      }
      final pageKey = match.pageLabel.isEmpty ? '?' : match.pageLabel;
      pageDistribution.update(pageKey, (value) => value + 1, ifAbsent: () => 1);
      mappings.add('[$index] ${match.id}@${pageKey}');
    }
    debugPrint(
      '[flashcard.service] note=$noteId origin=$origin page_distribution={${pageDistribution.entries.map((entry) => '${entry.key}:${entry.value}').join(', ')}}',
    );
    debugPrint(
      '[flashcard.service] note=$noteId origin=$origin source_mapping=${mappings.join(' || ')}',
    );
  }

  SourceChunk? _matchChunk(NoteContext context, String evidence) {
    final normalized = evidence.trim();
    if (normalized.isEmpty) return null;
    final lower = normalized.toLowerCase();
    SourceChunk? best;
    var bestScore = 0.0;
    for (final chunk in context.sourceChunks) {
      var score = 0.0;
      if (lower.contains(chunk.id.toLowerCase())) {
        score += 3.0;
      }
      if (chunk.pageLabel.isNotEmpty &&
          lower.contains(chunk.pageLabel.toLowerCase())) {
        score += 2.0;
      }
      if (chunk.summary.trim().isNotEmpty &&
          StudyContentHeuristics.areSemanticallySimilar(
            chunk.summary,
            normalized,
            threshold: 0.58,
          )) {
        score += 0.9;
      }
      if (StudyContentHeuristics.areSemanticallySimilar(
        chunk.text,
        normalized,
        threshold: 0.58,
      )) {
        score += 0.6;
      }
      if (score > bestScore) {
        best = chunk;
        bestScore = score;
      }
    }
    return bestScore >= 0.9 ? best : null;
  }

  String _buildHint(String text) {
    final words = text
        .split(RegExp(r'\s+'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .take(6)
        .toList();
    if (words.isEmpty) {
      return 'Explain the idea in simple language.';
    }
    return 'Starts with: ${words.join(' ')}${text.split(RegExp(r'\s+')).length > words.length ? '...' : ''}';
  }

  String _conceptLabel(String text) {
    final fingerprint = StudyContentHeuristics.semanticFingerprint(
      text,
      maxTerms: 4,
    );
    final source = fingerprint.isEmpty ? text : fingerprint;
    final words = source
        .split(RegExp(r'\s+'))
        .map((word) => word.trim())
        .where((word) => word.isNotEmpty)
        .take(4)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .toList(growable: false);
    return words.isEmpty ? 'This Concept' : words.join(' ');
  }
}

class _FlashcardSeed {
  final String prompt;
  final String answer;
  final String hint;
  final String sourceLabel;
  final String sourceSnippet;

  const _FlashcardSeed({
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceLabel,
    required this.sourceSnippet,
  });
}
