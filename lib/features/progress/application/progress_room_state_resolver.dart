import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/progress_room_model.dart';

class ProgressRoomStateResolver {
  const ProgressRoomStateResolver._();

  static ProgressRoomModel resolve({
    required Locale locale,
    required ProgressSnapshot snapshot,
    required List<TopicStat> topics,
    required List<ReviewItem> reviewItems,
    required bool hasFocusSession,
    required Set<String> seenMasteredTopicIds,
  }) {
    final copy = _ProgressRoomCopy(locale);
    final masteredTopics = topics
        .where((topic) => topic.progressPercent >= 80)
        .toList(growable: false);
    final unseenMasteredTopics = masteredTopics
        .where((topic) => !seenMasteredTopicIds.contains(topic.topic))
        .toList(growable: false);
    final urgentWeakTopics = topics
        .where((topic) => topic.progressPercent < 60)
        .toList(growable: false);
    final activeTopics = topics
        .where((topic) =>
            topic.progressPercent >= 60 && topic.progressPercent < 80)
        .toList(growable: false);
    final dueReviewCount = reviewItems.length;
    final streakDays = snapshot.currentStreak;
    final inactiveDayCount = _inactiveDayCount(snapshot);
    final weakPointsFixedCount = topics
        .where((topic) => topic.improving && topic.progressPercent >= 60)
        .length;
    final explainedTopicsCount =
        topics.where((topic) => topic.progressPercent > 0).length;

    final taskState = _taskState(
      dueReviewCount: dueReviewCount,
      weakPointCount: urgentWeakTopics.length,
      hasFocusSession: hasFocusSession,
      activeTopics: activeTopics,
    );

    final mood = _moodState(
      snapshot: snapshot,
      inactiveDayCount: inactiveDayCount,
      unseenMasteredTopics: unseenMasteredTopics,
    );

    final focusTopic = _focusTopic(
      taskState: taskState,
      urgentWeakTopics: urgentWeakTopics,
      activeTopics: activeTopics,
      masteredTopics: unseenMasteredTopics.isNotEmpty
          ? unseenMasteredTopics
          : masteredTopics,
    );

    final hotspots = _buildHotspots(
      copy: copy,
      taskState: taskState,
      mood: mood,
      dueReviewCount: dueReviewCount,
      streakDays: streakDays,
      weakPointCount: urgentWeakTopics.length,
      hasUnseenMastery: unseenMasteredTopics.isNotEmpty,
    );

    final stateMessage = copy.stateMessage(
      taskState: taskState,
      dueReviewCount: dueReviewCount,
      weakPointCount: urgentWeakTopics.length,
    );
    final supportingMessage = copy.supportingMessage(
      taskState: taskState,
      mood: mood,
      focusTopic: focusTopic,
      dueReviewCount: dueReviewCount,
      streakDays: streakDays,
      inactiveDayCount: inactiveDayCount,
      unseenMasteredTopics: unseenMasteredTopics,
    );

    return ProgressRoomModel(
      headerTitle: copy.headerTitle,
      headerSubtitle: copy.headerSubtitle,
      momentumSummary: copy.momentumSummary(
        streakDays: streakDays,
        dueReviewCount: dueReviewCount,
        mood: mood,
      ),
      stateMessage: stateMessage,
      supportingMessage: supportingMessage,
      primaryCta: copy.primaryCta(taskState),
      secondaryCta: copy.secondaryCta(
        taskState: taskState,
        mood: mood,
        hasMasteredTopics: masteredTopics.isNotEmpty,
      ),
      helperPrompt: copy.helperPrompt(
        taskState: taskState,
        mood: mood,
        focusTopic: focusTopic,
        dueReviewCount: dueReviewCount,
      ),
      taskState: taskState,
      mood: mood,
      hotspots: hotspots,
      streakDays: streakDays,
      explainedTopicsCount: explainedTopicsCount,
      weakPointsFixedCount: weakPointsFixedCount,
      masteredTopicsCount: masteredTopics.length,
      dueReviewCount: dueReviewCount,
      urgentWeakPointCount: urgentWeakTopics.length,
      inactiveDayCount: inactiveDayCount,
      firstReviewItem: reviewItems.isEmpty ? null : reviewItems.first,
      focusTopic: focusTopic,
      masteredTopics: masteredTopics,
      collectionItems: _buildCollectionItems(
        copy: copy,
        masteredTopics: masteredTopics,
        unseenMasteredTopics: unseenMasteredTopics,
        streakDays: streakDays,
        explainedTopicsCount: explainedTopicsCount,
        weakPointsFixedCount: weakPointsFixedCount,
      ),
    );
  }

