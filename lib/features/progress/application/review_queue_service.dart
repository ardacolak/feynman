import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/study_activity_service.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class ReviewQueueService {
  ReviewQueueService({
    StudyRepository? repository,
    StudyActivityService? activityService,
  })  : _repository = repository ?? StudyRepository.instance,
        _activityService = activityService ?? StudyActivityService.instance;

  static final ReviewQueueService instance = ReviewQueueService();

  final StudyRepository _repository;
  final StudyActivityService _activityService;

  Future<List<ReviewItem>> getTodayReview({int limit = 20}) async {
    await _repository.syncMissingFlashcardReviewStates();

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final records = await _repository.loadDueFlashcardReviews(
      dueBefore: now,
      limit: limit,
    );

    return records
        .map(
          (record) => ReviewItem(
            id: record.flashcardId,
            title: record.noteTitle,
            prompt: record.prompt,
            answer: record.answer,
            sourceLabel: record.sourceLabel,
            status: record.dueAt.isBefore(startOfDay)
                ? ReviewStatus.overdue
                : ReviewStatus.today,
            dueAt: record.dueAt,
          ),
        )
        .toList();
  }

  Future<void> rateReview(
    String flashcardId,
    ReviewRating rating, {
    int durationSeconds = 45,
  }) async {
    await _repository.syncMissingFlashcardReviewStates();
    final record = await _repository.loadFlashcardReview(flashcardId);
    if (record == null) return;

    final now = DateTime.now();
    final nextState = _nextState(record, rating, now);
    await _repository.updateFlashcardReviewState(
      flashcardId: record.flashcardId,
      noteId: record.noteId,
      dueAt: nextState.dueAt,
      intervalDays: nextState.intervalDays,
      easeFactor: nextState.easeFactor,
      repetitions: nextState.repetitions,
      lastReviewedAt: now,
      lastRating: rating.name,
    );
    await _activityService.logFlashcardReviewed(
      noteId: record.noteId,
      title: record.noteTitle,
      rating: rating,
      durationSeconds: durationSeconds,
      sourceLabel: record.sourceLabel,
    );
  }

  _ReviewState _nextState(
    StoredFlashcardReviewRecord record,
    ReviewRating rating,
    DateTime now,
  ) {
    if (rating == ReviewRating.again) {
      return _ReviewState(
        dueAt: now,
        intervalDays: 0,
        easeFactor:
            ((record.easeFactor - 0.2).clamp(1.3, 3.0) as num).toDouble(),
        repetitions: 0,
      );
    }

    final nextRepetitions = record.repetitions + 1;
    if (rating == ReviewRating.good) {
      final nextInterval = _goodInterval(record);
      return _ReviewState(
        dueAt: now.add(Duration(days: nextInterval)),
        intervalDays: nextInterval,
        easeFactor: (record.easeFactor.clamp(1.3, 3.0) as num).toDouble(),
        repetitions: nextRepetitions,
      );
    }

    final easyFactor =
        ((record.easeFactor + 0.15).clamp(1.3, 3.0) as num).toDouble();
    final nextInterval = _easyInterval(record, easyFactor);
    return _ReviewState(
      dueAt: now.add(Duration(days: nextInterval)),
      intervalDays: nextInterval,
      easeFactor: easyFactor,
      repetitions: nextRepetitions,
    );
  }

  int _goodInterval(StoredFlashcardReviewRecord record) {
    if (record.repetitions <= 0) return 1;
    if (record.repetitions == 1) return 3;
    final base = record.intervalDays <= 0 ? 3 : record.intervalDays;
    return ((base * record.easeFactor).round().clamp(1, 120) as num).toInt();
  }

  int _easyInterval(StoredFlashcardReviewRecord record, double easeFactor) {
    if (record.repetitions <= 0) return 3;
    if (record.repetitions == 1) return 6;
    final base = record.intervalDays <= 0 ? 4 : record.intervalDays;
    return (((base * (easeFactor + 0.15)).round().clamp(2, 180)) as num)
        .toInt();
  }
}

class _ReviewState {
  final DateTime dueAt;
  final int intervalDays;
  final double easeFactor;
  final int repetitions;

  const _ReviewState({
    required this.dueAt,
    required this.intervalDays,
    required this.easeFactor,
    required this.repetitions,
  });
}
