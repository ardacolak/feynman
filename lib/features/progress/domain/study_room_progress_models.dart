import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';

enum StudyRoomUnlockType {
  roomShell,
  mascot,
  window,
  blankWhiteboard,
  basicLamp,
  basicCabinetFrame,
  desk,
  reviewTray,
  smallPlant,
  bookshelfContent,
  framedCertificate,
  wallShelf,
  lampUpgrade,
  warmerLighting,
  trophy,
  miniMascotCollectible,
}

enum MeaningfulLearningAction {
  teachBackExplanationSubmitted,
  dueReviewCompleted,
  weakPointFixed,
  learningSessionCompleted,
}

enum StudyRoomLiveState {
  idle,
  inProgress,
  dueReview,
  weakPoints,
  masteredRecently,
  comeback,
}

enum StudyRoomZone {
  mascot,
  desk,
  reviewTray,
  whiteboard,
  bookshelf,
  wallTrophyArea,
}

@immutable
class StudyRoomProgressSnapshot {
  final Map<String, List<MeaningfulLearningAction>> actionLog;
  final Set<String> acknowledgedMasteredTopicIds;
  final int currentStreakDays;
  final int bestStreakDays;
  final int totalMeaningfulDays;
  final DateTime? lastMeaningfulActionAt;

  const StudyRoomProgressSnapshot._({
    required this.actionLog,
    required this.acknowledgedMasteredTopicIds,
    required this.currentStreakDays,
    required this.bestStreakDays,
    required this.totalMeaningfulDays,
    required this.lastMeaningfulActionAt,
  });

  factory StudyRoomProgressSnapshot.empty() {
    return const StudyRoomProgressSnapshot._(
      actionLog: <String, List<MeaningfulLearningAction>>{},
      acknowledgedMasteredTopicIds: <String>{},
      currentStreakDays: 0,
      bestStreakDays: 0,
      totalMeaningfulDays: 0,
      lastMeaningfulActionAt: null,
    );
  }

  factory StudyRoomProgressSnapshot.fromActionLog({
    required Map<String, List<MeaningfulLearningAction>> actionLog,
    Set<String> acknowledgedMasteredTopicIds = const <String>{},
  }) {
    final normalizedLog =
        SplayTreeMap<String, List<MeaningfulLearningAction>>();
    for (final entry in actionLog.entries) {
      if (!StudyRoomDateCodec.isValidKey(entry.key)) continue;
      final unique = entry.value.toSet().toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      if (unique.isEmpty) continue;
      normalizedLog[entry.key] = List<MeaningfulLearningAction>.unmodifiable(
        unique,
      );
    }

    final dayKeys = normalizedLog.keys.toList(growable: false);
    final lastMeaningfulActionAt =
        dayKeys.isEmpty ? null : StudyRoomDateCodec.fromKey(dayKeys.last);

    return StudyRoomProgressSnapshot._(
      actionLog: Map<String, List<MeaningfulLearningAction>>.unmodifiable(
        normalizedLog,
      ),
      acknowledgedMasteredTopicIds:
          Set<String>.unmodifiable(acknowledgedMasteredTopicIds),
      currentStreakDays: _calculateCurrentStreak(dayKeys),
      bestStreakDays: _calculateBestStreak(dayKeys),
      totalMeaningfulDays: dayKeys.length,
      lastMeaningfulActionAt: lastMeaningfulActionAt,
    );
  }

  bool get hasMeaningfulActionToday =>
      actionLog.containsKey(StudyRoomDateCodec.keyFor(DateTime.now()));

  int get inactiveDays {
    final lastAction = lastMeaningfulActionAt;
    if (lastAction == null) return 0;
    return DateUtils.dateOnly(DateTime.now())
        .difference(DateUtils.dateOnly(lastAction))
        .inDays;
  }

  bool isMasteryAcknowledged(String topicId) {
    return acknowledgedMasteredTopicIds.contains(topicId);
  }

  static int _calculateCurrentStreak(List<String> dayKeys) {
    if (dayKeys.isEmpty) return 0;
    final available = dayKeys.toSet();
    var cursor = DateUtils.dateOnly(DateTime.now());
    final todayKey = StudyRoomDateCodec.keyFor(cursor);
    if (!available.contains(todayKey)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!available.contains(StudyRoomDateCodec.keyFor(cursor))) {
        return 0;
      }
    }

