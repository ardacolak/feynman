import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';
import 'package:ogrenme_ui_clone/localization/locale_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/goals_streak_screen.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  group('Streak UI', () {
    setUp(() async {
      await prepareTestPrefs(values: _progressPrefs());
      await LocaleController.instance.setLanguage('en');
    });

    testWidgets('home summary area reuses progress streak cards',
        (tester) async {
      await pumpRoute(tester, const HomeScreen());
      await advance(tester, 700);

      expect(
          find.byKey(const Key('homeProgressOverviewSection')), findsOneWidget);
      expect(find.textContaining('day streak'), findsWidgets);
      expect(find.textContaining('20'), findsWidgets);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('Keep going!'), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('home content fits on phone size without vertical scrolling',
        (tester) async {
      await pumpRoute(
        tester,
        const HomeScreen(),
        size: const Size(390, 844),
        languageCode: 'tr',
      );
      await advance(tester, 700);

      final scrollable = find.byKey(const Key('homeScrollView'));
      expect(scrollable, findsOneWidget);
      expect(
          find.byKey(const Key('homeProgressOverviewSection')), findsOneWidget);
      expect(find.byKey(const Key('backToSchoolCard')), findsOneWidget);
      expect(find.byKey(const Key('createNotesCard')), findsOneWidget);
      final scrollableState = tester.state<ScrollableState>(
        find.descendant(of: scrollable, matching: find.byType(Scrollable)),
      );
      expect(scrollableState.position.maxScrollExtent, lessThanOrEqualTo(1));
      expect(drainWidgetExceptions(tester), isEmpty);
    });

    testWidgets('goals streak screen shows hero streak layout', (tester) async {
      await pumpRoute(tester, const GoalsStreakScreen());
      await advance(tester, 700);

      expect(find.byKey(const Key('streakHeroCard')), findsOneWidget);
      expect(find.byKey(const Key('startStudySessionButton')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('badgesGrid')),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await advance(tester, 240);
      expect(find.byKey(const Key('badgesGrid')), findsOneWidget);
      expect(find.byKey(const Key('badgeTile_streak_3')), findsOneWidget);
      expect(drainWidgetExceptions(tester), isEmpty);
    });
  });
}

Map<String, Object> _progressPrefs() {
  final now = DateTime.now();
  final studyLog = <String, int>{
    _dateKey(now): 20,
    _dateKey(now.subtract(const Duration(days: 1))): 25,
    _dateKey(now.subtract(const Duration(days: 2))): 22,
    _dateKey(now.subtract(const Duration(days: 4))): 18,
  };

  return {
    'progress.dailyGoalMinutes': 20,
    'progress.weeklyGoalDays': 5,
    'progress.bestStreak': 3,
    'progress.studyLog': jsonEncode(studyLog),
  };
}

String _dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
