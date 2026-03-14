import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_repository.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/progress/review_queue_service.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/widgets/kpi_card.dart';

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

    testWidgets('renders only KPI and line chart sections', (tester) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await pumpRoute(tester, ProgressScreen(controller: controller));
      await advance(tester, 800);

      expect(find.byKey(const Key('progressKpiRow')), findsOneWidget);
      expect(find.byKey(const Key('progressLineChart')), findsOneWidget);
      expect(find.byKey(const Key('progressTitleHeading')), findsOneWidget);
      expect(find.text('Last 7 days'), findsOneWidget);
      expect(find.text('Time'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Quizzes'), findsOneWidget);
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('4 days'), findsOneWidget);
      expect(find.text('180 min'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.byKey(const Key('progressTopics')), findsNothing);
      expect(find.byKey(const Key('progressTodayReview')), findsNothing);
      expect(find.byKey(const Key('progressHeatmap')), findsNothing);
      expect(find.text('Insights'), findsNothing);
    });

    testWidgets('keeps Turkish progress labels within the visible layout', (
      tester,
    ) async {
      final controller = AnalyticsController(
        repository: _FakeAnalyticsRepository(),
        reviewQueueService: _FakeReviewQueueService(),
      );
      addTearDown(controller.dispose);

      await LocaleController.instance.setLanguage('tr');
      await pumpRoute(
        tester,
        ProgressScreen(controller: controller),
        languageCode: 'tr',
      );
      await advance(tester, 800);

      final studyCardRect = tester.getRect(find.byType(ProgressKpiCard).at(1));
      final notesCardRect = tester.getRect(find.byType(ProgressKpiCard).at(2));
      final studyLabelRect = tester.getRect(find.text('Çalışma Süresi'));
      final notesLabelRect = tester.getRect(find.text('Oluşturulan Not'));
      final flashcardsRect = tester.getRect(find.text('Bilgi Kartları'));

      expect(studyLabelRect.bottom, lessThan(studyCardRect.bottom - 6));
      expect(notesLabelRect.bottom, lessThan(notesCardRect.bottom - 6));
      expect(flashcardsRect.right, lessThanOrEqualTo(408));
    });

    testWidgets('fits above the bottom navigation without vertical scrolling', (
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
        languageCode: 'tr',
      );
      await advance(tester, 800);

      final chartCardRect = tester.getRect(
        find.byKey(const Key('progressLineChartCard')),
      );
      final navRect = tester.getRect(find.byType(ThemedBottomDockNav));

      expect(chartCardRect.bottom, lessThanOrEqualTo(navRect.top));
    });
  });
}
