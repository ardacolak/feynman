import 'package:ogrenme_ui_clone/l10n/app_localizations.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:intl/intl.dart';

class SqliteAnalyticsRepository implements AnalyticsRepository {
  SqliteAnalyticsRepository({
    StudyDatabase? database,
    ReviewQueueService? reviewQueueService,
  })  : _database = database ?? StudyDatabase.instance,
        _reviewQueueService = reviewQueueService ?? ReviewQueueService.instance;

  final StudyDatabase _database;
  final ReviewQueueService _reviewQueueService;

  @override
  Future<List<DailyStat>> getDailyStats({int days = 28}) async {
    final normalizedDays = days.clamp(7, 120);
    final today = _dayOnly(DateTime.now());
    final start = today.subtract(Duration(days: normalizedDays - 1));
    final end = today.add(const Duration(days: 1));
    final db = await _database.open();
    final rows = await db.query(
      'study_events',
      where: 'occurred_at >= ? AND occurred_at < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'occurred_at ASC',
    );

    final grouped = <String, _DailyAccumulator>{};
    for (final row in rows) {
      final occurredAt = _parseDate(row['occurred_at']);
      if (occurredAt == null) continue;
      final dayKey = _dayOnly(occurredAt).toIso8601String();
      final bucket = grouped.putIfAbsent(dayKey, _DailyAccumulator.new);
      bucket.durationSeconds += (row['duration_seconds'] as int?)?.toInt() ?? 0;
      bucket.sessions +=
          ((row['duration_seconds'] as int?)?.toInt() ?? 0) > 0 ? 1 : 0;

      final eventType = row['event_type']?.toString() ?? '';
      if (eventType == 'note_created') {
        bucket.notesCreated++;
      } else if (eventType == 'quiz_completed') {
        bucket.quizzesCompleted++;
        final score = (row['score'] as int?)?.toInt() ?? 0;
        final totalQuestions = (row['total_questions'] as int?)?.toInt() ?? 0;
        if (totalQuestions > 0) {
          bucket.quizScoreTotal += ((score / totalQuestions) * 100).round();
          bucket.quizScoreCount++;
        }
      } else if (eventType == 'flashcard_reviewed') {
        bucket.flashcardsReviewed++;
      }
    }

    final stats = <DailyStat>[];
    for (int i = 0; i < normalizedDays; i++) {
      final date = start.add(Duration(days: i));
      final key = date.toIso8601String();
      final bucket = grouped[key] ?? _DailyAccumulator();
      stats.add(
        DailyStat(
          date: date,
          studyMinutes: (bucket.durationSeconds / 60).round(),
          sessions: bucket.sessions,
          notesCreated: bucket.notesCreated,
          quizzesCompleted: bucket.quizzesCompleted,
          flashcardsReviewed: bucket.flashcardsReviewed,
          avgQuizScore: bucket.quizScoreCount == 0
              ? 0
              : (bucket.quizScoreTotal / bucket.quizScoreCount).round(),
        ),
      );
    }
    return stats;
  }

  @override
  Future<List<TopicStat>> getTopTopics() async {
    final topics = await _loadTopicAggregates(days: 30);
    return topics.take(5).map((item) => item.toTopicStat()).toList();
  }

  @override
  Future<List<InsightStat>> getInsights() async {
    final now = DateTime.now();
    final start = _dayOnly(now).subtract(const Duration(days: 27));
    final db = await _database.open();
    final eventRows = await db.query(
      'study_events',
      columns: ['occurred_at', 'duration_seconds'],
      where: 'occurred_at >= ?',
      whereArgs: [start.toIso8601String()],
      orderBy: 'occurred_at ASC',
    );
    final topics = await _loadTopicAggregates(days: 30);

    if (eventRows.isEmpty && topics.isEmpty) {
      return [
        InsightStat(
          id: 'start_here',
          label: _l10n.insightStartHere,
          value: _l10n.insightCreateFirstNote,
          detail: _l10n.insightUnlockAfterFirstSession,
        ),
      ];
    }

    final insights = <InsightStat>[];

    final bestDay = _buildBestDayInsight(eventRows);
    if (bestDay != null) insights.add(bestDay);

    final peakTime = _buildPeakTimeInsight(eventRows);
    if (peakTime != null) insights.add(peakTime);

    final strongestTopic = _buildStrongestTopicInsight(topics);
    if (strongestTopic != null) insights.add(strongestTopic);

    final focusTopic = _buildFocusTopicInsight(topics);
    if (focusTopic != null) insights.add(focusTopic);

    return insights;
  }

