import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/data/repositories/ai_repository_impl.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';

class AiRepositoryGenerationGateway implements GenerationGateway {
  AiRepositoryGenerationGateway({
    AiRepository? repository,
    AiOrchestrationService? orchestrator,
  }) : _orchestrator = orchestrator ??
            AiOrchestrationService(
              repository: repository ?? AiRepositoryImpl.instance,
            );

  final AiOrchestrationService _orchestrator;

  static const int _maxSourceChars = 10000;
  static const int _maxChunkChars = 900;
  static const int _maxChunks = 10;

  @override
  Future<GatewayGenerationPayload> generate({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    final sourceText = _buildSourceText(source);
    final contentProfile = StudyContentHeuristics.buildContentProfile(
      title: source.titleHint,
      summary: source.outline.isEmpty ? null : source.outline.first,
      keyPoints: source.outline,
      noteBody: source.transcript,
      transcript: source.transcript,
      sourceKind: source.inputType.name,
    );
    _debugPdfSourceContext(source: source, sourceText: sourceText);
    if (sourceText.trim().isEmpty) {
      throw const GenerationFailureException(
        'Source text is empty and cannot be used for note generation.',
      );
    }

    try {
      final result = await _orchestrator.generateNoteFromSource(
        sourceText: sourceText,
        sourceChunks: _sourceChunkInputsForOrchestrator(source),
        sourceLabel: request.sourceLabel.trim().isEmpty
            ? null
            : request.sourceLabel.trim(),
        outputLanguage:
            request.outputLanguage == 'auto' ? null : request.outputLanguage,
        sourceKind: source.inputType.name,
      );

      final keyPoints = _sanitizeKeyPoints(
        result.keyPoints,
        fallback: contentProfile.highlights.isEmpty
            ? source.outline
            : contentProfile.highlights,
      );
      final summary = _sanitizeSummary(
        result.summary,
        fallbackCandidates: <String>[
          if (keyPoints.isNotEmpty) keyPoints.first,
          if (contentProfile.goal.isNotEmpty) contentProfile.goal,
          if (contentProfile.proposedApproach.isNotEmpty)
            contentProfile.proposedApproach,
          if (_firstSemanticHighlight(source.transcript) != null)
            _firstSemanticHighlight(source.transcript)!,
        ],
      );
      final rawTitle = result.title.trim();
      final title = rawTitle.isNotEmpty &&
              !StudyContentHeuristics.looksLikeGarbageTitle(rawTitle)
          ? rawTitle
          : (!StudyContentHeuristics.looksLikeGarbageTitle(source.titleHint)
              ? source.titleHint
              : contentProfile.topic);

      if (title.isEmpty) {
        throw const GenerationFailureException(
          'AI returned a note with no title.',
        );
      }

      return GatewayGenerationPayload(
        title: title,
        summary: summary,
        keyPoints: keyPoints,
        transcript: source.transcript,
        noteBody:
            result.noteBody.trim().isNotEmpty ? result.noteBody.trim() : null,
        metadata: {
          ...source.metadata,
          'Pipeline': 'ai_repository_generation',
        },
        citations: source.citations,
      );
    } on AiFailure catch (e) {
      throw GenerationFailureException(e.message);
    }
  }

  String _buildSourceText(IngestedSource source) {
    if (source.inputType == GenerationInputType.pdf) {
      return _buildPdfSourceText(source);
    }

    final buffer = StringBuffer();

    if (source.outline.isNotEmpty) {
      buffer.writeln('Key highlights:');
      for (final line in source.outline) {
        buffer.writeln('- $line');
      }
      buffer.writeln();
    }

    final chunks = _representativeChunks(source.chunks);
    if (chunks.isNotEmpty) {
      for (final chunk in chunks) {
        final text = chunk.text.trim();
        if (text.isEmpty) continue;
        final remaining = _maxSourceChars - buffer.length;
        if (remaining <= 0) break;
        final capped = _clipPreservingEdges(
          text,
          math.min(_maxChunkChars, remaining),
        );
        buffer.writeln('[${chunk.label}]');
        buffer.writeln(capped);
        buffer.writeln();
      }
    } else {
      buffer.write(_clipPreservingEdges(source.transcript, _maxSourceChars));
    }

    return buffer.toString().trim();
  }

  String _buildPdfSourceText(IngestedSource source) {
    final buffer = StringBuffer();
    final profile = StudyContentHeuristics.buildContentProfile(
      title: source.titleHint,
      summary: source.outline.isEmpty ? null : source.outline.first,
      keyPoints: source.outline,
      noteBody: source.transcript,
      transcript: source.transcript,
      sourceKind: 'pdf',
    );

    if (!StudyContentHeuristics.looksLikeGarbageTitle(source.titleHint)) {
      buffer.writeln('Document topic candidate: ${source.titleHint}');
      buffer.writeln();
    }

    if (source.outline.isNotEmpty) {
      buffer.writeln('PDF semantic highlights:');
      for (final line in source.outline) {
        final normalized = line.trim();
        if (normalized.isEmpty) continue;
        buffer.writeln('- $normalized');
      }
      buffer.writeln();
    }

    final globalSummary = source
        .metadata[LongDocumentStudyPipeline.metadataGlobalSummaryKey]
        ?.trim();
    final conceptList = source
        .metadata[LongDocumentStudyPipeline.metadataConceptListKey]
        ?.trim();
    final learningGoals = source
        .metadata[LongDocumentStudyPipeline.metadataLearningGoalsKey]
        ?.trim();
    final sectionMap = source
        .metadata[LongDocumentStudyPipeline.metadataSectionMapKey]
        ?.trim();
    final conceptGraph = source
        .metadata[LongDocumentStudyPipeline.metadataConceptGraphKey]
        ?.trim();
    if ((globalSummary ?? '').isNotEmpty ||
        (conceptList ?? '').isNotEmpty ||
        (learningGoals ?? '').isNotEmpty ||
        (sectionMap ?? '').isNotEmpty ||
        (conceptGraph ?? '').isNotEmpty) {
      buffer.writeln('Long document synthesis:');
      if ((globalSummary ?? '').isNotEmpty) {
        buffer.writeln('Global summary: $globalSummary');
      }
      if ((conceptList ?? '').isNotEmpty) {
        buffer.writeln('Concept list: $conceptList');
      }
      if ((learningGoals ?? '').isNotEmpty) {
        buffer.writeln('Learning goals: $learningGoals');
      }
      if ((sectionMap ?? '').isNotEmpty) {
        buffer.writeln('Section map: $sectionMap');
      }
      if ((conceptGraph ?? '').isNotEmpty) {
        buffer.writeln('Concept graph: $conceptGraph');
      }
      buffer.writeln();
    }

    if (profile.hasAcademicStructure) {
      buffer.writeln('Academic extraction:');
      for (final line in profile.toPromptLines()) {
        buffer.writeln('- $line');
      }
      buffer.writeln();
    }

    final selection = LongDocumentStudyPipeline.selectDiverseChunkSet(
      source.chunks,
      targetCount: _maxChunks,
      queryText: _pdfRetrievalQuery(source),
    );
    final chunks = selection.selectedChunks;
    if (chunks.isNotEmpty) {
      for (final chunk in chunks) {
        final text = chunk.text.trim();
        if (text.isEmpty) continue;
        final remaining = _maxSourceChars - buffer.length;
        if (remaining <= 0) break;
        final capped = _clipPreservingEdges(
          text,
          math.min(_maxChunkChars, remaining),
        );
        buffer.writeln('[${chunk.id}] ${chunk.label}');
        if (chunk.summary.trim().isNotEmpty) {
          buffer.writeln('Mini summary: ${chunk.summary.trim()}');
        }
        if (chunk.concepts.isNotEmpty) {
          buffer.writeln('Concepts: ${chunk.concepts.join(', ')}');
        }
        if (chunk.relations.isNotEmpty) {
          buffer.writeln('Relations: ${chunk.relations.take(3).join(' | ')}');
        }
        buffer.writeln(capped);
        buffer.writeln();
      }
    } else {
      buffer.write(_clipPreservingEdges(source.transcript, _maxSourceChars));
    }

    return buffer.toString().trim();
  }

  List<String> _sourceChunkInputsForOrchestrator(IngestedSource source) {
    if (source.inputType != GenerationInputType.pdf) {
      return source.chunks
          .map((chunk) => chunk.text)
          .where((text) => text.trim().isNotEmpty)
          .toList(growable: false);
    }
    final selection = LongDocumentStudyPipeline.selectDiverseChunkSet(
      source.chunks,
      targetCount: _maxChunks,
      queryText: _pdfRetrievalQuery(source),
    );
    return selection.selectedChunks
        .map((chunk) {
          final parts = <String>[
            '[${chunk.id}] ${chunk.label}',
            if (chunk.summary.trim().isNotEmpty)
              'Mini summary: ${chunk.summary.trim()}',
            if (chunk.concepts.isNotEmpty)
              'Concepts: ${chunk.concepts.join(', ')}',
            if (chunk.relations.isNotEmpty)
              'Relations: ${chunk.relations.take(3).join(' | ')}',
            _clipPreservingEdges(chunk.text, _maxChunkChars),
          ];
          return parts.join('\n');
        })
        .where((text) => text.trim().isNotEmpty)
        .toList(growable: false);
  }

  String _sanitizeSummary(
    String rawSummary, {
    required List<String> fallbackCandidates,
  }) {
    final summary = rawSummary.trim();
    if (summary.isNotEmpty &&
        !StudyContentHeuristics.looksLikeMetadataLine(summary) &&
        !StudyContentHeuristics.looksLikeGarbageTitle(summary) &&
        !StudyContentHeuristics.isGenericStudyPhrase(summary)) {
      return summary;
    }
    for (final candidate in fallbackCandidates) {
      final normalized = candidate.trim();
      if (normalized.isEmpty ||
          StudyContentHeuristics.looksLikeMetadataLine(normalized) ||
          StudyContentHeuristics.looksLikeGarbageTitle(normalized) ||
          StudyContentHeuristics.isGenericStudyPhrase(normalized)) {
        continue;
      }
      return normalized;
    }
    return '';
  }

  String? _firstSemanticHighlight(String transcript) {
    final highlights = StudyContentHeuristics.buildSemanticHighlights(
      transcript,
      maxItems: 1,
    );
    return highlights.isEmpty ? null : highlights.first;
  }

  List<String> _sanitizeKeyPoints(
    List<String> rawPoints, {
    required List<String> fallback,
  }) {
    final resolved = <String>[];

    void addAll(Iterable<String> input) {
      for (final point in input) {
        final normalized = point.trim();
        if (normalized.isEmpty ||
            StudyContentHeuristics.looksLikeMetadataLine(normalized) ||
            StudyContentHeuristics.isGenericStudyPhrase(normalized) ||
            resolved.any(
              (existing) => StudyContentHeuristics.areSemanticallySimilar(
                existing,
                normalized,
              ),
            )) {
          continue;
        }
        resolved.add(normalized);
        if (resolved.length == 4) return;
      }
    }

    addAll(rawPoints);
    if (resolved.length < 2) {
      addAll(fallback);
    }
    return resolved;
  }

  void _debugPdfSourceContext({
    required IngestedSource source,
    required String sourceText,
  }) {
    if (!kDebugMode || source.inputType != GenerationInputType.pdf) return;
    final selection = LongDocumentStudyPipeline.selectDiverseChunkSet(
      source.chunks,
      targetCount: _maxChunks,
      queryText: _pdfRetrievalQuery(source),
    );
    debugPrint('[ai.pdf] title=${source.titleHint}');
    debugPrint('[ai.pdf] source_metadata=${jsonEncode(source.metadata)}');
    debugPrint(
      '[ai.pdf] extracted_text_start=${StudyContentHeuristics.openingExcerpt(source.transcript, maxChars: 420)}',
    );
    debugPrint('[ai.pdf] outline=${jsonEncode(source.outline)}');
    selection.debugPrintLines('ai.pdf');
    debugPrint(
      '[ai.pdf] pre_ai_context=${StudyContentHeuristics.openingExcerpt(sourceText, maxChars: 2400)}',
    );
  }

  String _pdfRetrievalQuery(IngestedSource source) {
    return <String>[
      source.titleHint,
      ...source.outline.take(6),
      source.metadata[LongDocumentStudyPipeline.metadataGlobalSummaryKey] ?? '',
      source.metadata[LongDocumentStudyPipeline.metadataLearningGoalsKey] ?? '',
      source.metadata[LongDocumentStudyPipeline.metadataSectionMapKey] ?? '',
    ].where((item) => item.trim().isNotEmpty).join('\n');
  }

  List<SourceChunk> _representativeChunks(List<SourceChunk> chunks) {
    final clean = chunks
        .where((chunk) => chunk.text.trim().isNotEmpty)
        .toList(growable: false);
    if (clean.length <= _maxChunks) return clean;

    final indexes = <int>{0, clean.length - 1};
    for (int slot = 1; indexes.length < _maxChunks; slot++) {
      final index = ((slot * (clean.length - 1)) / (_maxChunks - 1)).round();
      indexes.add(index.clamp(0, clean.length - 1).toInt());
    }
    final ordered = indexes.toList()..sort();
    return ordered.map((index) => clean[index]).toList(growable: false);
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
