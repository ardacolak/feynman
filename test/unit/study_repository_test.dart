import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;

  setUp(() {
    sqfliteFfiInit();
    tempDir = Directory.systemTemp.createTempSync('study_repository_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('archives source, generation result, and library note', () async {
    final source = await repository.upsertSourceArtifact(
      request: const GenerationRequest(
        inputType: GenerationInputType.pdf,
        sourceLabel: 'PDF book or document',
        fileName: 'lesson.pdf',
        fileSizeBytes: 2048,
      ),
      source: const IngestedSource(
        inputType: GenerationInputType.pdf,
        source: 'PDF book or document',
        titleHint: 'Lesson',
        transcript: 'Photosynthesis converts sunlight into stored energy.',
        outline: ['Plants convert light into chemical energy'],
        metadata: {'File': 'lesson.pdf', 'Extraction': 'live_pdf_text'},
        citations: [
          SourceCitation(
            label: 'Opening excerpt',
            snippet: 'Photosynthesis converts sunlight into stored energy.',
          ),
        ],
        chunks: [
          SourceChunk(
            id: 'pdf_chunk_1',
            label: 'PDF chunk 1',
            text: 'Photosynthesis converts sunlight into stored energy.',
            pageStart: 2,
            pageEnd: 3,
            summary:
                'Main idea: Photosynthesis converts sunlight into stored energy.',
            concepts: <String>['Photosynthesis', 'Sunlight'],
            relations: <String>[
              'Photosynthesis converts sunlight into stored energy.',
            ],
          ),
        ],
      ),
    );

    final generation = await repository.insertGenerationResult(
      sourceArtifactId: source.id,
      result: const GenerationResult(
        source: 'PDF book or document',
        title: 'Lesson',
        summary: 'A concise lesson summary',
        keyPoints: ['Plants store sunlight as chemical energy'],
        transcript: 'Photosynthesis converts sunlight into stored energy.',
        noteBody: 'Lesson\n\nSummary\nA concise lesson summary',
        sourceMetadata: {'Pipeline': 'remote_generation_gateway'},
        citations: [
          SourceCitation(
            label: 'Opening excerpt',
            snippet: 'Photosynthesis converts sunlight into stored energy.',
          ),
        ],
      ),
    );

    await repository.insertLibraryNote(
      <String, Object?>{
        'id': 'note_1',
        'sourceArtifactId': source.id,
        'generationRecordId': generation.id,
        'title': 'Lesson',
        'dateTime': DateTime.utc(2026, 3, 8, 12).toIso8601String(),
        'thumbnailType': 'book',
        'playable': true,
        'folderId': 'all_notes',
        'source': 'PDF book or document',
        'transcript': 'Photosynthesis converts sunlight into stored energy.',
        'editableBody': 'Lesson\n\nSummary\nA concise lesson summary',
        'summary': 'A concise lesson summary',
        'keyPoints': const ['Plants store sunlight as chemical energy'],
        'sourceMetadata': const {'Pipeline': 'remote_generation_gateway'},
        'citations': const [
          {
            'label': 'Opening excerpt',
            'snippet': 'Photosynthesis converts sunlight into stored energy.',
          },
        ],
      },
    );

    final loadedNotes = await repository.loadLibraryNotes();
    final db = await database.open();
    final chunkRows = await db.query(
      'source_chunks',
      where: 'artifact_id = ?',
      whereArgs: [source.id],
    );
    final generationRows = await db.query(
      'generation_results',
      where: 'id = ?',
      whereArgs: [generation.id],
    );
    final loadedChunks = await repository.loadSourceChunksForArtifact(
      source.id,
    );
    final cachedGeneration = await repository.loadLatestGenerationForArtifact(
      source.id,
    );

    expect(source.contentHash, isNotEmpty);
    expect(loadedNotes, hasLength(1));
    expect(loadedNotes.single['sourceArtifactId'], source.id);
    expect(loadedNotes.single['generationRecordId'], generation.id);
    expect(chunkRows, hasLength(1));
    expect(chunkRows.single['text'], contains('sunlight'));
    expect(chunkRows.single['summary'], contains('Photosynthesis'));
    expect(loadedChunks.single.pageStart, 2);
    expect(loadedChunks.single.concepts, contains('Photosynthesis'));
    expect(generationRows, hasLength(1));
    expect(cachedGeneration?.generationRecordId, generation.id);
    expect(cachedGeneration?.title, 'Lesson');
  });

  test('upsertSourceArtifact reuses content hash and refreshes chunks',
      () async {
    const request = GenerationRequest(
      inputType: GenerationInputType.youtube,
      sourceLabel: 'YouTube Video',
      url: 'https://youtube.com/watch?v=abc123',
      videoId: 'abc123',
    );

    final first = await repository.upsertSourceArtifact(
      request: request,
      source: const IngestedSource(
        inputType: GenerationInputType.youtube,
        source: 'YouTube Video',
        titleHint: 'Video',
        transcript: 'A B C',
        chunks: [
          SourceChunk(
            id: 'youtube_chunk_1',
            label: 'Chunk 1',
            text: 'A B C',
          ),
        ],
      ),
    );

    final second = await repository.upsertSourceArtifact(
      request: request,
      source: const IngestedSource(
        inputType: GenerationInputType.youtube,
        source: 'YouTube Video',
        titleHint: 'Video',
        transcript: 'A B C',
        chunks: [
          SourceChunk(
            id: 'youtube_chunk_1_rewritten',
            label: 'Chunk 1',
            text: 'A B C refreshed',
          ),
        ],
      ),
    );

    final db = await database.open();
    final artifactRows = await db.query('source_artifacts');
    final chunkRows = await db.query(
      'source_chunks',
      where: 'artifact_id = ?',
      whereArgs: [first.id],
    );

    expect(second.id, first.id);
    expect(artifactRows, hasLength(1));
    expect(chunkRows, hasLength(1));
    expect(chunkRows.single['text'], 'A B C refreshed');
  });
}