  static ProgressRoomTaskState _taskState({
    required int dueReviewCount,
    required int weakPointCount,
    required bool hasFocusSession,
    required List<TopicStat> activeTopics,
  }) {
    if (dueReviewCount > 0) return ProgressRoomTaskState.dueReview;
    if (weakPointCount > 0) return ProgressRoomTaskState.weakPoints;
    if (hasFocusSession || activeTopics.isNotEmpty) {
      return ProgressRoomTaskState.inProgress;
    }
    return ProgressRoomTaskState.idle;
  }

  static ProgressRoomMood _moodState({
    required ProgressSnapshot snapshot,
    required int inactiveDayCount,
    required List<TopicStat> unseenMasteredTopics,
  }) {
    if (unseenMasteredTopics.isNotEmpty) {
      return ProgressRoomMood.masteredRecently;
    }
    if (inactiveDayCount >= 3 && !snapshot.hasTodayActivity) {
      return ProgressRoomMood.comeback;
    }
    if (snapshot.currentStreak > 0 && snapshot.hasTodayActivity) {
      return ProgressRoomMood.streakActive;
    }
    return ProgressRoomMood.none;
  }

  static TopicStat? _focusTopic({
    required ProgressRoomTaskState taskState,
    required List<TopicStat> urgentWeakTopics,
    required List<TopicStat> activeTopics,
    required List<TopicStat> masteredTopics,
  }) {
    switch (taskState) {
      case ProgressRoomTaskState.weakPoints:
        return urgentWeakTopics.isEmpty ? null : urgentWeakTopics.first;
      case ProgressRoomTaskState.inProgress:
        return activeTopics.isEmpty ? null : activeTopics.first;
      case ProgressRoomTaskState.idle:
      case ProgressRoomTaskState.dueReview:
        if (masteredTopics.isNotEmpty) return masteredTopics.first;
        if (activeTopics.isNotEmpty) return activeTopics.first;
        return urgentWeakTopics.isEmpty ? null : urgentWeakTopics.first;
    }
  }

  static List<ProgressRoomHotspot> _buildHotspots({
    required _ProgressRoomCopy copy,
    required ProgressRoomTaskState taskState,
    required ProgressRoomMood mood,
    required int dueReviewCount,
    required int streakDays,
    required int weakPointCount,
    required bool hasUnseenMastery,
  }) {
    final hotspots = <ProgressRoomHotspot>[];

    void add(ProgressRoomZone zone, String label, {required bool primary}) {
      if (hotspots.any((hotspot) => hotspot.zone == zone)) return;
      if (hotspots.length >= 3) return;
      hotspots.add(
          ProgressRoomHotspot(zone: zone, label: label, isPrimary: primary));
    }

    switch (taskState) {
      case ProgressRoomTaskState.dueReview:
        add(
          ProgressRoomZone.reviewTray,
          copy.reviewHotspot(dueReviewCount),
          primary: true,
        );
        add(ProgressRoomZone.lamp, copy.lampHotspot(streakDays),
            primary: false);
        break;
      case ProgressRoomTaskState.weakPoints:
        add(
          ProgressRoomZone.whiteboard,
          copy.weakHotspot(weakPointCount),
          primary: true,
        );
        add(ProgressRoomZone.desk, copy.fixHotspot, primary: false);
        break;
      case ProgressRoomTaskState.inProgress:
        add(ProgressRoomZone.desk, copy.continueHotspot, primary: true);
        add(ProgressRoomZone.whiteboard, copy.boardHotspot, primary: false);
        break;
      case ProgressRoomTaskState.idle:
        add(ProgressRoomZone.desk, copy.explainHotspot, primary: true);
        add(ProgressRoomZone.mascot, copy.guideHotspot, primary: false);
        add(ProgressRoomZone.lamp, copy.lampHotspot(streakDays),
            primary: false);
        break;
    }

    if (mood == ProgressRoomMood.masteredRecently && hasUnseenMastery) {
      if (hotspots.length == 3) {
        hotspots.removeLast();
      }
      add(ProgressRoomZone.bookshelf, copy.masteryHotspot, primary: false);
    } else if (mood == ProgressRoomMood.comeback) {
      if (!hotspots.any((hotspot) => hotspot.zone == ProgressRoomZone.mascot)) {
        if (hotspots.length == 3) {
          hotspots.removeLast();
        }
        add(ProgressRoomZone.mascot, copy.comebackHotspot, primary: false);
      }
    } else if (mood == ProgressRoomMood.streakActive &&
        !hotspots.any((hotspot) => hotspot.zone == ProgressRoomZone.lamp)) {
      if (hotspots.length < 3) {
        add(ProgressRoomZone.lamp, copy.lampHotspot(streakDays),
            primary: false);
      }
    }

    if (mood == ProgressRoomMood.streakActive &&
        !hotspots.any((hotspot) => hotspot.zone == ProgressRoomZone.wall)) {
      if (hotspots.length < 3) {
        add(ProgressRoomZone.wall, copy.streakHotspot, primary: false);
      } else {
        final mascotIndex = hotspots.indexWhere(
          (hotspot) =>
              !hotspot.isPrimary && hotspot.zone == ProgressRoomZone.mascot,
        );
        if (mascotIndex != -1) {
          hotspots.removeAt(mascotIndex);
          add(ProgressRoomZone.wall, copy.streakHotspot, primary: false);
        }
      }
    }

    return hotspots;
  }

