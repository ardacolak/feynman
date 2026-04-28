import 'package:ogrenme_ui_clone/app/app_illustrations.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';

class StudyRoomResolver {
  const StudyRoomResolver._();

  static const Set<StudyRoomUnlockType> _baseUnlocks = <StudyRoomUnlockType>{
    StudyRoomUnlockType.roomShell,
    StudyRoomUnlockType.mascot,
    StudyRoomUnlockType.window,
    StudyRoomUnlockType.blankWhiteboard,
    StudyRoomUnlockType.basicLamp,
    StudyRoomUnlockType.basicCabinetFrame,
  };

  static const List<StudyRoomUnlockItem> v1UnlockSchedule =
      <StudyRoomUnlockItem>[
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.desk,
      unlocks: <StudyRoomUnlockType>[StudyRoomUnlockType.desk],
      relatedZone: StudyRoomZone.desk,
      dayRequired: 1,
      title: 'Desk',
      subtitle: 'Your first study surface appears at Day 1.',
      assetPath: ProgressIllustrations.day1Unlock,
    ),
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.reviewTray,
      unlocks: <StudyRoomUnlockType>[
        StudyRoomUnlockType.reviewTray,
        StudyRoomUnlockType.smallPlant,
      ],
      relatedZone: StudyRoomZone.reviewTray,
      dayRequired: 3,
      title: 'Review Tray + Plant',
      subtitle: 'Day 3 adds review handling and a small bit of life.',
      assetPath: ProgressIllustrations.day3Unlock,
    ),
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.bookshelfContent,
      unlocks: <StudyRoomUnlockType>[
        StudyRoomUnlockType.bookshelfContent,
        StudyRoomUnlockType.framedCertificate,
      ],
      relatedZone: StudyRoomZone.bookshelf,
      dayRequired: 5,
      title: 'Bookshelf Content',
      subtitle: 'Day 5 starts filling the cabinet with proof of progress.',
      assetPath: ProgressIllustrations.day5Unlock,
    ),
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.wallShelf,
      unlocks: <StudyRoomUnlockType>[StudyRoomUnlockType.wallShelf],
      relatedZone: StudyRoomZone.wallTrophyArea,
      dayRequired: 7,
      title: 'Wall Shelf',
      subtitle: 'Day 7 opens a display shelf on the wall.',
      assetPath: ProgressIllustrations.day7Unlock,
    ),
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.lampUpgrade,
      unlocks: <StudyRoomUnlockType>[
        StudyRoomUnlockType.lampUpgrade,
        StudyRoomUnlockType.warmerLighting,
      ],
      relatedZone: StudyRoomZone.wallTrophyArea,
      dayRequired: 10,
      title: 'Lamp Upgrade',
      subtitle: 'Day 10 warms the room and upgrades the lamp.',
      assetPath: ProgressIllustrations.day10Unlock,
    ),
    StudyRoomUnlockItem(
      primaryType: StudyRoomUnlockType.trophy,
      unlocks: <StudyRoomUnlockType>[
        StudyRoomUnlockType.trophy,
        StudyRoomUnlockType.miniMascotCollectible,
      ],
      relatedZone: StudyRoomZone.wallTrophyArea,
      dayRequired: 14,
      title: 'Trophy + Mini Mascot',
      subtitle: 'Day 14 turns the wall shelf into a celebration display.',
      assetPath: ProgressIllustrations.day14Unlock,
    ),
  ];

  static StudyRoomResolvedState resolve({
    required StudyRoomProgressSnapshot snapshot,
    required List<TopicStat> topics,
    required List<ReviewItem> reviewItems,
    required bool hasActiveLearningSession,
  }) {
    final weakTopics = topics
        .where((topic) => topic.progressPercent < 60)
        .toList(growable: false);
    final masteredTopics = topics
        .where((topic) => topic.progressPercent >= 80)
        .toList(growable: false);
    final recentMasteredTopics = masteredTopics
        .where((topic) => !snapshot.isMasteryAcknowledged(topic.topic))
        .toList(growable: false);
    final weakPointsFixedCount = topics
        .where((topic) => topic.improving && topic.progressPercent >= 60)
        .length;

    final unlockedTypes = <StudyRoomUnlockType>{
      ..._baseUnlocks,
      for (final item in v1UnlockSchedule)
        if (snapshot.bestStreakDays >= item.dayRequired) ...item.unlocks,
    };

    final nextLockedDay = _nextLockedDay(snapshot.bestStreakDays);
    final unlockItems = v1UnlockSchedule.map((item) {
      final isUnlocked =
          item.unlocks.every((unlock) => unlockedTypes.contains(unlock));
      return item.copyWith(
        isUnlocked: isUnlocked,
        isNextTarget: !isUnlocked && item.dayRequired == nextLockedDay,
      );
    }).toList(growable: false);

    return StudyRoomResolvedState(
      snapshot: snapshot,
      liveState: _resolveLiveState(
        snapshot: snapshot,
        reviewItems: reviewItems,
        weakTopics: weakTopics,
        recentMasteredTopics: recentMasteredTopics,
        hasActiveLearningSession: hasActiveLearningSession,
      ),
      unlockedTypes: Set<StudyRoomUnlockType>.unmodifiable(unlockedTypes),
      unlockItems: unlockItems,
      weakTopics: weakTopics,
      masteredTopics: masteredTopics,
      recentMasteredTopics: recentMasteredTopics,
      reviewItems: reviewItems,
      hasActiveLearningSession: hasActiveLearningSession,
      weakPointsFixedCount: weakPointsFixedCount,
    );
  }

  static StudyRoomLiveState _resolveLiveState({
    required StudyRoomProgressSnapshot snapshot,
    required List<ReviewItem> reviewItems,
    required List<TopicStat> weakTopics,
    required List<TopicStat> recentMasteredTopics,
    required bool hasActiveLearningSession,
  }) {
    if (hasActiveLearningSession) {
      return StudyRoomLiveState.inProgress;
    }
    if (recentMasteredTopics.isNotEmpty) {
      return StudyRoomLiveState.masteredRecently;
    }
    if (reviewItems.isNotEmpty) {
      return StudyRoomLiveState.dueReview;
    }
    if (weakTopics.isNotEmpty) {
      return StudyRoomLiveState.weakPoints;
    }
    if (snapshot.totalMeaningfulDays > 0 &&
        snapshot.inactiveDays >= 3 &&
        !snapshot.hasMeaningfulActionToday) {
      return StudyRoomLiveState.comeback;
    }
    return StudyRoomLiveState.idle;
  }

  static int? _nextLockedDay(int bestStreakDays) {
    for (final item in v1UnlockSchedule) {
      if (bestStreakDays < item.dayRequired) {
        return item.dayRequired;
      }
    }
    return null;
  }
}
