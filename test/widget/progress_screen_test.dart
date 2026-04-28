import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen_v3.dart';

import '../support/test_utils.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  @override
  Future<List<DailyStat>> getDailyStats({int days = 28}) async {
    final now = DateTime.now();
    return List<DailyStat>.generate(
      days,
      (index) => DailyStat(
        date: now.subtract(Duration(days: days - index - 1)),
        studyMinutes: 20 + index,
        sessions: 1,
        notesCreated: index.isEven ? 1 : 0,
        quizzesCompleted: index.isOdd ? 1 : 0,
        flashcardsReviewed: 2 + index,
        avgQuizScore: 80,
      ),
    );
  }

  @override
  Future<Map<String, num>> getKpis() async => const <String, num>{
        'streakDays': 4,
        'studyTimeWeek': 180,
        'notesCreated': 6,
        'avgQuizScore': 88,
      };

  @override
  Future<List<InsightStat>> getInsights() async => const <InsightStat>[
        InsightStat(id: 'best_day', label: 'Best day', value: 'Mon'),
      ];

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
  Future<List<ReviewItem>> getTodayReview({int limit = 20}) async =>
      const <ReviewItem>[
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
  Future<List<ReviewItem>> getTodayReview({int limit = 20}) async {
    return const <ReviewItem>[
      ReviewItem(
        id: 'r1',
        title: 'Cell theory',
        prompt: 'Explain cell theory',
        status: ReviewStatus.today,
      ),
    ];
  }

  @override
  Future<void> rateReview(
    String flashcardId,
    ReviewRating rating, {
    int durationSeconds = 45,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Progress screen', () {
    setUp(() async {
      await prepareTestPrefs();
    });

    testWidgets('uses the V3 progress screen', (tester) async {
      final controller = _buildController();
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.byType(ProgressScreenV3), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text('Istatistikler'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Library'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('loads ProgressTracker streak data in the V3 summary', (
      tester,
    ) async {
      await ProgressTracker.addStudyMinutes(25, source: 'test');
      final controller = _buildController();
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.text('1'), findsAtLeastNWidgets(1));
      expect(find.text('day streak'), findsOneWidget);
      expect(find.text('Bu hafta 25 dakika tamamladin'), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('does not render removed living room controls by default', (
      tester,
    ) async {
      final controller = _buildController();
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.text('Preview room states'), findsNothing);
      expect(find.byKey(const Key('studyRoomUnlockTitle')), findsNothing);
      expect(find.byKey(const Key('unlockCardDay1')), findsNothing);
      expect(find.byKey(const Key('unlockCardDay14')), findsNothing);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('fits on phone height without page scrolling', (tester) async {
      final controller = _buildController();
      addTearDown(controller.dispose);

      await pumpRoute(
        tester,
        ProgressScreen(controller: controller),
        size: const Size(390, 844),
      );
      await advance(tester, 800);

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}

AnalyticsController _buildController() {
  return AnalyticsController(
    repository: _FakeAnalyticsRepository(),
    reviewQueueService: _FakeReviewQueueService(),
  );
}
