import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

enum ProgressRoomTaskState {
  idle,
  inProgress,
  dueReview,
  weakPoints,
}

enum ProgressRoomMood {
  none,
  streakActive,
  masteredRecently,
  comeback,
}

enum ProgressRoomZone {
  mascot,
  desk,
  lamp,
  whiteboard,
  reviewTray,
  bookshelf,
  wall,
}

enum ProgressCollectionKind {
  book,
  frame,
  object,
}

class ProgressRoomHotspot {
  final ProgressRoomZone zone;
  final String label;
  final bool isPrimary;

  const ProgressRoomHotspot({
    required this.zone,
    required this.label,
    required this.isPrimary,
  });
}

class ProgressRoomStat {
  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final Color accent;

  const ProgressRoomStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    required this.accent,
  });
}

class ProgressRoomCollectionItem {
  final ProgressCollectionKind kind;
  final String title;
  final String subtitle;
  final String locationLabel;
  final IconData icon;
  final Color accent;
  final bool isNewlyUnlocked;

  const ProgressRoomCollectionItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.locationLabel,
    required this.icon,
    required this.accent,
    this.isNewlyUnlocked = false,
  });
}

class ProgressRoomModel {
  final String headerTitle;
  final String headerSubtitle;
  final String momentumSummary;
  final String stateMessage;
  final String? supportingMessage;
  final String primaryCta;
  final String? secondaryCta;
  final String helperPrompt;
  final ProgressRoomTaskState taskState;
  final ProgressRoomMood mood;
  final List<ProgressRoomHotspot> hotspots;
  final int streakDays;
  final int explainedTopicsCount;
  final int weakPointsFixedCount;
  final int masteredTopicsCount;
  final int dueReviewCount;
  final int urgentWeakPointCount;
  final int inactiveDayCount;
  final ReviewItem? firstReviewItem;
  final TopicStat? focusTopic;
  final List<TopicStat> masteredTopics;
  final List<ProgressRoomCollectionItem> collectionItems;

  const ProgressRoomModel({
    required this.headerTitle,
    required this.headerSubtitle,
    required this.momentumSummary,
    required this.stateMessage,
    required this.supportingMessage,
    required this.primaryCta,
    required this.secondaryCta,
    required this.helperPrompt,
    required this.taskState,
    required this.mood,
    required this.hotspots,
    required this.streakDays,
    required this.explainedTopicsCount,
    required this.weakPointsFixedCount,
    required this.masteredTopicsCount,
    required this.dueReviewCount,
    required this.urgentWeakPointCount,
    required this.inactiveDayCount,
    required this.firstReviewItem,
    required this.focusTopic,
    required this.masteredTopics,
    required this.collectionItems,
  });

  ProgressRoomHotspot? hotspotFor(ProgressRoomZone zone) {
    for (final hotspot in hotspots) {
      if (hotspot.zone == zone) return hotspot;
    }
    return null;
  }
}
