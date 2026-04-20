import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/sqlite_analytics_repository.dart';
import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:ogrenme_ui_clone/features/library/application/flashcard_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('tr');
  });

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;
  late StudyActivityService activityService;
  late FlashcardService flashcardService;
  late ReviewQueueService reviewQueueService;
  late SqliteAnalyticsRepository analyticsRepository;
  late LibraryWork note;

  setUp(() {
    sqfliteFfiInit();
    tempDir =
        Directory.systemTemp.createTempSync('sqlite_analytics_repository_test');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    activityService = StudyActivityService(database: database);
    flashcardService = FlashcardService(repository: repository);
    reviewQueueService = ReviewQueueService(
      repository: repository,
      activityService: activityService,
    );
    analyticsRepository = SqliteAnalyticsRepository(
      database: database,
      reviewQueueService: reviewQueueService,
    );
    note = LibraryWork(
      id: 'note_analytics',
      title: 'Photosynthesis',
      dateTime: DateTime.now(),
      thumbnailType: WorkThumbnailType.book,
      playable: true,
      folderId: LibraryStore.allNotesId,
      source: 'PDF book or document',
      transcript: 'Photosynthesis converts sunlight into stored energy.',
      editableBody:
          'Photosynthesis converts sunlight, water, and carbon dioxide into glucose and oxygen.',
      summary: 'Photosynthesis stores sunlight as chemical energy in plants.',
      keyPoints: const [
        'Plants use sunlight to produce glucose.',
        'Water and carbon dioxide are converted during the process.',
      ],
    );
  });

  tearDown(() async {
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('builds daily stats, kpis, topics and review queue from stored events',
      () async {
    await repository.insertLibraryNote(note.toDatabaseMap());
    await activityService.logNoteCreated(note);
    final cards = await flashcardService.loadOrCreateForNote(note);
    await reviewQueueService.rateReview(
      cards[0].id,
      ReviewRating.good,
      durationSeconds: 90,
    );
    await reviewQueueService.rateReview(
      cards[1].id,
      ReviewRating.easy,
      durationSeconds: 120,
    );
    await activityService.logQuizCompleted(
      note: note,
      score: 3,
      totalQuestions: 4,
      durationSeconds: 180,
    );

    final stats = await analyticsRepository.getDailyStats(days: 7);
    final today = stats.last;
    final kpis = await analyticsRepository.getKpis();
    final topics = await analyticsRepository.getTopTopics();
    final insights = await analyticsRepository.getInsights();
    final reviewQueue = await analyticsRepository.getTodayReview();

    expect(stats, hasLength(7));
    expect(today.notesCreated, 1);
    expect(today.quizzesCompleted, 1);
    expect(today.flashcardsReviewed, 2);
    expect(today.studyMinutes, greaterThan(0));
    expect(today.avgQuizScore, 75);

    expect(kpis['notesCreated'], 1);
    expect(kpis['avgQuizScore'], 75);
    expect(kpis['studyTimeWeek'], greaterThan(0));
    expect(kpis['streakDays'], 1);

    expect(topics, isNotEmpty);
    expect(topics.first.topic, 'Photosynthesis');
    expect(topics.first.progressPercent, greaterThan(0));
    expect(topics.first.masteryLabel, isNotEmpty);
    expect(topics.first.detail, isNotEmpty);

    expect(insights, isNotEmpty);
    expect(insights.map((item) => item.id), contains('strongest_topic'));
    expect(
      insights.firstWhere((item) => item.id == 'strongest_topic').value,
      'Photosynthesis',
    );

    expect(reviewQueue.length, cards.length - 2);
  });
}