  @override
  Future<List<ReviewItem>> getTodayReview() {
    return _reviewQueueService.getTodayReview();
  }

  @override
  Future<Map<String, num>> getKpis() async {
    final last7 = await getDailyStats(days: 7);
    final studyTimeWeek =
        last7.fold<int>(0, (sum, day) => sum + day.studyMinutes);
    final notesCreated =
        last7.fold<int>(0, (sum, day) => sum + day.notesCreated);

    int quizScoreTotal = 0;
    int quizScoreCount = 0;
    for (final day in last7) {
      if (day.avgQuizScore > 0) {
        quizScoreTotal += day.avgQuizScore;
        quizScoreCount++;
      }
    }

    int streak = 0;
    for (int i = last7.length - 1; i >= 0; i--) {
      if (last7[i].studyMinutes > 0) {
        streak++;
      } else {
        break;
      }
    }

    return <String, num>{
      'streakDays': streak,
      'studyTimeWeek': studyTimeWeek,
      'notesCreated': notesCreated,
      'avgQuizScore':
          quizScoreCount == 0 ? 0 : (quizScoreTotal / quizScoreCount).round(),
    };
  }

  Future<List<_TopicAggregate>> _loadTopicAggregates({int days = 30}) async {
    final db = await _database.open();
    final now = DateTime.now();
    final since = _dayOnly(now).subtract(Duration(days: days - 1));

    final notes = await db.query(
      'library_notes',
      columns: ['id', 'title'],
      where: 'deleted_at IS NULL',
      orderBy: 'updated_at DESC',
    );
    if (notes.isEmpty) return const <_TopicAggregate>[];

    final eventRows = await db.query(
      'study_events',
      where: 'note_id IS NOT NULL AND occurred_at >= ?',
      whereArgs: [since.toIso8601String()],
      orderBy: 'occurred_at ASC',
    );
    final reviewRows = await db.rawQuery('''
      SELECT note_id, due_at, interval_days, ease_factor, repetitions, last_rating
      FROM flashcard_review_state
    ''');

    final eventsByNote = <String, List<Map<String, Object?>>>{};
    for (final row in eventRows) {
      final noteId = row['note_id']?.toString();
      if (noteId == null || noteId.isEmpty) continue;
      eventsByNote.putIfAbsent(noteId, () => <Map<String, Object?>>[]).add(row);
    }

    final reviewByNote = <String, List<Map<String, Object?>>>{};
    for (final row in reviewRows) {
      final noteId = row['note_id']?.toString();
      if (noteId == null || noteId.isEmpty) continue;
      reviewByNote.putIfAbsent(noteId, () => <Map<String, Object?>>[]).add(row);
    }

    final topics = <_TopicAggregate>[];
    for (final note in notes) {
      final noteId = note['id']?.toString() ?? '';
      final title = note['title']?.toString() ?? 'Untitled note';
      final noteEvents = eventsByNote[noteId] ?? const <Map<String, Object?>>[];
      final noteReviews =
          reviewByNote[noteId] ?? const <Map<String, Object?>>[];
      if (noteEvents.isEmpty && noteReviews.isEmpty) continue;

      topics.add(
        _buildTopicAggregate(
          noteId: noteId,
          title: title,
          events: noteEvents,
          reviews: noteReviews,
          now: now,
        ),
      );
    }

    topics.sort((a, b) {
      final rankCompare = b.rank.compareTo(a.rank);
      if (rankCompare != 0) return rankCompare;
      final masteryCompare = b.mastery.compareTo(a.mastery);
      if (masteryCompare != 0) return masteryCompare;
      return a.title.compareTo(b.title);
    });
    return topics;
  }

