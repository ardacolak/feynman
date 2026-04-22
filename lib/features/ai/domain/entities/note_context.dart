import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/text/study_content_heuristics.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';

@immutable
class NoteContext {
  const NoteContext({
    required this.noteId,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.noteBody,
    this.transcript,
    this.sourceChunks = const <SourceChunk>[],
    this.globalSummary,
    this.conceptGraph,
    this.sectionMap = const <String>[],
    this.learningGoals = const <String>[],
  });

  final String noteId;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final String noteBody;
  final String? transcript;
  final List<SourceChunk> sourceChunks;
  final String? globalSummary;
  final String? conceptGraph;
  final List<String> sectionMap;
  final List<String> learningGoals;

  static const int _maxBodyLength = 3600;
  static const int _maxTranscriptLength = 2200;
  static const int _maxRetrievedChunkLength = 760;

  String get effectiveTitle => StudyContentHeuristics.resolveTopicTitle(
        preferredTitle: title,
        summary: summary,
        keyPoints: keyPoints,
        noteBody: noteBody,
        transcript: transcript,
        fallback: 'Generated note',
      );

  StudyContentProfile get contentProfile =>
      StudyContentHeuristics.buildContentProfile(
        title: effectiveTitle,
        summary: summary,
        keyPoints: keyPoints,
        noteBody: noteBody,
        transcript: transcript,
        sourceKind: sourceChunks.isEmpty ? null : 'pdf',
      );

  String get conceptSummary => StudyContentHeuristics.buildConceptSummary(
        title: effectiveTitle,
        summary: summary,
        keyPoints: keyPoints,
        noteBody: noteBody,
        transcript: transcript,
        sourceKind: sourceChunks.isEmpty ? null : 'pdf',
      );

  String toPromptContext() {
    final buffer = StringBuffer();
    final hasRetrievedChunks = sourceChunks.isNotEmpty;
    buffer.writeln('=== STUDY NOTE CONTEXT ===');
    buffer.writeln('TOPIC: $effectiveTitle');
    buffer.writeln(hasRetrievedChunks
        ? 'Treat the topic label and high-level summaries as weak hints only. For long-document study tasks, RETRIEVED SOURCE CHUNKS are the primary grounding and the note body is secondary.'
        : 'Treat the topic label as a hint only. Use the concept summary and note body as the main grounding.');
    if (hasRetrievedChunks) {
      buffer.writeln('RETRIEVED SOURCE CHUNKS (PRIMARY GROUNDING):');
      for (final chunk in sourceChunks.take(8)) {
        final pageLabel = chunk.pageLabel;
        final heading = pageLabel.isEmpty
            ? '[${chunk.id}] ${chunk.label}'
            : '[${chunk.id}] ${chunk.label} $pageLabel';
        buffer.writeln(heading);
        if (chunk.summary.trim().isNotEmpty) {
          buffer.writeln('Mini summary: ${chunk.summary.trim()}');
        }
        if (chunk.concepts.isNotEmpty) {
          buffer.writeln('Concepts: ${chunk.concepts.join(', ')}');
        }
        if (chunk.relations.isNotEmpty) {
          buffer.writeln('Relations: ${chunk.relations.take(3).join(' | ')}');
        }
        buffer.writeln(
          'Excerpt: ${_clipPreservingEdges(chunk.text, _maxRetrievedChunkLength)}',
        );
        buffer.writeln();
      }
    }
    final summaryBlock = conceptSummary;
    if (summaryBlock.isNotEmpty) {
      buffer.writeln('CONCEPT SUMMARY:');
      buffer.writeln(summaryBlock);
    }
    final profile = contentProfile;
    if (profile.hasAcademicStructure) {
      buffer.writeln('ACADEMIC STRUCTURE:');
      for (final line in profile.toPromptLines()) {
        buffer.writeln('- $line');
      }
    }
    final cleanGlobalSummary = globalSummary?.trim() ?? '';
    final cleanConceptGraph = conceptGraph?.trim() ?? '';
    final hasLongDocumentContext = cleanGlobalSummary.isNotEmpty ||
        cleanConceptGraph.isNotEmpty ||
        sectionMap.isNotEmpty ||
        learningGoals.isNotEmpty ||
        sourceChunks.isNotEmpty;
    if (hasLongDocumentContext) {
      buffer.writeln('LONG DOCUMENT SYNTHESIS:');
      if (cleanGlobalSummary.isNotEmpty) {
        buffer.writeln('Global summary: $cleanGlobalSummary');
      }
      if (learningGoals.isNotEmpty) {
        buffer.writeln('Learning goals:');
        for (final goal in learningGoals.take(8)) {
          buffer.writeln('- $goal');
        }
      }
      if (sectionMap.isNotEmpty) {
        buffer.writeln('Section map:');
        for (final section in sectionMap.take(10)) {
          buffer.writeln('- $section');
        }
      }
      if (cleanConceptGraph.isNotEmpty) {
        buffer.writeln('Concept graph: $cleanConceptGraph');
      }
    }
    final cleanKeyPoints = keyPoints
        .map((point) => point.trim())
        .where(
          (point) =>
              point.isNotEmpty &&
              !StudyContentHeuristics.looksLikeMetadataLine(point),
        )
        .toList(growable: false);
    if (cleanKeyPoints.isNotEmpty) {
      buffer.writeln('KEY POINTS:');
      for (final point in cleanKeyPoints) {
        buffer.writeln('- $point');
      }
    }
    buffer.writeln('NOTE BODY:');
    final body = _clipPreservingEdges(noteBody, _maxBodyLength);
    buffer.write(body);
    final transcriptText = transcript?.trim() ?? '';
    if (transcriptText.isNotEmpty && transcriptText != noteBody.trim()) {
      buffer.writeln();
      buffer.writeln();
      buffer.writeln('SOURCE EXCERPTS:');
      buffer.write(_clipPreservingEdges(transcriptText, _maxTranscriptLength));
    }
    return buffer.toString();
  }

