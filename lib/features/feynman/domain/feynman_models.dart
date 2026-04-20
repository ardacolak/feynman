import 'package:flutter/material.dart';

enum FeynmanViewState {
  empty,
  writing,
  analyzing,
  results,
  rewrite,
  completed,
  error,
}

enum FeynmanTopicDifficulty {
  starter,
  building,
  stretch,
}

extension FeynmanTopicDifficultyX on FeynmanTopicDifficulty {
  String get label {
    switch (this) {
      case FeynmanTopicDifficulty.starter:
        return 'Temel';
      case FeynmanTopicDifficulty.building:
        return 'Orta';
      case FeynmanTopicDifficulty.stretch:
        return 'İleri';
    }
  }

  Color get color {
    switch (this) {
      case FeynmanTopicDifficulty.starter:
        return const Color(0xFF62B879);
      case FeynmanTopicDifficulty.building:
        return const Color(0xFF7B78E8);
      case FeynmanTopicDifficulty.stretch:
        return const Color(0xFFEE8F63);
    }
  }
}

@immutable
class FeynmanTopic {
  final String id;
  final String title;
  final String description;
  final FeynmanTopicDifficulty difficulty;
  final Duration estimatedDuration;
  final bool sourcedFromNotes;

  const FeynmanTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedDuration,
    this.sourcedFromNotes = false,
  });

  String get estimatedDurationLabel {
    final minutes = estimatedDuration.inMinutes;
    return '$minutes dk';
  }
}

@immutable
class FeynmanGap {
  final String id;
  final String title;
  final String detail;
  final String actionLabel;
  final String rewriteHint;

  const FeynmanGap({
    required this.id,
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.rewriteHint,
  });
}

@immutable
class FeynmanAnalysis {
  final int simplicityScore;
  final int clarityScore;
  final int technicalTermCount;
  final int hardSentenceCount;
  final int missingPointCount;
  final bool hasTechnicalWarning;
  final bool hasHardSentenceWarning;
  final bool hasExample;
  final bool hasCauseEffect;
  final String coachMessage;
  final List<String> wins;
  final List<FeynmanGap> detectedGaps;

  const FeynmanAnalysis({
    required this.simplicityScore,
    required this.clarityScore,
    required this.technicalTermCount,
    required this.hardSentenceCount,
    required this.missingPointCount,
    required this.hasTechnicalWarning,
    required this.hasHardSentenceWarning,
    required this.hasExample,
    required this.hasCauseEffect,
    required this.coachMessage,
    required this.wins,
    required this.detectedGaps,
  });
}

@immutable
class FeynmanAchievement {
  final String id;
  final String title;
  final String detail;
  final IconData icon;

  const FeynmanAchievement({
    required this.id,
    required this.title,
    required this.detail,
    required this.icon,
  });
}

@immutable
class FeynmanGamificationSnapshot {
  final int streakDays;
  final int weeklyGoalProgress;
  final int weeklyGoalTarget;
  final List<FeynmanAchievement> achievements;
  final String reviewSuggestion;

  const FeynmanGamificationSnapshot({
    required this.streakDays,
    required this.weeklyGoalProgress,
    required this.weeklyGoalTarget,
    required this.achievements,
    required this.reviewSuggestion,
  });

  double get weeklyGoalRatio {
    if (weeklyGoalTarget <= 0) return 0;
    return (weeklyGoalProgress / weeklyGoalTarget).clamp(0.0, 1.0);
  }
}

@immutable
class FeynmanSessionRecord {
  final String topicId;
  final String topicTitle;
  final String userFirstExplanation;
  final List<FeynmanGap> detectedGaps;
  final int clarityScore;
  final int simplicityScore;
  final int technicalTermCount;
  final String rewrittenExplanation;
  final String finalSummary;
  final DateTime completedAt;
  final int streakImpact;
  final DateTime reviewDueDate;
  final List<String> strengths;
  final List<String> finalImprovementAreas;
  final FeynmanGamificationSnapshot gamification;

  const FeynmanSessionRecord({
    required this.topicId,
    required this.topicTitle,
    required this.userFirstExplanation,
    required this.detectedGaps,
    required this.clarityScore,
    required this.simplicityScore,
    required this.technicalTermCount,
    required this.rewrittenExplanation,
    required this.finalSummary,
    required this.completedAt,
    required this.streakImpact,
    required this.reviewDueDate,
    required this.strengths,
    required this.finalImprovementAreas,
    required this.gamification,
  });
}
