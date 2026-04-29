import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/application/weekly_goal_stats_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/compact_weekly_goal_stats_section.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_overview_sections.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_ui_shell.dart';

class ProgressScreenV3 extends StatefulWidget {
  final AnalyticsController? controller;

  const ProgressScreenV3({super.key, this.controller});

  @override
  State<ProgressScreenV3> createState() => _ProgressScreenV3State();
}

class _ProgressScreenV3State extends State<ProgressScreenV3> {
  ProgressSnapshot? _snapshot;
  late final WeeklyGoalStatsController _weeklyGoalStatsController;

  @override
  void initState() {
    super.initState();
    _weeklyGoalStatsController = WeeklyGoalStatsController()..initialize();
    _loadProgressSnapshot();
  }

  @override
  void dispose() {
    _weeklyGoalStatsController.dispose();
    super.dispose();
  }

  Future<void> _loadProgressSnapshot() async {
    final snapshot = await ProgressTracker.load();
    if (!mounted) return;
    setState(() => _snapshot = snapshot);
  }

  Route<void> _fadeRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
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
  }

  void _handleTabSelected(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (index == 1) {
      Navigator.of(context).pushReplacement(_fadeRoute(const LibraryScreen()));
      return;
    }
    if (index == 4) {
      Navigator.of(context).pushReplacement(_fadeRoute(const ProfileScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: progressPageBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = math.max(
              0.0,
              math.min(430.0, constraints.maxWidth - 16),
            );
            final topCardScale = math
                .min(
                  constraints.maxWidth / 430,
                  constraints.maxHeight / 860,
                )
                .clamp(0.78, 1.0)
                .toDouble();
            final outerTopPadding = (8 * topCardScale).clamp(4.0, 8.0);
            final outerBottomPadding = (16 * topCardScale).clamp(10.0, 16.0);
            final headerGap = (10 * topCardScale).clamp(6.0, 10.0);
            final streakGap = (14 * topCardScale).clamp(8.0, 14.0);
            final statsGap = (16 * topCardScale).clamp(8.0, 16.0);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                8,
                outerTopPadding,
                8,
                outerBottomPadding,
              ),
              child: SizedBox.expand(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints.tightFor(width: contentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatsHeaderCard(scale: topCardScale),
                        SizedBox(height: headerGap),
                        StreakCard(
                          snapshot: _snapshot,
                          scale: topCardScale,
                        ),
                        SizedBox(height: streakGap),
                        ThisWeekCard(
                          snapshot: _snapshot,
                          scale: topCardScale,
                        ),
                        SizedBox(height: statsGap),
                        Expanded(
                          child: CompactWeeklyGoalStatsSection(
                            controller: _weeklyGoalStatsController,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        safeBottom: math.max(mediaQuery.padding.bottom, 0),
        onPlusTap: () => showCreateSheet(context),
        onTabSelected: _handleTabSelected,
      ),
    );
  }
}
