import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/create/data/long_document_study_pipeline.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class LongDocumentNoteContextBuilder {
  LongDocumentNoteContextBuilder._();

  static Future<NoteContext> build({
    required LibraryWork note,
    StudyRepository? repository,
    int targetChunks = 8,
    String debugFlow = 'study',
  }) async {
    final baseContext = NoteContext.fromLibraryWork(note);
    final artifactId = note.sourceArtifactId?.trim() ?? '';
    if (artifactId.isEmpty) return baseContext;

    final chunks = await (repository ?? StudyRepository.instance)
        .loadSourceChunksForArtifact(artifactId);
    if (chunks.isEmpty) return baseContext;

    final retrievalQuery = <String>[
      baseContext.effectiveTitle,
      baseContext.conceptSummary,
      ...baseContext.keyPoints.take(6),
      ...baseContext.sectionMap.take(6),
      ...baseContext.learningGoals.take(4),
    ].where((item) => item.trim().isNotEmpty).join('\n');
    var selection = LongDocumentStudyPipeline.selectDiverseChunkSet(
      chunks,
      targetCount: targetChunks,
      queryText: retrievalQuery,
    );
    final dominantPageShare =
        selection.pageDistribution.isEmpty || selection.selectedChunks.isEmpty
            ? 0.0
            : selection.pageDistribution.values.reduce(math.max) /
                selection.selectedChunks.length;
    if (selection.selectedChunks.length >= 3 &&
        dominantPageShare > 0.5 &&
        chunks.length > targetChunks) {
      selection = LongDocumentStudyPipeline.selectDiverseChunkSet(
        chunks,
        targetCount: math.min(chunks.length, targetChunks + 2),
        queryText: retrievalQuery,
      );
    }
    if (kDebugMode) {
      selection.debugPrintLines(debugFlow);
    }
    return baseContext.copyWith(sourceChunks: selection.selectedChunks);
  }
}
