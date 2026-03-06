import 'package:flutter/material.dart';

enum BadgeMetric {
  bestStreak,
  weeklyGoalHit,
  dailyGoalHit,
}

class BadgeDefinition {
  final String id;
  final String title;
  final String ruleLabel;
  final IconData icon;
  final Color color;
  final int target;
  final BadgeMetric metric;

  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.ruleLabel,
    required this.icon,
    required this.color,
    required this.target,
    required this.metric,
  });
}

class BadgeProgress {
  final BadgeDefinition definition;
  final bool unlocked;
  final int currentValue;

  const BadgeProgress({
    required this.definition,
    required this.unlocked,
    required this.currentValue,
  });

  int get remaining {
    final left = definition.target - currentValue;
    return left < 0 ? 0 : left;
  }

  String get unlockHint {
    if (unlocked) return 'Unlocked';
    switch (definition.metric) {
      case BadgeMetric.bestStreak:
        return '$remaining day to unlock';
      case BadgeMetric.weeklyGoalHit:
        return '$remaining week to unlock';
      case BadgeMetric.dailyGoalHit:
        return '$remaining day to unlock';
    }
  }
}

const List<BadgeDefinition> kBadgeDefinitions = [
  BadgeDefinition(
    id: 'streak_3',
    title: '3-Day Flame',
    ruleLabel: 'Reach a 3 day streak',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF9152),
    target: 3,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'streak_7',
    title: '7-Day Flame',
    ruleLabel: 'Reach a 7 day streak',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF7B4A),
    target: 7,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'streak_14',
    title: '14-Day Flame',
    ruleLabel: 'Reach a 14 day streak',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF6759),
    target: 14,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'streak_30',
    title: '30-Day Flame',
    ruleLabel: 'Reach a 30 day streak',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFFF5C6C),
    target: 30,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'streak_60',
    title: '60-Day Flame',
    ruleLabel: 'Reach a 60 day streak',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFEE4F88),
    target: 60,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'streak_100',
    title: '100-Day Flame',
    ruleLabel: 'Reach a 100 day streak',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFC84CC7),
    target: 100,
    metric: BadgeMetric.bestStreak,
  ),
  BadgeDefinition(
    id: 'weekly_1',
    title: 'Weekly Winner',
    ruleLabel: 'Hit your weekly goal once',
    icon: Icons.calendar_month_rounded,
    color: Color(0xFF45AA82),
    target: 1,
    metric: BadgeMetric.weeklyGoalHit,
  ),
  BadgeDefinition(
    id: 'weekly_4',
    title: 'Month Momentum',
    ruleLabel: 'Hit your weekly goal for 4 weeks',
    icon: Icons.event_available_rounded,
    color: Color(0xFF329F77),
    target: 4,
    metric: BadgeMetric.weeklyGoalHit,
  ),
  BadgeDefinition(
    id: 'daily_7',
    title: 'Daily 7',
    ruleLabel: 'Hit daily goal 7 times',
    icon: Icons.task_alt_rounded,
    color: Color(0xFF4D8BEB),
    target: 7,
    metric: BadgeMetric.dailyGoalHit,
  ),
  BadgeDefinition(
    id: 'daily_30',
    title: 'Daily 30',
    ruleLabel: 'Hit daily goal 30 times',
    icon: Icons.verified_rounded,
    color: Color(0xFF3A74D2),
    target: 30,
    metric: BadgeMetric.dailyGoalHit,
  ),
];

int _metricValue({
  required BadgeMetric metric,
  required int bestStreak,
  required int weeklyGoalHitCount,
  required int dailyGoalHitCount,
}) {
  switch (metric) {
    case BadgeMetric.bestStreak:
      return bestStreak;
    case BadgeMetric.weeklyGoalHit:
      return weeklyGoalHitCount;
    case BadgeMetric.dailyGoalHit:
      return dailyGoalHitCount;
  }
}

Set<String> computeUnlockedBadgeIds({
  required int bestStreak,
  required int weeklyGoalHitCount,
  required int dailyGoalHitCount,
  required Set<String> persistedUnlockedIds,
}) {
  final unlocked = <String>{...persistedUnlockedIds};

  for (final badge in kBadgeDefinitions) {
    final value = _metricValue(
      metric: badge.metric,
      bestStreak: bestStreak,
      weeklyGoalHitCount: weeklyGoalHitCount,
      dailyGoalHitCount: dailyGoalHitCount,
    );
    if (value >= badge.target) {
      unlocked.add(badge.id);
    }
  }

  return unlocked;
}

List<BadgeProgress> buildBadgeProgress({
  required int bestStreak,
  required int weeklyGoalHitCount,
  required int dailyGoalHitCount,
  required Set<String> unlockedIds,
}) {
  return kBadgeDefinitions
      .map(
        (badge) => BadgeProgress(
          definition: badge,
          unlocked: unlockedIds.contains(badge.id),
          currentValue: _metricValue(
            metric: badge.metric,
            bestStreak: bestStreak,
            weeklyGoalHitCount: weeklyGoalHitCount,
            dailyGoalHitCount: dailyGoalHitCount,
          ),
        ),
      )
      .toList();
}
