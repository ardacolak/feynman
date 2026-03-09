import 'package:flutter/foundation.dart';

@immutable
class DailyStat {
  final DateTime date;
  final int studyMinutes;
  final int sessions;
  final int notesCreated;
  final int quizzesCompleted;
  final int flashcardsReviewed;
  final int avgQuizScore;

  const DailyStat({
    required this.date,
    required this.studyMinutes,
    required this.sessions,
    required this.notesCreated,
    required this.quizzesCompleted,
    required this.flashcardsReviewed,
    required this.avgQuizScore,
  });
}

@immutable
class TopicStat {
  final String topic;
  final int progressPercent;
  final bool improving;
  final String masteryLabel;
  final String detail;

  const TopicStat({
    required this.topic,
    required this.progressPercent,
    required this.improving,
    this.masteryLabel = 'Needs focus',
    this.detail = '',
  });
}

@immutable
class InsightStat {
  final String id;
  final String label;
  final String value;
  final String detail;
  final bool positive;

  const InsightStat({
    required this.id,
    required this.label,
    required this.value,
    this.detail = '',
    this.positive = true,
  });
}

enum ReviewStatus { overdue, today }

enum ReviewRating { again, good, easy }

@immutable
class ReviewSessionOutcome {
  final ReviewRating rating;
  final int durationSeconds;

  const ReviewSessionOutcome({
    required this.rating,
    required this.durationSeconds,
  });
}

@immutable
class ReviewItem {
  final String id;
  final String title;
  final String prompt;
  final String answer;
  final String sourceLabel;
  final ReviewStatus status;
  final DateTime? dueAt;

  const ReviewItem({
    required this.id,
    required this.title,
    required this.prompt,
    this.answer = '',
    this.sourceLabel = '',
    required this.status,
    this.dueAt,
  });

  ReviewItem copyWith({
    String? id,
    String? title,
    String? prompt,
    String? answer,
    String? sourceLabel,
    ReviewStatus? status,
    DateTime? dueAt,
  }) {
    return ReviewItem(
      id: id ?? this.id,
      title: title ?? this.title,
      prompt: prompt ?? this.prompt,
      answer: answer ?? this.answer,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      status: status ?? this.status,
      dueAt: dueAt ?? this.dueAt,
    );
  }
}

@immutable
class KPIStat {
  final String id;
  final String label;
  final num value;

  const KPIStat({
    required this.id,
    required this.label,
    required this.value,
  });
}
