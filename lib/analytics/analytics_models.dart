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

  const TopicStat({
    required this.topic,
    required this.progressPercent,
    required this.improving,
  });
}

enum ReviewStatus { overdue, today }

enum ReviewRating { again, good, easy }

@immutable
class ReviewItem {
  final String id;
  final String title;
  final String prompt;
  final ReviewStatus status;

  const ReviewItem({
    required this.id,
    required this.title,
    required this.prompt,
    required this.status,
  });

  ReviewItem copyWith({
    String? id,
    String? title,
    String? prompt,
    ReviewStatus? status,
  }) {
    return ReviewItem(
      id: id ?? this.id,
      title: title ?? this.title,
      prompt: prompt ?? this.prompt,
      status: status ?? this.status,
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
