enum StatsPeriod {
  daily,
  weekly,
  monthly,
  yearly,
}

extension StatsPeriodLabel on StatsPeriod {
  String get label {
    switch (this) {
      case StatsPeriod.daily:
        return 'Günlük';
      case StatsPeriod.weekly:
        return 'Haftalık';
      case StatsPeriod.monthly:
        return 'Aylık';
      case StatsPeriod.yearly:
        return 'Yıllık';
    }
  }
}

class DailyGoalProgress {
  final DateTime date;
  final int goalMinutes;
  final int completedMinutes;

  const DailyGoalProgress({
    required this.date,
    required this.goalMinutes,
    required this.completedMinutes,
  });

  double get progress {
    if (goalMinutes <= 0) return 0;
    return (completedMinutes / goalMinutes).clamp(0.0, 1.0);
  }

  bool get isCompleted => goalMinutes > 0 && completedMinutes >= goalMinutes;

  bool get hasRecordedMinutes => completedMinutes > 0;
}

class WeeklyGoalProgress {
  final int year;
  final int weekNumber;
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final List<DailyGoalProgress> days;

  const WeeklyGoalProgress({
    required this.year,
    required this.weekNumber,
    required this.weekStartDate,
    required this.weekEndDate,
    required this.days,
  });

  int get totalGoalMinutes => days.fold(
        0,
        (sum, day) => sum + day.goalMinutes,
      );

  int get totalCompletedMinutes => days.fold(
        0,
        (sum, day) => sum + day.completedMinutes,
      );

  double get weeklyProgress {
    if (totalGoalMinutes <= 0) return 0;
    return (totalCompletedMinutes / totalGoalMinutes).clamp(0.0, 1.0);
  }

  bool get hasAnyRecordedMinutes => days.any((day) => day.completedMinutes > 0);

  bool get hasAnyGoal => days.any((day) => day.goalMinutes > 0);

  factory WeeklyGoalProgress.empty(WeekReference week) {
    return WeeklyGoalProgress(
      year: week.year,
      weekNumber: week.weekNumber,
      weekStartDate: week.weekStartDate,
      weekEndDate: week.weekEndDate,
      days: List<DailyGoalProgress>.generate(
        7,
        (index) => DailyGoalProgress(
          date: week.weekStartDate.add(Duration(days: index)),
          goalMinutes: 0,
          completedMinutes: 0,
        ),
      ),
    );
  }
}

class WeekReference {
  final int year;
  final int weekNumber;
  final DateTime weekStartDate;
  final DateTime weekEndDate;

  const WeekReference({
    required this.year,
    required this.weekNumber,
    required this.weekStartDate,
    required this.weekEndDate,
  });

  factory WeekReference.fromDate(DateTime date) {
    final normalizedDate = _dateOnly(date);
    final thursday = normalizedDate.add(
      Duration(days: DateTime.thursday - normalizedDate.weekday),
    );
    final isoYear = thursday.year;
    final weekStartDate = _startOfIsoWeek(normalizedDate);
    final firstWeekStart = startOfIsoWeek(isoYear, 1);
    final weekNumber = weekStartDate.difference(firstWeekStart).inDays ~/ 7 + 1;
    return WeekReference(
      year: isoYear,
      weekNumber: weekNumber,
      weekStartDate: weekStartDate,
      weekEndDate: weekStartDate.add(const Duration(days: 6)),
    );
  }

  factory WeekReference.fromYearWeek({
    required int year,
    required int weekNumber,
  }) {
    final weekStartDate = startOfIsoWeek(year, weekNumber);
    return WeekReference(
      year: year,
      weekNumber: weekNumber,
      weekStartDate: weekStartDate,
      weekEndDate: weekStartDate.add(const Duration(days: 6)),
    );
  }

  String get repositoryKey => '$year-W${weekNumber.toString().padLeft(2, '0')}';

  WeekReference previous() {
    return WeekReference.fromDate(
      weekStartDate.subtract(const Duration(days: 7)),
    );
  }

  WeekReference next() {
    return WeekReference.fromDate(
      weekStartDate.add(const Duration(days: 7)),
    );
  }

  static DateTime startOfIsoWeek(int year, int weekNumber) {
    final januaryFourth = DateTime(year, 1, 4);
    final weekOneStart = _startOfIsoWeek(januaryFourth);
    return weekOneStart.add(Duration(days: (weekNumber - 1) * 7));
  }
}

DateTime _dateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

DateTime _startOfIsoWeek(DateTime date) {
  final normalizedDate = _dateOnly(date);
  return normalizedDate.subtract(
    Duration(days: normalizedDate.weekday - DateTime.monday),
  );
}
