import 'dart:math' as math;

import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';

class DummyAnalyticsRepository implements AnalyticsRepository {
  const DummyAnalyticsRepository();

  DateTime _dayOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  int _seedFor(DateTime date) {
    final day = _dayOnly(date);
    return day.year * 10000 + day.month * 100 + day.day + 77;
  }

  @override
  Future<List<DailyStat>> getDailyStats({int days = 28}) async {
    final today = _dayOnly(DateTime.now());
    final normalizedDays = days.clamp(7, 120);

    final list = <DailyStat>[];
    for (int i = normalizedDays - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final rng = math.Random(_seedFor(date));

      final isLightDay = rng.nextDouble() < 0.22;
      final studyMinutes = isLightDay ? 0 : 12 + rng.nextInt(88);
      final sessions = studyMinutes == 0 ? 0 : 1 + rng.nextInt(3);
      final notesCreated = studyMinutes == 0 ? 0 : rng.nextInt(4);
      final quizzesCompleted = studyMinutes == 0 ? 0 : rng.nextInt(3);
      final flashcardsReviewed = studyMinutes == 0 ? 0 : 6 + rng.nextInt(30);
      final avgQuizScore = quizzesCompleted == 0 ? 0 : 58 + rng.nextInt(42);

      list.add(
        DailyStat(
          date: date,
          studyMinutes: studyMinutes,
          sessions: sessions,
          notesCreated: notesCreated,
          quizzesCompleted: quizzesCompleted,
          flashcardsReviewed: flashcardsReviewed,
          avgQuizScore: avgQuizScore,
        ),
      );
    }

    return list;
  }

  @override
  Future<List<TopicStat>> getTopTopics() async {
    return const [
      TopicStat(
          topic: 'Feynman Technique', progressPercent: 82, improving: true),
      TopicStat(topic: 'Cell Biology', progressPercent: 67, improving: true),
      TopicStat(
          topic: 'Probability Basics', progressPercent: 54, improving: false),
      TopicStat(topic: 'World History', progressPercent: 46, improving: false),
      TopicStat(topic: 'Algebra Review', progressPercent: 73, improving: true),
    ];
  }

  @override
  Future<List<ReviewItem>> getTodayReview() async {
    return const [
      ReviewItem(
        id: 'review_1',
        title: 'Photosynthesis Basics',
        prompt: 'What are the two stages of photosynthesis?',
        status: ReviewStatus.overdue,
      ),
      ReviewItem(
        id: 'review_2',
        title: 'Newton Laws',
        prompt: 'State Newton\'s second law and one practical example.',
        status: ReviewStatus.today,
      ),
      ReviewItem(
        id: 'review_3',
        title: 'Spanish Vocabulary',
        prompt: 'Translate: "I am learning every day"',
        status: ReviewStatus.today,
      ),
    ];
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

    final avgQuizScore =
        quizScoreCount == 0 ? 0 : (quizScoreTotal / quizScoreCount).round();

    int streak = 0;
    for (int i = last7.length - 1; i >= 0; i--) {
      if (last7[i].studyMinutes >= 20) {
        streak++;
      } else {
        break;
      }
    }

    return {
      'streakDays': streak,
      'studyTimeWeek': studyTimeWeek,
      'notesCreated': notesCreated,
      'avgQuizScore': avgQuizScore,
    };
  }
}