  static List<ProgressRoomCollectionItem> _buildCollectionItems({
    required _ProgressRoomCopy copy,
    required List<TopicStat> masteredTopics,
    required List<TopicStat> unseenMasteredTopics,
    required int streakDays,
    required int explainedTopicsCount,
    required int weakPointsFixedCount,
  }) {
    final items = <ProgressRoomCollectionItem>[
      for (final topic in masteredTopics.take(2))
        ProgressRoomCollectionItem(
          kind: ProgressCollectionKind.book,
          title: topic.topic,
          subtitle: copy.collectionBookSubtitle,
          locationLabel: copy.collectionBookshelfLabel,
          icon: Icons.menu_book_rounded,
          accent: const Color(0xFF5E7CE2),
          isNewlyUnlocked:
              unseenMasteredTopics.any((unseen) => unseen.topic == topic.topic),
        ),
    ];

    if (streakDays > 0) {
      items.add(
        ProgressRoomCollectionItem(
          kind: ProgressCollectionKind.frame,
          title: copy.collectionFrameTitle(streakDays),
          subtitle: copy.collectionFrameSubtitle,
          locationLabel: copy.collectionWallLabel,
          icon: Icons.auto_stories_rounded,
          accent: const Color(0xFFCF8B2E),
        ),
      );
    }

    if (weakPointsFixedCount > 0) {
      items.add(
        ProgressRoomCollectionItem(
          kind: ProgressCollectionKind.object,
          title: copy.collectionObjectClarifyTitle,
          subtitle: copy.collectionObjectClarifySubtitle,
          locationLabel: copy.collectionDeskLabel,
          icon: Icons.edit_note_rounded,
          accent: const Color(0xFFB96A51),
        ),
      );
    } else if (explainedTopicsCount > 0) {
      items.add(
        ProgressRoomCollectionItem(
          kind: ProgressCollectionKind.object,
          title: copy.collectionObjectExplainTitle,
          subtitle: copy.collectionObjectExplainSubtitle,
          locationLabel: copy.collectionDeskLabel,
          icon: Icons.lightbulb_outline_rounded,
          accent: const Color(0xFFB88B29),
        ),
      );
    }

    return items.take(4).toList(growable: false);
  }