  _TopicAggregate _buildTopicAggregate({
    required String noteId,
    required String title,
    required List<Map<String, Object?>> events,
    required List<Map<String, Object?>> reviews,
    required DateTime now,
  }) {
    final quizAverage = _averageQuizScore(events);
    final recallAverage = _reviewRecallScore(events, reviews: reviews);
    final stability = _stabilityScore(reviews, now);
    final consistency = _consistencyScore(events, now);
    final overdueCount = _overdueCount(reviews, now);
    final dueTodayCount = _dueTodayCount(reviews, now);
    final mastery = _masteryScore(
      quizAverage: quizAverage,
      recallAverage: recallAverage,
      stability: stability,
      consistency: consistency,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
    );
    final trendDelta = _trendDelta(events, reviews, now);
    final improving = trendDelta >= 4 ||
        (trendDelta >= 0 && mastery >= 70 && overdueCount == 0);
    final detail = _topicDetail(
      quizAverage: quizAverage,
      recallAverage: recallAverage,
      trendDelta: trendDelta,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      mastery: mastery,
    );
    final rank = mastery +
        (events.length * 4).clamp(0, 28) +
        (reviews.length * 3).clamp(0, 24) +
        (trendDelta > 0 ? trendDelta : 0) -
        (overdueCount * 6);

    return _TopicAggregate(
      noteId: noteId,
      title: title,
      mastery: mastery,
      improving: improving,
      masteryLabel: _masteryLabel(mastery),
      detail: detail,
      overdueCount: overdueCount,
      dueTodayCount: dueTodayCount,
      trendDelta: trendDelta,
      quizAverage: quizAverage,
      recallAverage: recallAverage,
      rank: rank,
    );
  }

  InsightStat? _buildBestDayInsight(List<Map<String, Object?>> rows) {
    final buckets = <int, _InsightBucket>{};
    for (final row in rows) {
      final occurredAt = _parseDate(row['occurred_at']);
      if (occurredAt == null) continue;
      final weekday = occurredAt.weekday;
      final bucket = buckets.putIfAbsent(weekday, _InsightBucket.new);
      final durationSeconds = (row['duration_seconds'] as int?)?.toInt() ?? 0;
      if (durationSeconds > 0) {
        bucket.totalWeight += durationSeconds;
        bucket.totalMinutes += (durationSeconds / 60).round();
      } else {
        bucket.totalWeight += 15;
      }
      bucket.hitCount++;
    }
    if (buckets.isEmpty) return null;

    final bestEntry = buckets.entries.reduce((best, current) {
      final bestScore = best.value.averageWeight;
      final currentScore = current.value.averageWeight;
      if (currentScore == bestScore) {
        return current.value.totalWeight > best.value.totalWeight
            ? current
            : best;
      }
      return currentScore > bestScore ? current : best;
    });
    final value = _weekdayLabel(bestEntry.key);
    final detailMinutes = bestEntry.value.averageMinutes.round();

    return InsightStat(
      id: 'best_day',
      label: _l10n.insightBestDay,
      value: value,
      detail: detailMinutes > 0
          ? _l10n.insightBestDayAverage(detailMinutes, value)
          : _l10n.insightBestDayConsistent(value),
    );
  }

  InsightStat? _buildPeakTimeInsight(List<Map<String, Object?>> rows) {
    final buckets = <String, _InsightBucket>{};
    for (final row in rows) {
      final occurredAt = _parseDate(row['occurred_at']);
      if (occurredAt == null) continue;
      final window = _timeWindowLabel(occurredAt.hour);
      final bucket = buckets.putIfAbsent(window, _InsightBucket.new);
      final durationSeconds = (row['duration_seconds'] as int?)?.toInt() ?? 0;
      bucket.totalWeight += durationSeconds > 0 ? durationSeconds : 15;
      bucket.totalMinutes += (durationSeconds / 60).round();
      bucket.hitCount++;
    }
    if (buckets.isEmpty) return null;

    final bestEntry = buckets.entries.reduce((best, current) {
      if (current.value.totalWeight == best.value.totalWeight) {
        return current.value.hitCount > best.value.hitCount ? current : best;
      }
      return current.value.totalWeight > best.value.totalWeight
          ? current
          : best;
    });

    return InsightStat(
      id: 'peak_time',
      label: _l10n.insightPeakTime,
      value: bestEntry.key,
      detail: bestEntry.value.totalMinutes > 0
          ? _l10n.insightPeakTimeMinutes(bestEntry.value.totalMinutes)
          : _l10n.insightPeakTimeActions,
    );
  }

