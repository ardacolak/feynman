import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

abstract class AnalyticsRepository {
  Future<List<DailyStat>> getDailyStats({int days = 28});

  Future<List<TopicStat>> getTopTopics();

  Future<List<InsightStat>> getInsights();

  Future<List<ReviewItem>> getTodayReview();

  Future<Map<String, num>> getKpis();
}