    var streak = 0;
    while (available.contains(StudyRoomDateCodec.keyFor(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int _calculateBestStreak(List<String> dayKeys) {
    if (dayKeys.isEmpty) return 0;
    final dates =
        dayKeys.map(StudyRoomDateCodec.fromKey).toList(growable: false)..sort();
    var best = 1;
    var run = 1;
    for (var index = 1; index < dates.length; index++) {
      final diff = dates[index].difference(dates[index - 1]).inDays;
      if (diff == 1) {
        run++;
      } else if (diff > 1) {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }
}

@immutable
class StudyRoomUnlockItem {
  final StudyRoomUnlockType primaryType;
  final List<StudyRoomUnlockType> unlocks;
  final StudyRoomZone relatedZone;
  final int dayRequired;
  final String title;
  final String subtitle;
  final String assetPath;
  final bool isUnlocked;
  final bool isNextTarget;

  const StudyRoomUnlockItem({
    required this.primaryType,
    required this.unlocks,
    required this.relatedZone,
    required this.dayRequired,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    this.isUnlocked = false,
    this.isNextTarget = false,
  });

  StudyRoomUnlockItem copyWith({
    bool? isUnlocked,
    bool? isNextTarget,
  }) {
    return StudyRoomUnlockItem(
      primaryType: primaryType,
      unlocks: unlocks,
      relatedZone: relatedZone,
      dayRequired: dayRequired,
      title: title,
      subtitle: subtitle,
      assetPath: assetPath,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isNextTarget: isNextTarget ?? this.isNextTarget,
    );
  }
}

@immutable
class StudyRoomResolvedState {
  final StudyRoomProgressSnapshot snapshot;
  final StudyRoomLiveState liveState;
  final Set<StudyRoomUnlockType> unlockedTypes;
  final List<StudyRoomUnlockItem> unlockItems;
  final List<TopicStat> weakTopics;
  final List<TopicStat> masteredTopics;
  final List<TopicStat> recentMasteredTopics;
  final List<ReviewItem> reviewItems;
  final bool hasActiveLearningSession;
  final int weakPointsFixedCount;

  const StudyRoomResolvedState({
    required this.snapshot,
    required this.liveState,
    required this.unlockedTypes,
    required this.unlockItems,
    required this.weakTopics,
    required this.masteredTopics,
    required this.recentMasteredTopics,
    required this.reviewItems,
    required this.hasActiveLearningSession,
    required this.weakPointsFixedCount,
  });

  int get currentStreakDays => snapshot.currentStreakDays;
  int get bestStreakDays => snapshot.bestStreakDays;
  int get dueReviewCount => reviewItems.length;
  int get weakPointCount => weakTopics.length;

  bool hasUnlock(StudyRoomUnlockType type) => unlockedTypes.contains(type);

  bool get showDesk => hasUnlock(StudyRoomUnlockType.desk);
  bool get showReviewTray => hasUnlock(StudyRoomUnlockType.reviewTray);
  bool get showPlant => hasUnlock(StudyRoomUnlockType.smallPlant);
  bool get showBookshelfContent =>
      hasUnlock(StudyRoomUnlockType.bookshelfContent);
  bool get showCertificate => hasUnlock(StudyRoomUnlockType.framedCertificate);
  bool get showWallShelf => hasUnlock(StudyRoomUnlockType.wallShelf);
  bool get showLampUpgrade => hasUnlock(StudyRoomUnlockType.lampUpgrade);
  bool get showWarmLighting => hasUnlock(StudyRoomUnlockType.warmerLighting);
  bool get showTrophy => hasUnlock(StudyRoomUnlockType.trophy);
  bool get showMiniMascot =>
      hasUnlock(StudyRoomUnlockType.miniMascotCollectible);

  bool get showDeskNotebook =>
      showDesk && liveState == StudyRoomLiveState.inProgress;
  bool get showReviewBadge => showReviewTray && dueReviewCount > 0;
  bool get showWhiteboardMarkers =>
      liveState == StudyRoomLiveState.weakPoints && weakPointCount > 0;
  bool get showRewardMarker =>
      liveState == StudyRoomLiveState.masteredRecently &&
      recentMasteredTopics.isNotEmpty;
  bool get showComebackGlow => liveState == StudyRoomLiveState.comeback;

  TopicStat? get primaryWeakTopic =>
      weakTopics.isEmpty ? null : weakTopics.first;
  TopicStat? get primaryMasteredTopic =>
      recentMasteredTopics.isEmpty ? null : recentMasteredTopics.first;
  ReviewItem? get firstReviewItem =>
      reviewItems.isEmpty ? null : reviewItems.first;

  StudyRoomUnlockItem? get nextLockedItem {
    for (final item in unlockItems) {
      if (!item.isUnlocked) return item;
    }
    return null;
  }
}

@immutable
class StudyRoomDemoExample {
  final String id;
  final String label;
  final StudyRoomProgressSnapshot snapshot;
  final List<TopicStat> topics;
  final List<ReviewItem> reviewItems;
  final bool hasActiveLearningSession;

  const StudyRoomDemoExample({
    required this.id,
    required this.label,
    required this.snapshot,
    required this.topics,
    required this.reviewItems,
    required this.hasActiveLearningSession,
  });
}

class StudyRoomDemoExamples {
  const StudyRoomDemoExamples._();

  static StudyRoomDemoExample day0() {
    return StudyRoomDemoExample(
      id: 'day0',
      label: 'Day 0',
      snapshot: StudyRoomProgressSnapshot.empty(),
      topics: const <TopicStat>[],
      reviewItems: const <ReviewItem>[],
      hasActiveLearningSession: false,
    );
  }

  static StudyRoomDemoExample day1() {
    return StudyRoomDemoExample(
      id: 'day1',
      label: 'Day 1',
      snapshot: _snapshotForConsecutiveDays(
        1,
        action: MeaningfulLearningAction.learningSessionCompleted,
      ),
      topics: const <TopicStat>[
        TopicStat(
          topic: 'Energy',
          progressPercent: 64,
          improving: true,
          masteryLabel: 'In progress',
        ),
      ],
      reviewItems: const <ReviewItem>[],
      hasActiveLearningSession: true,
    );
  }

  static StudyRoomDemoExample day3() {
    return StudyRoomDemoExample(
      id: 'day3',
      label: 'Day 3',
      snapshot: _snapshotForConsecutiveDays(
        3,
        action: MeaningfulLearningAction.dueReviewCompleted,
      ),
      topics: const <TopicStat>[
        TopicStat(
          topic: 'Photosynthesis',
          progressPercent: 58,
          improving: false,
          masteryLabel: 'Needs review',
        ),
      ],
      reviewItems: const <ReviewItem>[
        ReviewItem(
          id: 'review-1',
          title: 'Cell respiration',
          prompt: 'Explain ATP production',
          status: ReviewStatus.today,
        ),
        ReviewItem(
          id: 'review-2',
          title: 'Mitosis',
          prompt: 'List the mitosis phases',
          status: ReviewStatus.today,
        ),
      ],
      hasActiveLearningSession: false,
    );
  }

  static StudyRoomDemoExample day5() {
    return StudyRoomDemoExample(
      id: 'day5',
      label: 'Day 5',
      snapshot: _snapshotForConsecutiveDays(
        5,
        action: MeaningfulLearningAction.weakPointFixed,
      ),
      topics: const <TopicStat>[
        TopicStat(
          topic: 'Derivatives',
          progressPercent: 52,
          improving: false,
          masteryLabel: 'Needs clarity',
        ),
        TopicStat(
          topic: 'Functions',
          progressPercent: 74,
          improving: true,
          masteryLabel: 'In progress',
        ),
      ],
      reviewItems: const <ReviewItem>[],
      hasActiveLearningSession: false,
    );
  }

  static StudyRoomDemoExample day14() {
    final snapshot = _snapshotForConsecutiveDays(
      14,
      action: MeaningfulLearningAction.teachBackExplanationSubmitted,
    );
    return StudyRoomDemoExample(
      id: 'day14',
      label: 'Day 14',
      snapshot: StudyRoomProgressSnapshot.fromActionLog(
        actionLog: snapshot.actionLog,
        acknowledgedMasteredTopicIds: const <String>{'Cells'},
      ),
      topics: const <TopicStat>[
        TopicStat(
          topic: 'Cells',
          progressPercent: 88,
          improving: true,
          masteryLabel: 'Mastered',
        ),
        TopicStat(
          topic: 'Genetics',
          progressPercent: 92,
          improving: true,
          masteryLabel: 'Mastered',
        ),
      ],
      reviewItems: const <ReviewItem>[],
      hasActiveLearningSession: false,
    );
  }

  static List<StudyRoomDemoExample> all() {
    return <StudyRoomDemoExample>[
      day0(),
      day1(),
      day3(),
      day5(),
      day14(),
    ];
  }

  static StudyRoomProgressSnapshot _snapshotForConsecutiveDays(
    int days, {
    required MeaningfulLearningAction action,
  }) {
    final log = <String, List<MeaningfulLearningAction>>{};
    final today = DateUtils.dateOnly(DateTime.now());
    for (var offset = 0; offset < days; offset++) {
      final date = today.subtract(Duration(days: offset));
      log[StudyRoomDateCodec.keyFor(date)] = <MeaningfulLearningAction>[action];
    }
    return StudyRoomProgressSnapshot.fromActionLog(actionLog: log);
  }
}

class StudyRoomDateCodec {
  const StudyRoomDateCodec._();

  static String keyFor(DateTime date) {
    final day = DateUtils.dateOnly(date);
    final y = day.year.toString().padLeft(4, '0');
    final m = day.month.toString().padLeft(2, '0');
    final d = day.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static bool isValidKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return false;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return false;
    final parsed = DateTime(year, month, day);
    return parsed.year == year && parsed.month == month && parsed.day == day;
  }

  static DateTime fromKey(String key) {
    final parts = key.split('-');
    return DateUtils.dateOnly(
      DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      ),
    );
  }
}
