import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/analytics/sqlite_analytics_repository.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';

enum ProgressMetric { time, notes, quizzes, flashcards }

class AnalyticsController extends ChangeNotifier {
  final AnalyticsRepository repository;
  final ReviewQueueService reviewQueueService;

  AnalyticsController({
    AnalyticsRepository? repository,
    ReviewQueueService? reviewQueueService,
  })  : repository = repository ?? SqliteAnalyticsRepository(),
        reviewQueueService = reviewQueueService ?? ReviewQueueService.instance;

  bool _loading = false;
  bool _loaded = false;

  List<DailyStat> _dailyStats = const [];
  List<TopicStat> _topics = const [];
  List<ReviewItem> _reviewItems = const [];
  List<InsightStat> _insights = const [];
  Map<String, num> _kpis = const {};

  bool get isLoading => _loading;
  bool get isLoaded => _loaded;

  List<DailyStat> get dailyStats => _dailyStats;
  List<TopicStat> get topics => _topics;
  List<ReviewItem> get reviewItems => _reviewItems;
  List<InsightStat> get insights => _insights;
  Map<String, num> get kpis => _kpis;

  Future<void> load() async {
    if (_loading) return;

    _loading = true;
    notifyListeners();

    await _refreshAnalytics();

    _loading = false;
    _loaded = true;
    notifyListeners();
  }

  Future<void> _refreshAnalytics() async {
    final results = await Future.wait<dynamic>([
      repository.getDailyStats(days: 28),
      repository.getTopTopics(),
      reviewQueueService.getTodayReview(),
      repository.getKpis(),
      repository.getInsights(),
    ]);

    _dailyStats = results[0] as List<DailyStat>;
    _topics = results[1] as List<TopicStat>;
    _reviewItems = results[2] as List<ReviewItem>;
    _kpis = results[3] as Map<String, num>;
    _insights = results[4] as List<InsightStat>;
  }

  List<DailyStat> lastDays(int days) {
    if (_dailyStats.isEmpty) return const [];
    final normalized = days.clamp(1, _dailyStats.length);
    return _dailyStats.sublist(_dailyStats.length - normalized);
  }

  List<double> metricSeries(ProgressMetric metric, {int days = 7}) {
    final stats = lastDays(days);
    return stats.map((day) => _metricValue(day, metric).toDouble()).toList();
  }

  int metricTotal(ProgressMetric metric, {int days = 7}) {
    final stats = lastDays(days);
    return stats.fold<int>(0, (sum, day) => sum + _metricValue(day, metric));
  }

  int _metricValue(DailyStat stat, ProgressMetric metric) {
    switch (metric) {
      case ProgressMetric.time:
        return stat.studyMinutes;
      case ProgressMetric.notes:
        return stat.notesCreated;
      case ProgressMetric.quizzes:
        return stat.quizzesCompleted;
      case ProgressMetric.flashcards:
        return stat.flashcardsReviewed;
    }
  }

  List<double> heatmapIntensity({int days = 28}) {
    final stats = lastDays(days);
    if (stats.isEmpty) return const [];

    final maxValue = stats
        .map((day) => day.studyMinutes)
        .reduce((value, element) => value > element ? value : element)
        .toDouble();

    if (maxValue <= 0) {
      return List<double>.filled(stats.length, 0);
    }

    return stats.map((day) {
      final value = (day.studyMinutes / maxValue).clamp(0.0, 1.0);
      return value.toDouble();
    }).toList();
  }

  Future<void> completeReview(
    String id,
    ReviewRating rating, {
    int durationSeconds = 45,
  }) async {
    await reviewQueueService.rateReview(
      id,
      rating,
      durationSeconds: durationSeconds,
    );
    await _refreshAnalytics();
    notifyListeners();
  }
}
