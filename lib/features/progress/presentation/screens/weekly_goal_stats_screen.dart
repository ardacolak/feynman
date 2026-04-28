import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/progress/application/weekly_goal_stats_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/progress_ui_shell.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/widgets/weekly_goal_stats_widgets.dart';

class WeeklyGoalStatsScreen extends StatefulWidget {
  const WeeklyGoalStatsScreen({super.key});

  @override
  State<WeeklyGoalStatsScreen> createState() => _WeeklyGoalStatsScreenState();
}

class _WeeklyGoalStatsScreenState extends State<WeeklyGoalStatsScreen> {
  late final WeeklyGoalStatsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WeeklyGoalStatsController()..initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: progressPageBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: WeeklyGoalStatsSection(
                controller: _controller,
                showPeriodSelector: true,
                showWeekNavigator: true,
                showComponentSheet: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