  static int _inactiveDayCount(ProgressSnapshot snapshot) {
    int inactive = 0;
    final now = DateTime.now();
    for (var offset = 0; offset < 30; offset++) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: offset));
      final key = _dateKey(day);
      final minutes = snapshot.studyLog[key] ?? 0;
      if (minutes > 0) break;
      inactive++;
    }
    return inactive;
  }

  static String _dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _ProgressRoomCopy {
  final bool _tr;

  _ProgressRoomCopy(Locale locale)
      : _tr = locale.languageCode.toLowerCase() == 'tr';

  String get headerTitle => _tr ? 'Canli Calisma Odan' : 'Your Study Room';
  String get headerSubtitle => _tr
      ? 'Anlamli ogrenme, bu odayi adim adim degistirir.'
      : 'Meaningful learning changes this room over time.';
  String get guideHotspot => _tr ? 'Rehber' : 'Guide';
  String get explainHotspot => _tr ? 'Acikla' : 'Explain';
  String get continueHotspot => _tr ? 'Devam et' : 'Continue';
  String get boardHotspot => _tr ? 'Tahta' : 'Board';
  String get fixHotspot => _tr ? 'Netlestir' : 'Clarify';
  String get masteryHotspot => _tr ? 'Yeni kitap' : 'New book';
  String get comebackHotspot => _tr ? 'Yeniden basla' : 'Start again';
  String get streakHotspot => _tr ? 'Ritim izi' : 'Routine mark';
  String get collectionBookSubtitle => _tr ? 'Ustalik rafi' : 'Shelf archive';
  String get collectionBookshelfLabel => _tr ? 'Kitaplik' : 'Bookshelf';
  String get collectionWallLabel => _tr ? 'Duvar' : 'Wall';
  String get collectionDeskLabel => _tr ? 'Masa' : 'Desk';
  String get collectionFrameSubtitle => _tr ? 'Duvar izi' : 'Wall milestone';
  String get collectionObjectClarifyTitle =>
      _tr ? 'Duzenleme klipsleri' : 'Revision clips';
  String get collectionObjectClarifySubtitle => _tr
      ? 'Netlestirilen fikirler icin masada kaldilar.'
      : 'They stayed on the desk after clarification work.';
  String get collectionObjectExplainTitle =>
      _tr ? 'Ilk not ayiraci' : 'First note tab';
  String get collectionObjectExplainSubtitle => _tr
      ? 'Anlattigin ilk konu, masada kucuk bir iz birakti.'
      : 'Your first explained topic left a small mark on the desk.';

  String reviewHotspot(int count) => _tr ? '$count tekrar' : '$count due';
  String weakHotspot(int count) =>
      _tr ? '$count acik nokta' : '$count open ideas';
  String lampHotspot(int streakDays) => _tr
      ? (streakDays > 0 ? '$streakDays gun ritim' : 'Ritim')
      : (streakDays > 0 ? '$streakDays day flow' : 'Momentum');

  String collectionFrameTitle(int streakDays) =>
      _tr ? '$streakDays gunluk ritim' : '$streakDays-day rhythm';

  String momentumSummary({
    required int streakDays,
    required int dueReviewCount,
    required ProgressRoomMood mood,
  }) {
    if (dueReviewCount > 0) {
      return _tr
          ? '$dueReviewCount tekrar bekliyor'
          : '$dueReviewCount reviews waiting';
    }
    if (mood == ProgressRoomMood.comeback) {
      return _tr ? 'Oda seni tekrar bekliyor' : 'The room is ready again';
    }
    if (streakDays > 0) {
      return _tr ? '$streakDays gunluk akis' : '$streakDays-day flow';
    }
    return _tr ? 'Bugun yeni bir iz birak' : 'Leave a new mark today';
  }

  String stateMessage({
    required ProgressRoomTaskState taskState,
    required int dueReviewCount,
    required int weakPointCount,
  }) {
    switch (taskState) {
      case ProgressRoomTaskState.idle:
        return _tr
            ? 'Bir aciklama baslatarak odayi canlandir.'
            : 'Start one explanation to bring the room to life.';
      case ProgressRoomTaskState.inProgress:
        return _tr
            ? 'Acik oturumun hala masada duruyor.'
            : 'Your open session is still on the desk.';
      case ProgressRoomTaskState.dueReview:
        if (_tr) {
          return dueReviewCount == 1
              ? 'Bir tekrar tepsinde seni bekliyor.'
              : '$dueReviewCount tekrar tepsinde seni bekliyor.';
        }
        return dueReviewCount == 1
            ? 'One review is waiting on your tray.'
            : '$dueReviewCount reviews are waiting on your tray.';
      case ProgressRoomTaskState.weakPoints:
        if (_tr) {
          return weakPointCount == 1
              ? 'Bir fikir hala netlesmeyi bekliyor.'
              : '$weakPointCount fikir hala netlesmeyi bekliyor.';
        }
        return weakPointCount == 1
            ? 'One idea still needs clarification.'
            : '$weakPointCount ideas still need clarification.';
    }
  }

  String? supportingMessage({
    required ProgressRoomTaskState taskState,
    required ProgressRoomMood mood,
    required TopicStat? focusTopic,
    required int dueReviewCount,
    required int streakDays,
    required int inactiveDayCount,
    required List<TopicStat> unseenMasteredTopics,
  }) {
    if (mood == ProgressRoomMood.masteredRecently &&
        unseenMasteredTopics.isNotEmpty) {
      final topic = unseenMasteredTopics.first.topic;
      return _tr
          ? '$topic artik rafinda kalici bir yer kazandi.'
          : 'A new topic just earned a place on your shelf.';
    }
    if (mood == ProgressRoomMood.comeback) {
      return _tr
          ? 'Oda seni suclandirmadan yeniden hazir karsiliyor.'
          : 'The room is ready for you again, with no catch-up pressure.';
    }
    if (mood == ProgressRoomMood.streakActive && streakDays > 0) {
      return _tr
          ? '$streakDays gunluk ritim, lambayi sessizce sicak tutuyor.'
          : '$streakDays days of routine are keeping the lamp warm.';
    }

    switch (taskState) {
      case ProgressRoomTaskState.dueReview:
        return _tr
            ? 'Bitmemis tekrarlar review tray\'i belirginlestiriyor.'
            : 'Unfinished review work is what makes the tray stand out.';
      case ProgressRoomTaskState.weakPoints:
        return focusTopic == null
            ? (_tr
                ? 'Tahtadaki acik fikirler masadaki kagitlara yansiyor.'
                : 'Unresolved ideas on the board are spilling onto the desk.')
            : (_tr
                ? '${focusTopic.topic} konusu bir netlestirme turu istiyor.'
                : '${focusTopic.topic} needs one more clarification pass.');
      case ProgressRoomTaskState.inProgress:
        return focusTopic == null
            ? (_tr
                ? 'Acik defter ve yarim tahta, kaldigin yeri koruyor.'
                : 'The open notebook and half-filled board are holding your place.')
            : (_tr
                ? '${focusTopic.topic} icin actigin iz halen odada gorunuyor.'
                : 'The room is still carrying the thread you opened for ${focusTopic.topic}.');
      case ProgressRoomTaskState.idle:
        return _tr
            ? 'Oda hazir; kucuk bir aciklama ile canlanmaya baslar.'
            : 'The room is ready; one explanation is enough to wake it up.';
    }
  }

  String primaryCta(ProgressRoomTaskState taskState) {
    switch (taskState) {
      case ProgressRoomTaskState.dueReview:
        return _tr ? 'Tekrari baslat' : 'Start review';
      case ProgressRoomTaskState.weakPoints:
        return _tr ? 'Acik noktalari duzelt' : 'Fix weak points';
      case ProgressRoomTaskState.inProgress:
        return _tr ? 'Ogrenmeye devam et' : 'Continue learning';
      case ProgressRoomTaskState.idle:
        return _tr ? 'Simdi acikla' : 'Explain now';
    }
  }

  String? secondaryCta({
    required ProgressRoomTaskState taskState,
    required ProgressRoomMood mood,
    required bool hasMasteredTopics,
  }) {
    if (mood == ProgressRoomMood.masteredRecently) {
      return _tr ? 'Koleksiyonu gor' : 'View collection';
    }
    if (mood == ProgressRoomMood.streakActive ||
        mood == ProgressRoomMood.comeback) {
      return _tr ? 'Ritmi gor' : 'See momentum';
    }
    switch (taskState) {
      case ProgressRoomTaskState.dueReview:
        return null;
      case ProgressRoomTaskState.weakPoints:
        return null;
      case ProgressRoomTaskState.inProgress:
        return _tr ? 'Ritmi gor' : 'See momentum';
      case ProgressRoomTaskState.idle:
        return hasMasteredTopics
            ? (_tr ? 'Koleksiyonu gor' : 'View collection')
            : null;
    }
  }

  String helperPrompt({
    required ProgressRoomTaskState taskState,
    required ProgressRoomMood mood,
    required TopicStat? focusTopic,
    required int dueReviewCount,
  }) {
    if (mood == ProgressRoomMood.masteredRecently && focusTopic != null) {
      return _tr
          ? '${focusTopic.topic} rafina yerlesti. Siradaki iyi adim, bunu kisa bir tekrar ile sabitlemek.'
          : '${focusTopic.topic} is now on your shelf. The best next move is a short review to lock it in.';
    }
    switch (taskState) {
      case ProgressRoomTaskState.dueReview:
        return _tr
            ? '$dueReviewCount tekrar hazir. Ilk kartla baslayalim.'
            : '$dueReviewCount reviews are ready. Start with the first card.';
      case ProgressRoomTaskState.weakPoints:
        return focusTopic == null
            ? (_tr
                ? 'Tahtadaki acik noktayi netlestirmek odayi toparlar.'
                : 'Clarifying the open idea on the board will settle the room.')
            : (_tr
                ? '${focusTopic.topic} icin bir netlestirme turu iyi olur.'
                : 'A clarification pass on ${focusTopic.topic} would help now.');
      case ProgressRoomTaskState.inProgress:
        return focusTopic == null
            ? (_tr
                ? 'Yarim kalan nottan devam edebilirsin.'
                : 'You can continue from the thread you already opened.')
            : (_tr
                ? '${focusTopic.topic} seni kaldigin yerden bekliyor.'
                : '${focusTopic.topic} is waiting exactly where you left it.');
      case ProgressRoomTaskState.idle:
        return _tr
            ? 'Kisa bir aciklama, lambayi yakar ve masayi canlandirir.'
            : 'A short explanation will light the lamp and wake up the desk.';
    }
  }
}
