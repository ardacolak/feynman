import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/application/quiz_service.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;
  late QuizService quizService;

  setUp(() {
    sqfliteFfiInit();
    tempDir = Directory.systemTemp.createTempSync('quiz_service_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    quizService = QuizService(
      repository: repository,
      orchestrator: _DisabledQuizOrchestrator(),
    );
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('creates and reuses persisted quiz questions for a note', () async {
    final note = LibraryWork(
      id: 'note_quiz',
      title: 'Cell Respiration',
      dateTime: DateTime.utc(2026, 3, 8, 16),
      thumbnailType: WorkThumbnailType.book,
      playable: true,
      folderId: LibraryStore.allNotesId,
      source: 'PDF book or document',
      transcript:
          'Cell respiration converts glucose into usable energy in the form of ATP.',
      editableBody:
          'Cell respiration converts glucose into ATP and supports energy transfer in cells.',
      summary: 'Cell respiration helps cells convert glucose into usable ATP.',
      keyPoints: const [
        'Cells break down glucose to produce ATP.',
        'The process supports energy transfer needed for cell activity.',
      ],
    );

    await repository.insertLibraryNote(note.toDatabaseMap());

    final firstLoad = await quizService.loadOrCreateForNote(note);
    final secondLoad = await quizService.loadOrCreateForNote(note);

    expect(firstLoad, isNotEmpty);
    expect(firstLoad.length, greaterThanOrEqualTo(5));
    expect(firstLoad.first.options, hasLength(4));
    expect(
      firstLoad.map((question) => question.prompt).toSet().length,
      firstLoad.length,
    );
    expect(
      firstLoad.where(
        (question) => question.prompt
            .toLowerCase()
            .contains('which key point is included'),
      ),
      isEmpty,
    );
    expect(
      secondLoad.map((question) => question.id).toList(),
      orderedEquals(firstLoad.map((question) => question.id).toList()),
    );

    final db = await database.open();
    final rows = await db.query(
      'quiz_questions',
      where: 'note_id = ?',
      whereArgs: [note.id],
      orderBy: 'sort_index ASC',
    );
    expect(rows, hasLength(firstLoad.length));
    expect(rows.first['prompt'], contains('Cell Respiration'));
  });
}

class _DisabledQuizOrchestrator extends AiOrchestrationService {
  _DisabledQuizOrchestrator();

  @override
  Future<QuizOutput> generateQuizFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) {
    throw const AiDisabledFailure('AI is disabled for this test.');
  }
}