  InsightStat? _buildStrongestTopicInsight(List<_TopicAggregate> topics) {
    if (topics.isEmpty) return null;
    final strongest = topics.reduce((best, current) {
      if (current.mastery == best.mastery) {
        return current.overdueCount < best.overdueCount ? current : best;
      }
      return current.mastery > best.mastery ? current : best;
    });

    return InsightStat(
      id: 'strongest_topic',
      label: _l10n.insightStrongestTopic,
      value: strongest.title,
      detail: strongest.overdueCount == 0
          ? _l10n.insightStrongestTopicNoOverdue(strongest.mastery)
          : _l10n.insightStrongestTopicWithOverdue(
              strongest.mastery,
              strongest.overdueCount,
            ),
    );
  }

  InsightStat? _buildFocusTopicInsight(List<_TopicAggregate> topics) {
    if (topics.isEmpty) return null;

    _TopicAggregate? focus;
    int bestPressure = 0;
    for (final topic in topics) {
      final pressure = (topic.overdueCount * 18) +
          (topic.dueTodayCount * 8) +
          (topic.mastery < 65 ? (65 - topic.mastery) : 0);
      if (pressure > bestPressure) {
        bestPressure = pressure;
        focus = topic;
      }
    }

    if (focus == null || bestPressure <= 0) {
      return InsightStat(
        id: 'focus_topic',
        label: _l10n.insightFocusNext,
        value: _l10n.insightStayConsistent,
        detail: _l10n.insightNoUrgentReviewPressure,
      );
    }

    final needsFocus = focus.overdueCount > 0 || focus.mastery < 60;
    return InsightStat(
      id: 'focus_topic',
      label: _l10n.insightFocusNext,
      value: focus.title,
      detail: focus.overdueCount > 0
          ? _l10n.insightFocusOverdueBlocking(focus.overdueCount)
          : _l10n.insightFocusDueAndMastery(
              focus.dueTodayCount,
              focus.mastery,
            ),
      positive: !needsFocus,
    );
  }

  DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  int? _averageQuizScore(
    List<Map<String, Object?>> rows, {
    DateTime? start,
    DateTime? end,
  }) {
    int total = 0;
    int count = 0;
    for (final row in rows) {
      if (row['event_type']?.toString() != 'quiz_completed') continue;
      final occurredAt = _parseDate(row['occurred_at']);
      if (!_isWithinRange(occurredAt, start: start, end: end)) continue;
      final score = (row['score'] as int?)?.toInt() ?? 0;
      final questions = (row['total_questions'] as int?)?.toInt() ?? 0;
      if (questions <= 0) continue;
      total += ((score / questions) * 100).round();
      count++;
    }
    if (count == 0) return null;
    return (total / count).round();
  }

  int? _reviewRecallScore(
    List<Map<String, Object?>> events, {
    required List<Map<String, Object?>> reviews,
    DateTime? start,
    DateTime? end,
  }) {
    double total = 0;
    int count = 0;
    for (final row in events) {
      if (row['event_type']?.toString() != 'flashcard_reviewed') continue;
      final occurredAt = _parseDate(row['occurred_at']);
      if (!_isWithinRange(occurredAt, start: start, end: end)) continue;
      final rating = row['rating']?.toString();
      if (rating == null || rating.isEmpty) continue;
      total += _ratingScore(rating);
      count++;
    }

    if (count == 0 && start == null && end == null) {
      for (final row in reviews) {
        final rating = row['last_rating']?.toString();
        if (rating == null || rating.isEmpty) continue;
        total += _ratingScore(rating);
        count++;
      }
    }

    if (count == 0) return null;
    return (total / count).round().clamp(0, 100);
  }

