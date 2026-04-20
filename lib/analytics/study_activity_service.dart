import 'dart:convert';

import 'package:ogrenme_ui_clone/analytics/analytics_models.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';

class StudyActivityService {
  StudyActivityService({
    StudyDatabase? database,
  }) : _database = database ?? StudyDatabase.instance;

  static final StudyActivityService instance = StudyActivityService();

  final StudyDatabase _database;

  Future<void> logNoteCreated(LibraryWork note) {
    return _insertEvent(
      eventType: 'note_created',
      noteId: note.id,
      title: note.title,
      occurredAt: note.dateTime,
      metadata: <String, Object?>{
        'source': note.source,
        'folderId': note.folderId,
      },
    );
  }

  Future<void> logQuizCompleted({
    required LibraryWork note,
    required int score,
    required int totalQuestions,
    required int durationSeconds,
  }) {
    return _insertEvent(
      eventType: 'quiz_completed',
      noteId: note.id,
      title: note.title,
      durationSeconds: durationSeconds,
      score: score,
      totalQuestions: totalQuestions,
      metadata: <String, Object?>{
        'source': note.source,
      },
    );
  }

  Future<void> logFlashcardReviewed({
    required String noteId,
    required String title,
    required ReviewRating rating,
    required int durationSeconds,
    String sourceLabel = '',
  }) {
    return _insertEvent(
      eventType: 'flashcard_reviewed',
      noteId: noteId,
      title: title,
      durationSeconds: durationSeconds,
      rating: rating.name,
      metadata: <String, Object?>{
        'sourceLabel': sourceLabel,
      },
    );
  }

  Future<void> logFeynmanEvent({
    required String eventType,
    required String title,
    int durationSeconds = 0,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) {
    return _insertEvent(
      eventType: eventType,
      title: title,
      durationSeconds: durationSeconds,
      metadata: metadata,
    );
  }

  Future<void> _insertEvent({
    required String eventType,
    required String title,
    String? noteId,
    DateTime? occurredAt,
    int durationSeconds = 0,
    int? score,
    int? totalQuestions,
    String? rating,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) async {
    final db = await _database.open();
    final timestamp = occurredAt ?? DateTime.now();
    await db.insert(
      'study_events',
      <String, Object?>{
        'id': 'event_${timestamp.microsecondsSinceEpoch}_$eventType',
        'event_type': eventType,
        'note_id': noteId,
        'title': title,
        'occurred_at': timestamp.toIso8601String(),
        'duration_seconds': durationSeconds.clamp(0, 60 * 60 * 6),
        'score': score,
        'total_questions': totalQuestions,
        'rating': rating,
        'metadata_json': jsonEncode(metadata),
      },
    );
  }
}
