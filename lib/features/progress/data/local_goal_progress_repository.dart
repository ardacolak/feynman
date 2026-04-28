import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_repository.dart';

class LocalGoalProgressRepository implements GoalProgressRepository {
  LocalGoalProgressRepository({
    Future<ProgressSnapshot> Function()? loadSnapshot,
  }) : _loadSnapshot = loadSnapshot ?? ProgressTracker.load;

  final Future<ProgressSnapshot> Function() _loadSnapshot;

  @override
  Future<WeeklyGoalProgress> getWeeklyProgress({
    required String userId,
    required int year,
    required int weekNumber,
  }) async {
    final snapshot = await _loadSnapshot();
    final week = WeekReference.fromYearWeek(
      year: year,
      weekNumber: weekNumber,
    );

    final days = List<DailyGoalProgress>.generate(7, (index) {
      final date = week.weekStartDate.add(Duration(days: index));
      final completedMinutes = snapshot.studyLog[_dateKey(date)] ?? 0;
      return DailyGoalProgress(
        date: date,
        goalMinutes: snapshot.dailyGoalMinutes,
        completedMinutes: completedMinutes,
      );
    });

    return WeeklyGoalProgress(
      year: week.year,
      weekNumber: week.weekNumber,
      weekStartDate: week.weekStartDate,
      weekEndDate: week.weekEndDate,
      days: days,
    );
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
