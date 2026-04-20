import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/progress/domain/study_room_progress_models.dart';
import 'package:ogrenme_ui_clone/features/progress/application/study_room_resolver.dart';

void main() {
  group('StudyRoomResolver', () {
    test('same-day meaningful actions do not create extra streak days', () {
      final today = StudyRoomDateCodec.keyFor(DateTime.now());
      final snapshot = StudyRoomProgressSnapshot.fromActionLog(
        actionLog: <String, List<MeaningfulLearningAction>>{
          today: const <MeaningfulLearningAction>[
            MeaningfulLearningAction.dueReviewCompleted,
            MeaningfulLearningAction.learningSessionCompleted,
          ],
        },
      );

      expect(snapshot.currentStreakDays, 1);
      expect(snapshot.bestStreakDays, 1);
      expect(snapshot.totalMeaningfulDays, 1);
    });

    test('day 5 snapshot unlocks desk, tray, plant, bookshelf and certificate',
        () {
      final example = StudyRoomDemoExamples.day5();
      final room = StudyRoomResolver.resolve(
        snapshot: example.snapshot,
        topics: example.topics,
        reviewItems: example.reviewItems,
        hasActiveLearningSession: example.hasActiveLearningSession,
      );

      expect(room.bestStreakDays, 5);
      expect(room.showDesk, isTrue);
      expect(room.showReviewTray, isTrue);
      expect(room.showPlant, isTrue);
      expect(room.showBookshelfContent, isTrue);
      expect(room.showCertificate, isTrue);
      expect(room.showWallShelf, isFalse);
      expect(room.liveState, StudyRoomLiveState.weakPoints);
    });

    test('due reviews resolve to dueReview when no active session or mastery',
        () {
      final snapshot = StudyRoomProgressSnapshot.fromActionLog(
        actionLog: <String, List<MeaningfulLearningAction>>{
          StudyRoomDateCodec.keyFor(DateTime.now()):
              const <MeaningfulLearningAction>[
            MeaningfulLearningAction.dueReviewCompleted,
          ],
        },
      );

      final room = StudyRoomResolver.resolve(
        snapshot: snapshot,
        topics: const <TopicStat>[
          TopicStat(
            topic: 'Chemistry',
            progressPercent: 65,
            improving: true,
          ),
        ],
        reviewItems: const <ReviewItem>[
          ReviewItem(
            id: 'r1',
            title: 'Atoms',
            prompt: 'Explain valence electrons',
            status: ReviewStatus.today,
          ),
        ],
        hasActiveLearningSession: false,
      );

      expect(room.liveState, StudyRoomLiveState.dueReview);
      expect(room.dueReviewCount, 1);
      expect(room.showReviewTray, isFalse);
    });

    test('inactive snapshots resolve to comeback', () {
      final fourDaysAgo = DateTime.now().subtract(const Duration(days: 4));
      final snapshot = StudyRoomProgressSnapshot.fromActionLog(
        actionLog: <String, List<MeaningfulLearningAction>>{
          StudyRoomDateCodec.keyFor(fourDaysAgo):
              const <MeaningfulLearningAction>[
            MeaningfulLearningAction.teachBackExplanationSubmitted,
          ],
        },
      );

      final room = StudyRoomResolver.resolve(
        snapshot: snapshot,
        topics: const <TopicStat>[],
        reviewItems: const <ReviewItem>[],
        hasActiveLearningSession: false,
      );

      expect(room.liveState, StudyRoomLiveState.comeback);
      expect(room.showComebackGlow, isTrue);
    });
  });
}