  int _stabilityScore(List<Map<String, Object?>> rows, DateTime now) {
    if (rows.isEmpty) return 0;

    double intervalTotal = 0;
    double easeTotal = 0;
    double repetitionTotal = 0;
    int futureDueCount = 0;

    for (final row in rows) {
      intervalTotal += (row['interval_days'] as int?)?.toInt() ?? 0;
      easeTotal += (row['ease_factor'] as num?)?.toDouble() ?? 2.5;
      repetitionTotal += (row['repetitions'] as int?)?.toInt() ?? 0;
      final dueAt = _parseDate(row['due_at']);
      if (dueAt != null && dueAt.isAfter(now)) {
        futureDueCount++;
      }
    }

    final count = rows.length;
    final avgInterval = intervalTotal / count;
    final avgEase = easeTotal / count;
    final avgRepetitions = repetitionTotal / count;
    final overdueRatio = _overdueCount(rows, now) / count;
    final futureRatio = futureDueCount / count;

    final intervalScore = (avgInterval / 10).clamp(0.0, 1.0) * 34;
    final repetitionScore = (avgRepetitions / 4).clamp(0.0, 1.0) * 32;
    final easeScore = ((avgEase - 1.3) / 1.7).clamp(0.0, 1.0) * 20;
    final readinessScore = futureRatio * 14;
    final overduePenalty = overdueRatio * 18;

    return (intervalScore +
            repetitionScore +
            easeScore +
            readinessScore -
            overduePenalty)
        .round()
        .clamp(0, 100);
  }

  int _consistencyScore(List<Map<String, Object?>> rows, DateTime now) {
    if (rows.isEmpty) return 0;
    final since = _dayOnly(now).subtract(const Duration(days: 13));
    final activeDays = <String>{};
    int durationSeconds = 0;

    for (final row in rows) {
      final occurredAt = _parseDate(row['occurred_at']);
      if (!_isWithinRange(occurredAt, start: since, end: null)) continue;
      activeDays.add(_dayOnly(occurredAt!).toIso8601String());
      durationSeconds += (row['duration_seconds'] as int?)?.toInt() ?? 0;
    }
    if (activeDays.isEmpty) return 0;

    final dayScore = (activeDays.length / 7).clamp(0.0, 1.0) * 70;
    final minuteScore = ((durationSeconds / 60) / 90).clamp(0.0, 1.0) * 30;
    return (dayScore + minuteScore).round().clamp(0, 100);
  }

  int _masteryScore({
    required int? quizAverage,
    required int? recallAverage,
    required int stability,
    required int consistency,
    required int overdueCount,
    required int dueTodayCount,
  }) {
    if (quizAverage == null && recallAverage == null && stability == 0) {
      return consistency.clamp(0, 45);
    }

    final components = <_WeightedValue>[
      if (quizAverage != null)
        const _WeightedValue(weight: 0.30, valueKey: 'quiz')
            .withValue(quizAverage.toDouble()),
      if (recallAverage != null)
        const _WeightedValue(weight: 0.35, valueKey: 'recall')
            .withValue(recallAverage.toDouble()),
      if (stability > 0)
        const _WeightedValue(weight: 0.25, valueKey: 'stability')
            .withValue(stability.toDouble()),
      if (consistency > 0)
        const _WeightedValue(weight: 0.10, valueKey: 'consistency')
            .withValue(consistency.toDouble()),
    ];

    if (components.isEmpty) return 0;

    final weightedAverage = _weightedAverage(components);
    final penalty = (overdueCount * 8 + dueTodayCount * 3).clamp(0, 22);
    return (weightedAverage - penalty).round().clamp(0, 100);
  }

