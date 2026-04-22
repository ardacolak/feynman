import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;
  late FlashcardService flashcardService;

  setUp(() {
    sqfliteFfiInit();
    tempDir = Directory.systemTemp.createTempSync('flashcard_service_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    flashcardService = FlashcardService(
      repository: repository,
      orchestrator: _DisabledFlashcardOrchestrator(),
    );
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('creates and reuses persisted flashcards for a note', () async {
    final note = LibraryWork(
      id: 'note_flashcards',
      title: 'Photosynthesis',
      dateTime: DateTime.utc(2026, 3, 8, 14),
      thumbnailType: WorkThumbnailType.book,
      playable: true,
      folderId: LibraryStore.allNotesId,
      source: 'PDF book or document',
      transcript: 'Photosynthesis converts sunlight into stored energy.',
      editableBody:
          'Photosynthesis turns sunlight, water, and carbon dioxide into glucose and oxygen.',
      summary: 'Photosynthesis stores sunlight as chemical energy in plants.',
      keyPoints: const [
        'Plants use sunlight to produce glucose.',
        'Water and carbon dioxide are converted during the process.',
      ],
    );

    await repository.insertLibraryNote(note.toDatabaseMap());

    final firstLoad = await flashcardService.loadOrCreateForNote(note);
    final secondLoad = await flashcardService.loadOrCreateForNote(note);

    expect(firstLoad, isNotEmpty);
    expect(firstLoad.length, greaterThanOrEqualTo(3));
    expect(
      secondLoad.map((card) => card.id).toList(),
      orderedEquals(firstLoad.map((card) => card.id).toList()),
    );

    final db = await database.open();
    final rows = await db.query(
      'flashcards',
      where: 'note_id = ?',
      whereArgs: [note.id],
      orderBy: 'sort_index ASC',
    );
    expect(rows, hasLength(firstLoad.length));
    expect(rows.first['prompt'], contains('Photosynthesis'));
  });
}

class _DisabledFlashcardOrchestrator extends AiOrchestrationService {
  _DisabledFlashcardOrchestrator();

  @override
  Future<FlashcardSetOutput> generateFlashcardsFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    throw const AiDisabledFailure('AI is disabled for this test.');
  }
}
