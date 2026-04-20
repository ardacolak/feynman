import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/application/review_queue_service.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/living_study_room_progress_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/data/study_room_progress_store.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/study_room_scene.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/study_room_unlock_panel.dart';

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
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('renders the living study room scene and unlock grid', (
      tester,
    ) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.byType(StudyRoomScene), findsOneWidget);
      expect(find.byType(StudyRoomUnlockPanel), findsOneWidget);
      expect(find.byType(StudyRoomUnlockCard), findsNWidgets(6));
      expect(find.byType(ThemedBottomDockNav), findsOneWidget);
      expect(find.byKey(const Key('studyRoomUnlockTitle')), findsOneWidget);
      expect(find.byKey(const Key('unlockCardDay1')), findsOneWidget);
      expect(find.byKey(const Key('unlockCardDay14')), findsOneWidget);
    });

    testWidgets('shows the loaded streak in the top-left pill', (tester) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      final today = DateTime.now();
      for (var offset = 0; offset < 4; offset++) {
        await StudyRoomProgressStore.recordMeaningfulAction(
          MeaningfulLearningAction.learningSessionCompleted,
          occurredAt: today.subtract(Duration(days: offset)),
        );
      }

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.byKey(const Key('progressStreakPill')), findsOneWidget);
      expect(find.text('Streak: Day 4'), findsOneWidget);
    });

    testWidgets('does not show preview room state controls by default',
        (tester) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.text('Preview room states'), findsNothing);
      expect(find.text('Info'), findsNothing);
      expect(find.text('Live'), findsNothing);
      expect(find.text('Day 0'), findsNothing);
      expect(find.text('Day 3'), findsNothing);
      expect(find.text('Day 5'), findsNothing);
      expect(find.byKey(const Key('unlockCardDay14')), findsOneWidget);
    });

    testWidgets('day 0 room hides right-side future furniture', (tester) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(
        tester,
        LivingStudyRoomProgressScreen(
          controller: controller,
          debugExample: StudyRoomDemoExamples.day0(),
        ),
      );
      await advance(tester, 800);

      expect(find.byKey(const Key('roomBookshelfObject')), findsNothing);
      expect(find.byKey(const Key('roomLampObject')), findsNothing);
      expect(find.text('Streak: Day 0'), findsOneWidget);
    });

    testWidgets('locked unlock cards explain the required day', (tester) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      await tester.tap(find.byKey(const Key('unlockCardDay1')));
      await advance(tester, 300);

      expect(find.text('Unlocks at Day 1'), findsOneWidget);
      expect(find.textContaining('Only meaningful actions advance this system'),
          findsOneWidget);
    });

    testWidgets(
        'fits the scene and unlock panel above the bottom nav on mobile', (
      tester,
    ) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(
        tester,
        ProgressScreen(controller: controller),
        size: const Size(390, 844),
      );
      await advance(tester, 800);

      final sceneRect = tester.getRect(find.byType(StudyRoomScene));
      final panelRect = tester.getRect(find.byType(StudyRoomUnlockPanel));
      final navRect = tester.getRect(find.byType(ThemedBottomDockNav));

      expect(sceneRect.top, lessThan(panelRect.top));
      expect(panelRect.bottom, lessThanOrEqualTo(navRect.top));
    });
  });
}