  int _trendDelta(
    List<Map<String, Object?>> events,
    List<Map<String, Object?>> reviews,
    DateTime now,
  ) {
    final recentStart = _dayOnly(now).subtract(const Duration(days: 6));
    final previousStart = _dayOnly(now).subtract(const Duration(days: 13));
    final previousEnd = recentStart;

    final recentScore = _windowPerformanceScore(
      events,
      reviews,
      start: recentStart,
      end: now.add(const Duration(days: 1)),
    );
    final previousScore = _windowPerformanceScore(
      events,
      reviews,
      start: previousStart,
      end: previousEnd,
    );

    if (recentScore == null && previousScore == null) return 0;
    if (recentScore != null && previousScore == null) {
      return recentScore >= 70 ? 8 : 4;
    }
    if (recentScore == null && previousScore != null) return -8;
    return (recentScore! - previousScore!).round().clamp(-30, 30);
  }

  double? _windowPerformanceScore(
    List<Map<String, Object?>> events,
    List<Map<String, Object?>> reviews, {
    required DateTime start,
    required DateTime end,
  }) {
    final quizAverage = _averageQuizScore(events, start: start, end: end);
    final recallAverage = _reviewRecallScore(
      events,
      reviews: reviews,
      start: start,
      end: end,
    );
    final activity = _activityWindowScore(events, start: start, end: end);

    final components = <_WeightedValue>[
      if (quizAverage != null)
        const _WeightedValue(weight: 0.45, valueKey: 'quiz')
            .withValue(quizAverage.toDouble()),
      if (recallAverage != null)
        const _WeightedValue(weight: 0.40, valueKey: 'recall')
            .withValue(recallAverage.toDouble()),
      if (activity > 0)
        const _WeightedValue(weight: 0.15, valueKey: 'activity')
            .withValue(activity.toDouble()),
    ];

    if (components.isEmpty) return null;
    return _weightedAverage(components);
  }

  int _activityWindowScore(
    List<Map<String, Object?>> rows, {
    required DateTime start,
    required DateTime end,
  }) {
    final activeDays = <String>{};
    int durationSeconds = 0;
    int eventsCount = 0;

    for (final row in rows) {
      final occurredAt = _parseDate(row['occurred_at']);
      if (!_isWithinRange(occurredAt, start: start, end: end)) continue;
      activeDays.add(_dayOnly(occurredAt!).toIso8601String());
      durationSeconds += (row['duration_seconds'] as int?)?.toInt() ?? 0;
      eventsCount++;
    }

    if (eventsCount == 0) return 0;
    final dayScore = (activeDays.length / 4).clamp(0.0, 1.0) * 55;
    final minuteScore = ((durationSeconds / 60) / 75).clamp(0.0, 1.0) * 30;
    final eventScore = (eventsCount / 6).clamp(0.0, 1.0) * 15;
    return (dayScore + minuteScore + eventScore).round().clamp(0, 100);
  }

  bool _isWithinRange(
    DateTime? value, {
    required DateTime? start,
    required DateTime? end,
  }) {
    if (value == null) return false;
    if (start != null && value.isBefore(start)) return false;
    if (end != null && !value.isBefore(end)) return false;
    return true;
  }

  int _overdueCount(List<Map<String, Object?>> rows, DateTime now) {
    final today = _dayOnly(now);
    int count = 0;
    for (final row in rows) {
      final dueAt = _parseDate(row['due_at']);
      if (dueAt != null && dueAt.isBefore(today)) {
        count++;
      }
    }
    return count;
  }

  int _dueTodayCount(List<Map<String, Object?>> rows, DateTime now) {
    final today = _dayOnly(now);
    final tomorrow = today.add(const Duration(days: 1));
    int count = 0;
    for (final row in rows) {
      final dueAt = _parseDate(row['due_at']);
      if (dueAt == null) continue;
      if (!dueAt.isBefore(today) && dueAt.isBefore(tomorrow)) {
        count++;
      }
    }
    return count;
  }

  double _ratingScore(String rating) {
    switch (rating) {
      case 'easy':
        return 96;
      case 'good':
        return 76;
      case 'again':
        return 20;
      default:
        return 0;
    }
  }

