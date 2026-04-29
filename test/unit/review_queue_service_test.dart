import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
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
  late ReviewQueueService reviewQueueService;
  late LibraryWork note;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    tempDir = Directory.systemTemp.createTempSync('review_queue_service_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    flashcardService = FlashcardService(repository: repository);
    reviewQueueService = ReviewQueueService(repository: repository);
    note = LibraryWork(
      id: 'note_review_queue',
      title: 'Mitosis',
      dateTime: DateTime.utc(2026, 3, 8, 17),
      thumbnailType: WorkThumbnailType.book,
      playable: true,
      folderId: LibraryStore.allNotesId,
      source: 'YouTube Video',
      transcript: 'Mitosis creates two identical daughter cells.',
      editableBody:
          'Mitosis creates two identical daughter cells and supports growth.',
      summary: 'Mitosis supports growth by producing identical daughter cells.',
      keyPoints: const [
        'Mitosis produces two identical daughter cells.',
        'The process supports growth and tissue repair.',
        'Chromosomes are copied before the cells divide.',
      ],
    );
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('again/good/easy update spaced repetition state and queue', () async {
    await repository.insertLibraryNote(note.toDatabaseMap());
    final cards = await flashcardService.loadOrCreateForNote(note);
    final initialQueue = await reviewQueueService.getTodayReview();

    expect(initialQueue.length, cards.length);

    await reviewQueueService.rateReview(cards[0].id, ReviewRating.good);
    await reviewQueueService.rateReview(cards[1].id, ReviewRating.easy);
    await reviewQueueService.rateReview(cards[2].id, ReviewRating.again);

    final goodState = await repository.loadFlashcardReview(cards[0].id);
    final easyState = await repository.loadFlashcardReview(cards[1].id);
    final againState = await repository.loadFlashcardReview(cards[2].id);
    final updatedQueue = await reviewQueueService.getTodayReview();

    expect(goodState, isNotNull);
    expect(easyState, isNotNull);
    expect(againState, isNotNull);
    expect(goodState!.intervalDays, 1);
    expect(easyState!.intervalDays, 3);
    expect(againState!.intervalDays, 0);
    expect(
      updatedQueue.map((item) => item.id),
      contains(cards[2].id),
    );
    expect(
      updatedQueue.map((item) => item.id),
      isNot(contains(cards[0].id)),
    );
    expect(
      updatedQueue.map((item) => item.id),
      isNot(contains(cards[1].id)),
    );
  });
}
