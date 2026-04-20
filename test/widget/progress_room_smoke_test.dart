import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';

import '../support/test_utils.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  @override
  Future<List<DailyStat>> getDailyStats({int days = 28}) async =>
      const <DailyStat>[];

  @override
  Future<Map<String, num>> getKpis() async => const <String, num>{
        'streakDays': 4,
        'studyTimeWeek': 180,
        'notesCreated': 6,
        'avgQuizScore': 88,
      };

  @override
  Future<List<InsightStat>> getInsights() async => const <InsightStat>[];

  @override
  Future<List<TopicStat>> getTopTopics() async => const <TopicStat>[
        TopicStat(
          topic: 'Biology',
          progressPercent: 72,
          improving: true,
          masteryLabel: 'On track',
          detail: 'Quiz accuracy is improving.',
        ),
      ];

  @override
  Future<List<ReviewItem>> getTodayReview() async => const <ReviewItem>[
        ReviewItem(
          id: 'r1',
          title: 'Cell theory',
          prompt: 'Explain cell theory',
          status: ReviewStatus.today,
        ),
      ];
}

class _FakeReviewQueueService extends ReviewQueueService {
  @override
  Future<List<ReviewItem>> getTodayReview({int limit = 20}) async =>
      const <ReviewItem>[
        ReviewItem(
          id: 'r1',
          title: 'Cell theory',
          prompt: 'Explain cell theory',
          status: ReviewStatus.today,
        ),
      ];

  @override
  Future<void> rateReview(String flashcardId, ReviewRating rating,
      {int durationSeconds = 45}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('progress screen shows living study room content',
      (tester) async {
    await prepareTestPrefs();
    final controller = AnalyticsController(
      repository: _FakeAnalyticsRepository(),
      reviewQueueService: _FakeReviewQueueService(),
    );
    addTearDown(controller.dispose);

    await pumpRoute(tester, ProgressScreen(controller: controller));
    await advance(tester, 1200);

    expect(find.text('Progress'), findsWidgets);
    expect(find.textContaining('room', findRichText: true), findsWidgets);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