  double _weightedAverage(List<_WeightedValue> values) {
    double totalWeight = 0;
    double totalValue = 0;
    for (final item in values) {
      totalWeight += item.weight;
      totalValue += item.value * item.weight;
    }
    if (totalWeight <= 0) return 0;
    return totalValue / totalWeight;
  }

  String _masteryLabel(int mastery) {
    if (mastery >= 80) return _l10n.masteryLockedIn;
    if (mastery >= 65) return _l10n.masteryOnTrack;
    if (mastery >= 45) return _l10n.masteryInProgress;
    return _l10n.masteryNeedsFocus;
  }

  String _topicDetail({
    required int? quizAverage,
    required int? recallAverage,
    required int trendDelta,
    required int overdueCount,
    required int dueTodayCount,
    required int mastery,
  }) {
    if (overdueCount > 0) {
      return _l10n.topicOverdueCardsSlowingRetention(overdueCount);
    }
    if (trendDelta >= 8) {
      return _l10n.topicMomentumUp(trendDelta);
    }
    if (trendDelta <= -8) {
      return _l10n.topicMasterySlipped(trendDelta.abs());
    }
    if (dueTodayCount > 0) {
      return _l10n.topicCardsDueTodayKeepStreak(dueTodayCount);
    }
    if (quizAverage != null && recallAverage != null) {
      return _l10n.topicQuizAndRecall(quizAverage, recallAverage);
    }
    if (quizAverage != null) {
      return _l10n.topicQuizAverageRecent(quizAverage);
    }
    if (recallAverage != null) {
      return _l10n.topicRecallRateMastery(recallAverage, mastery);
    }
    return _l10n.topicNewBuildFirstReview;
  }

  String _timeWindowLabel(int hour) {
    if (hour >= 5 && hour < 12) return _l10n.timeWindowMorning;
    if (hour >= 12 && hour < 17) return _l10n.timeWindowAfternoon;
    if (hour >= 17 && hour < 22) return _l10n.timeWindowEvening;
    return _l10n.timeWindowLateNight;
  }

  String _weekdayLabel(int weekday) {
    final locale = LocaleController.instance.locale;
    final monday = DateTime.utc(2026, 1, 5);
    return DateFormat.E(AppFormatters.localeName(locale)).format(
      monday.add(Duration(days: weekday - 1)),
    );
  }
}

class _DailyAccumulator {
  int durationSeconds = 0;
  int sessions = 0;
  int notesCreated = 0;
  int quizzesCompleted = 0;
  int flashcardsReviewed = 0;
  int quizScoreTotal = 0;
  int quizScoreCount = 0;
}

class _WeightedValue {
  final String valueKey;
  final double weight;
  final double value;

  const _WeightedValue({
    required this.valueKey,
    required this.weight,
    this.value = 0,
  });

  _WeightedValue withValue(double nextValue) {
    return _WeightedValue(
      valueKey: valueKey,
      weight: weight,
      value: nextValue,
    );
  }
}

class _InsightBucket {
  int totalWeight = 0;
  int totalMinutes = 0;
  int hitCount = 0;

  double get averageWeight => hitCount == 0 ? 0 : totalWeight / hitCount;
  double get averageMinutes => hitCount == 0 ? 0 : totalMinutes / hitCount;
}

AppLocalizations get _l10n {
  return appLocalizationsForLocale(LocaleController.instance.locale);
}

class _TopicAggregate {
  final String noteId;
  final String title;
  final int mastery;
  final bool improving;
  final String masteryLabel;
  final String detail;
  final int overdueCount;
  final int dueTodayCount;
  final int trendDelta;
  final int? quizAverage;
  final int? recallAverage;
  final int rank;

  const _TopicAggregate({
    required this.noteId,
    required this.title,
    required this.mastery,
    required this.improving,
    required this.masteryLabel,
    required this.detail,
    required this.overdueCount,
    required this.dueTodayCount,
    required this.trendDelta,
    required this.quizAverage,
    required this.recallAverage,
    required this.rank,
  });

  TopicStat toTopicStat() {
    return TopicStat(
      topic: title,
      progressPercent: mastery,
      improving: improving,
      masteryLabel: masteryLabel,
      detail: detail,
    );
  }
}
