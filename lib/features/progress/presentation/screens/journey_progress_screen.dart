import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/journey_path.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/journey_streak_hero.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/journey_topic_mastery.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/journey_week_strip.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';

part '../widgets/journey_progress_screen/journey_progress_content.dart';

class JourneyProgressScreen extends StatefulWidget {
  final AnalyticsController? controller;

  const JourneyProgressScreen({super.key, this.controller});

  @override
  State<JourneyProgressScreen> createState() => _JourneyProgressScreenState();
}

class _JourneyProgressScreenState extends State<JourneyProgressScreen> {
  late final AnalyticsController _analytics;
  late final bool _ownsAnalytics;
  final ScrollController _scrollCtrl = ScrollController();

  ProgressSnapshot? _snapshot;
  bool _loading = true;

  static const List<int> _milestones = [7, 14, 21, 30, 60, 90];

  @override
  void initState() {
    super.initState();
    _analytics = widget.controller ?? AnalyticsController();
    _ownsAnalytics = widget.controller == null;
    _analytics.addListener(_onAnalyticsUpdate);
    unawaited(_load());
  }

  @override
  void dispose() {
    _analytics.removeListener(_onAnalyticsUpdate);
    if (_ownsAnalytics) _analytics.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onAnalyticsUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final snapshot = await ProgressTracker.load();
    if (!_analytics.isLoaded && !_analytics.isLoading) {
      unawaited(_analytics.load());
    }
    if (!mounted) return;
    setState(() {
      _snapshot = snapshot;
      _loading = false;
    });
    _scrollToToday();
  }

  void _scrollToToday() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      final nodes = _buildPathNodes();
      final todayIdx = nodes.indexWhere((n) => n.isToday);
      if (todayIdx < 0) return;
      // Scroll so today sits near the top with a small top margin
      const itemH = 92.0;
      final target = (todayIdx * itemH - 80.0).clamp(0.0, double.infinity);
      _scrollCtrl.animateTo(
        target,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    });
  }

  // Path node builder

  String _dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  DateTime _dateFromKey(String k) {
    final p = k.split('-');
    return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  List<DayPathNode> _buildPathNodes() {
    final snapshot = _snapshot;
    if (snapshot == null) return [];

    final studyLog = snapshot.studyLog;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Build DailyStat lookup keyed by date string
    final statMap = {
      for (final s in _analytics.dailyStats) _dateKey(s.date): s,
    };

    // First active day in study log
    DateTime firstDay = today;
    for (final entry in studyLog.entries) {
      if (entry.value > 0) {
        final d = _dateFromKey(entry.key);
        if (d.isBefore(firstDay)) firstDay = d;
      }
    }

    int dayIdx(DateTime d) => d.difference(firstDay).inDays + 1;
    final todayIndex = dayIdx(today);

    final nextMilestone = _milestones.firstWhere(
      (m) => m > todayIndex,
      orElse: () => todayIndex + 30,
    );

    final nodes = <DayPathNode>[];

    // Future milestone (top of path)
    nodes.add(DayPathNode(
      date: firstDay.add(Duration(days: nextMilestone - 1)),
      dayIndex: nextMilestone,
      type: DayNodeType.futureMilestone,
      studyMinutes: 0,
      hasNotes: false,
      hasFlashcards: false,
      hasQuiz: false,
    ));

    // Future gap nodes
    for (int di = nextMilestone - 1; di > todayIndex; di--) {
      nodes.add(DayPathNode(
        date: firstDay.add(Duration(days: di - 1)),
        dayIndex: di,
        type: DayNodeType.future,
        studyMinutes: 0,
        hasNotes: false,
        hasFlashcards: false,
        hasQuiz: false,
      ));
    }

    // Today node
    final todayStat = statMap[_dateKey(today)];
    nodes.add(DayPathNode(
      date: today,
      dayIndex: todayIndex,
      type: DayNodeType.today,
      studyMinutes: studyLog[_dateKey(today)] ?? 0,
      hasNotes: (todayStat?.notesCreated ?? 0) > 0,
      hasFlashcards: (todayStat?.flashcardsReviewed ?? 0) > 0,
      hasQuiz: (todayStat?.quizzesCompleted ?? 0) > 0,
    ));

    // Past days (today - 1 to Day 1)
    for (int di = todayIndex - 1; di >= 1; di--) {
      final date = firstDay.add(Duration(days: di - 1));
      final key = _dateKey(date);
      final mins = studyLog[key] ?? 0;
      final stat = statMap[key];
      final isMilestone = _milestones.contains(di);

      final type = di == 1
          ? DayNodeType.start
          : (isMilestone && mins > 0)
              ? DayNodeType.milestone
              : mins > 0
                  ? DayNodeType.active
                  : DayNodeType.inactive;

      nodes.add(DayPathNode(
        date: date,
        dayIndex: di,
        type: type,
        studyMinutes: mins,
        hasNotes: (stat?.notesCreated ?? 0) > 0,
        hasFlashcards: (stat?.flashcardsReviewed ?? 0) > 0,
        hasQuiz: (stat?.quizzesCompleted ?? 0) > 0,
      ));
    }

    return nodes;
  }

  // Helpers

  int get _totalActiveDays {
    final s = _snapshot;
    if (s == null) return 0;
    return s.studyLog.values.where((v) => v > 0).length;
  }

  Route<dynamic> _fadeRoute(Widget page) => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) {
          final curved = CurvedAnimation(
            parent: anim,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      );

  void _handleBottomTabSelected(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else if (index == 1) {
      unawaited(Navigator.of(context).pushReplacement(
        _fadeRoute(const LibraryScreen()),
      ));
    } else if (index == 4) {
      unawaited(Navigator.of(context).pushReplacement(
        _fadeRoute(const ProfileScreen()),
      ));
    }
  }

  // Build

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final snapshot = _snapshot;

    return _JourneyProgressContent(
      safeBottom: mq.padding.bottom,
      snapshot: snapshot,
      loading: _loading,
      analyticsLoaded: _analytics.isLoaded,
      topics: _analytics.topics,
      totalActiveDays: _totalActiveDays,
      pathNodes: _loading ? const <DayPathNode>[] : _buildPathNodes(),
      scrollController: _scrollCtrl,
      onPlusTap: () => showCreateSheet(context),
      onTabSelected: _handleBottomTabSelected,
    );
  }
}