  static String _clipPreservingEdges(String text, int maxLength) {
    final trimmed = text.trim();
    if (trimmed.length <= maxLength) return trimmed;
    final headLength = (maxLength * 0.7).round();
    final tailLength = maxLength - headLength;
    final head = trimmed.substring(0, headLength).trimRight();
    final tail = trimmed.substring(trimmed.length - tailLength).trimLeft();
    return '$head\n\n[...]\n\n$tail';
  }

  factory NoteContext.fromLibraryWork(LibraryWork note) {
    return NoteContext(
      noteId: note.id,
      title: note.title,
      summary: note.summary,
      keyPoints: note.keyPoints,
      noteBody: note.editableBody,
      transcript: note.transcript.trim().isEmpty ? null : note.transcript,
      globalSummary: note
          .sourceMetadata[LongDocumentStudyPipeline.metadataGlobalSummaryKey],
      conceptGraph: note
          .sourceMetadata[LongDocumentStudyPipeline.metadataConceptGraphKey],
      sectionMap: _splitMetadataList(
        note.sourceMetadata[LongDocumentStudyPipeline.metadataSectionMapKey],
      ),
      learningGoals: _splitMetadataList(
        note.sourceMetadata[LongDocumentStudyPipeline.metadataLearningGoalsKey],
      ),
    );
  }

  NoteContext copyWith({
    String? noteId,
    String? title,
    String? summary,
    List<String>? keyPoints,
    String? noteBody,
    String? transcript,
    List<SourceChunk>? sourceChunks,
    String? globalSummary,
    String? conceptGraph,
    List<String>? sectionMap,
    List<String>? learningGoals,
  }) {
    return NoteContext(
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      noteBody: noteBody ?? this.noteBody,
      transcript: transcript ?? this.transcript,
      sourceChunks: sourceChunks ?? this.sourceChunks,
      globalSummary: globalSummary ?? this.globalSummary,
      conceptGraph: conceptGraph ?? this.conceptGraph,
      sectionMap: sectionMap ?? this.sectionMap,
      learningGoals: learningGoals ?? this.learningGoals,
    );
  }

  static List<String> _splitMetadataList(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return const <String>[];
    return value
        .split(RegExp(r'\s*\|\s*'))
        .map(StudyContentHeuristics.normalizeInlineText)
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }
}
