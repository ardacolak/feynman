import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';

Future<LibraryWork> persistGeneratedResultAsNote(GenerationResult result) {
  return addGeneratedLibraryWork(
    title: result.title,
    source: result.source,
    seedText: result.summary,
    transcript: result.transcript,
    editableBody: result.noteBody,
    summary: result.summary,
    keyPoints: result.keyPoints,
    sourceMetadata: result.sourceMetadata,
    citations: result.citations,
    sourceArtifactId: result.sourceArtifactId,
    generationRecordId: result.generationRecordId,
  );
}
