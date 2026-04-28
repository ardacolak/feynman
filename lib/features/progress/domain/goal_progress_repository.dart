import 'package:ogrenme_ui_clone/features/progress/domain/goal_progress_models.dart';

abstract class GoalProgressRepository {
  Future<WeeklyGoalProgress> getWeeklyProgress({
    required String userId,
    required int year,
    required int weekNumber,
  });
}
