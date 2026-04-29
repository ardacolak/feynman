import 'dart:convert';

import 'package:ogrenme_ui_clone/features/create/data/generation_gateway.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:ogrenme_ui_clone/storage/cloud/sync_metadata.dart';
import 'package:ogrenme_ui_clone/storage/generation_cache_key_factory.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';

class ArchivedSourceRecord {
  final String id;
  final String contentHash;

  const ArchivedSourceRecord({
    required this.id,
    required this.contentHash,
  });
}

class ArchivedGenerationRecord {
  final String id;
  final String sourceArtifactId;

  const ArchivedGenerationRecord({
    required this.id,
    required this.sourceArtifactId,
  });
}

class StoredFlashcardRecord {
  final String id;
  final String noteId;
  final String prompt;
  final String answer;
  final String hint;
  final String sourceLabel;
  final String sourceSnippet;
  final int sortIndex;

  const StoredFlashcardRecord({
    required this.id,
    required this.noteId,
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.sortIndex,
  });
}

class StoredQuizQuestionRecord {
  final String id;
  final String noteId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String sourceLabel;
  final String sourceSnippet;
  final int sortIndex;

  const StoredQuizQuestionRecord({
    required this.id,
    required this.noteId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.sortIndex,
  });
}

class StoredFlashcardReviewRecord {
  final String flashcardId;
  final String noteId;
  final String noteTitle;
  final String prompt;
  final String answer;
  final String sourceLabel;
  final String sourceSnippet;
  final DateTime dueAt;
  final int intervalDays;
  final double easeFactor;
  final int repetitions;
  final DateTime? lastReviewedAt;
  final String? lastRating;

  const StoredFlashcardReviewRecord({
    required this.flashcardId,
    required this.noteId,
    required this.noteTitle,
    required this.prompt,
    required this.answer,
    required this.sourceLabel,
    required this.sourceSnippet,
    required this.dueAt,
    required this.intervalDays,
    required this.easeFactor,
    required this.repetitions,
    this.lastReviewedAt,
    this.lastRating,
  });
}

class StudyRepository {
  StudyRepository({
    StudyDatabase? database,
  }) : _database = database ?? StudyDatabase.instance;

  static final StudyRepository instance = StudyRepository();

  final StudyDatabase _database;

  static const String selectedFolderStateKey = 'library.selected_folder_id.v1';
  static const String folderPrefsMigratedStateKey =
      'library.folders_prefs_migrated.v1';

  Future<ArchivedSourceRecord> upsertSourceArtifact({
    required GenerationRequest request,
    required IngestedSource source,
  }) async {
    final db = await _database.open();
    final contentHash = GenerationCacheKeyFactory.buildSourceHash(
      request: request,
      source: source,
    );
    final now = DateTime.now().toIso8601String();

    return db.transaction((txn) async {
      final existing = await txn.query(
        'source_artifacts',
        columns: ['id', 'created_at'],
        where: 'content_hash = ?',
        whereArgs: [contentHash],
        limit: 1,
      );
      final artifactId = existing.isEmpty
          ? _id(prefix: 'artifact')
          : existing.first['id']!.toString();
      final createdAt =
          existing.isEmpty ? now : existing.first['created_at']!.toString();

      final row = <String, Object?>{
        'id': artifactId,
        'input_type': request.inputType.name,
        'source_label': request.sourceLabel,
        'source_name': source.source,
        'title_hint': source.titleHint,
        'transcript': source.transcript,
        'outline_json': jsonEncode(source.outline),
        'metadata_json': jsonEncode(source.metadata),
        'citations_json':
            jsonEncode(source.citations.map((item) => item.toJson()).toList()),
        'request_json': jsonEncode(_requestSnapshot(request)),
        'content_hash': contentHash,
        'file_name': request.fileName,
        'file_path': request.filePath,
        'url': request.url,
        'video_id': request.videoId,
        'created_at': createdAt,
        'updated_at': now,
      };

      if (existing.isEmpty) {
        await txn.insert('source_artifacts', row);
      } else {
        await txn.update(
          'source_artifacts',
          row,
          where: 'id = ?',
          whereArgs: [artifactId],
        );
        await txn.delete(
          'source_chunks',
          where: 'artifact_id = ?',
          whereArgs: [artifactId],
        );
      }

      for (int index = 0; index < source.chunks.length; index++) {
        final chunk = source.chunks[index];
        await txn.insert('source_chunks', <String, Object?>{
          'id': chunk.id,
          'artifact_id': artifactId,
          'sort_index': index,
          'label': chunk.label,
          'text': chunk.text,
          'page_start': chunk.pageStart,
          'page_end': chunk.pageEnd,
          'kind': chunk.kind,
          'summary': chunk.summary,
          'concepts_json': jsonEncode(chunk.concepts),
          'relations_json': jsonEncode(chunk.relations),
        });
      }

      return ArchivedSourceRecord(
        id: artifactId,
        contentHash: contentHash,
      );
    });
  }

  Future<ArchivedGenerationRecord> insertGenerationResult({
    required String sourceArtifactId,
    required GenerationResult result,
    String? generationKey,
  }) async {
    final db = await _database.open();
    final generationId = _id(prefix: 'generation');
    await db.insert('generation_results', <String, Object?>{
      'id': generationId,
      'artifact_id': sourceArtifactId,
      'generation_key': generationKey,
      'source': result.source,
      'title': result.title,
      'summary': result.summary,
      'key_points_json': jsonEncode(result.keyPoints),
      'transcript': result.transcript,
      'note_body': result.noteBody,
      'source_metadata_json': jsonEncode(result.sourceMetadata),
      'citations_json':
          jsonEncode(result.citations.map((item) => item.toJson()).toList()),
      'created_at': DateTime.now().toIso8601String(),
    });
    return ArchivedGenerationRecord(
      id: generationId,
      sourceArtifactId: sourceArtifactId,
    );
  }

  Future<GenerationResult?> loadLatestGenerationForArtifact(
    String sourceArtifactId, {
    String? generationKey,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      'generation_results',
      where: generationKey == null
          ? 'artifact_id = ?'
          : 'artifact_id = ? AND generation_key = ?',
      whereArgs: generationKey == null
          ? <Object?>[sourceArtifactId]
          : <Object?>[sourceArtifactId, generationKey],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return GenerationResult(
      source: row['source']?.toString() ?? 'Generated',
      title: row['title']?.toString() ?? 'Generated note',
      summary: row['summary']?.toString() ?? '',
      keyPoints: _decodeStringList(row['key_points_json']),
      transcript: row['transcript']?.toString() ?? '',
      noteBody: row['note_body']?.toString() ?? '',
      sourceMetadata: _decodeStringMap(row['source_metadata_json']),
      citations: _decodeMapList(row['citations_json'])
          .map(
            (item) => SourceCitation.fromJson(item.cast<String, dynamic>()),
          )
          .where((citation) => citation.snippet.trim().isNotEmpty)
          .toList(growable: false),
      sourceArtifactId: sourceArtifactId,
      generationRecordId: row['id']?.toString(),
    );
  }

  Future<List<SourceChunk>> loadSourceChunksForArtifact(
    String sourceArtifactId,
  ) async {
    final db = await _database.open();
    final rows = await db.query(
      'source_chunks',
      where: 'artifact_id = ?',
      whereArgs: [sourceArtifactId],
      orderBy: 'sort_index ASC',
    );
    return rows
        .map(
          (row) => SourceChunk(
            id: row['id']?.toString() ?? 'chunk_missing',
            label: row['label']?.toString() ?? 'Chunk',
            text: row['text']?.toString() ?? '',
            pageStart: _decodeNullableInt(row['page_start']),
            pageEnd: _decodeNullableInt(row['page_end']),
            kind: row['kind']?.toString() ?? 'semantic',
            summary: row['summary']?.toString() ?? '',
            concepts: _decodeStringList(row['concepts_json']),
            relations: _decodeStringList(row['relations_json']),
          ),
        )
        .where((chunk) => chunk.text.trim().isNotEmpty)
        .toList(growable: false);
  }

  Future<bool> hasLibraryNotes() async {
    final db = await _database.open();
    final rows =
        await db.rawQuery('SELECT COUNT(*) AS count FROM library_notes');
    return (_firstIntValue(rows) ?? 0) > 0;
  }

  Future<List<Map<String, Object?>>> loadLibraryNotes() async {
    final db = await _database.open();
    final rows = await db.query(
      'library_notes',
      where: 'deleted_at IS NULL',
      orderBy: 'position_index ASC',
    );
    return rows.map(_decodeLibraryNoteRow).toList();
  }

  Future<List<Map<String, Object?>>> loadLibraryNotesForSync() async {
    final db = await _database.open();
    final rows = await db.query(
      'library_notes',
      orderBy: 'position_index ASC',
    );
    return rows.map(_decodeLibraryNoteRow).toList();
  }

  Future<void> replaceLibraryNotes(List<Map<String, Object?>> notes) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      await txn.delete('library_notes');
      for (int index = 0; index < notes.length; index++) {
        await txn.insert(
          'library_notes',
          _encodeLibraryNoteRow(notes[index], positionIndex: index),
        );
      }
    });
  }

  Future<void> insertLibraryNote(
    Map<String, Object?> note, {
    int index = 0,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final countRows = await txn.rawQuery(
          'SELECT COUNT(*) AS count FROM library_notes WHERE deleted_at IS NULL');
      final noteCount = _firstIntValue(countRows) ?? 0;
      final safeIndex = index.clamp(0, noteCount);
      final existing = await txn.query(
        'library_notes',
        columns: [
          'created_at',
          'remote_id',
          'remote_updated_at',
          'last_synced_at',
        ],
        where: 'id = ?',
        whereArgs: [note['id']],
        limit: 1,
      );
      await txn.rawUpdate(
        'UPDATE library_notes SET position_index = position_index + 1 WHERE deleted_at IS NULL AND position_index >= ?',
        [safeIndex],
      );
      if (existing.isEmpty) {
        await txn.insert(
          'library_notes',
          _encodeLibraryNoteRow(
            note,
            positionIndex: safeIndex,
            localUpdatedAtOverride: DateTime.now().toIso8601String(),
          ),
        );
        return;
      }

      await txn.update(
        'library_notes',
        _encodeLibraryNoteRow(
          <String, Object?>{
            ...existing.first,
            ...note,
            'remoteId': note['remoteId'] ?? existing.first['remote_id'],
            'remoteUpdatedAt':
                note['remoteUpdatedAt'] ?? existing.first['remote_updated_at'],
            'lastSyncedAt':
                note['lastSyncedAt'] ?? existing.first['last_synced_at'],
            'syncStatus': SyncStatus.pending.name,
            'deletedAt': null,
          },
          positionIndex: safeIndex,
          createdAtOverride: existing.first['created_at']?.toString(),
          localUpdatedAtOverride: DateTime.now().toIso8601String(),
        ),
        where: 'id = ?',
        whereArgs: [note['id']],
      );
    });
  }

  Future<void> updateLibraryNote(Map<String, Object?> note) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final existing = await txn.query(
        'library_notes',
        columns: [
          'position_index',
          'created_at',
          'remote_id',
          'remote_updated_at',
          'last_synced_at',
        ],
        where: 'id = ?',
        whereArgs: [note['id']],
        limit: 1,
      );
      if (existing.isEmpty) return;
      final positionIndex =
          (existing.first['position_index'] as int?)?.toInt() ?? 0;
      final createdAt = existing.first['created_at']?.toString();
      await txn.update(
        'library_notes',
        _encodeLibraryNoteRow(
          <String, Object?>{
            ...note,
            'remoteId': note['remoteId'] ?? existing.first['remote_id'],
            'remoteUpdatedAt':
                note['remoteUpdatedAt'] ?? existing.first['remote_updated_at'],
            'lastSyncedAt':
                note['lastSyncedAt'] ?? existing.first['last_synced_at'],
            'syncStatus': SyncStatus.pending.name,
            'deletedAt': null,
          },
          positionIndex: positionIndex,
          createdAtOverride: createdAt,
          localUpdatedAtOverride: DateTime.now().toIso8601String(),
        ),
        where: 'id = ?',
        whereArgs: [note['id']],
      );
    });
  }

  Future<void> deleteLibraryNote(String id) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final existing = await txn.query(
        'library_notes',
        columns: ['position_index', 'deleted_at'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (existing.isEmpty) return;
      final alreadyDeleted =
          existing.first['deleted_at']?.toString().trim().isNotEmpty ?? false;
      if (alreadyDeleted) return;
      final positionIndex =
          (existing.first['position_index'] as int?)?.toInt() ?? 0;
      final now = DateTime.now().toIso8601String();
      await txn.update(
        'library_notes',
        <String, Object?>{
          'deleted_at': now,
          'updated_at': now,
          'sync_status': SyncStatus.pending.name,
        },
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [id],
      );
      await txn.rawUpdate(
        'UPDATE library_notes SET position_index = position_index - 1 WHERE deleted_at IS NULL AND position_index > ?',
        [positionIndex],
      );
    });
  }

  Future<void> reassignLibraryNotesFolder({
    required String fromFolderId,
    required String toFolderId,
  }) async {
    final db = await _database.open();
    await db.update(
      'library_notes',
      <String, Object?>{
        'folder_id': toFolderId,
        'updated_at': DateTime.now().toIso8601String(),
        'sync_status': SyncStatus.pending.name,
      },
      where: 'folder_id = ? AND deleted_at IS NULL',
      whereArgs: [fromFolderId],
    );
  }

  Future<void> upsertLibraryNoteFromSync(
    Map<String, Object?> note, {
    required int fallbackPositionIndex,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final existing = await txn.query(
        'library_notes',
        columns: ['created_at', 'position_index', 'deleted_at'],
        where: 'id = ?',
        whereArgs: [note['id']],
        limit: 1,
      );
      final countRows = await txn.rawQuery(
          'SELECT COUNT(*) AS count FROM library_notes WHERE deleted_at IS NULL');
      final noteCount = _firstIntValue(countRows) ?? 0;
      final requestedPosition = _decodeNullableInt(note['positionIndex']);
      final positionIndex = (requestedPosition ?? fallbackPositionIndex)
          .clamp(0, noteCount)
          .toInt();

      if (existing.isEmpty) {
        await txn.rawUpdate(
          'UPDATE library_notes SET position_index = position_index + 1 WHERE deleted_at IS NULL AND position_index >= ?',
          [positionIndex],
        );
        await txn.insert(
          'library_notes',
          _encodeLibraryNoteRow(
            <String, Object?>{
              ...note,
              'syncStatus': SyncStatus.synced.name,
            },
            positionIndex: positionIndex,
            localUpdatedAtOverride: note['localUpdatedAt']?.toString() ??
                note['updatedAt']?.toString(),
          ),
        );
        return;
      }

      final previousPosition =
          (existing.first['position_index'] as int?)?.toInt() ?? 0;
      final wasDeleted =
          (existing.first['deleted_at']?.toString().trim().isNotEmpty ?? false);
      if (wasDeleted) {
        await txn.rawUpdate(
          'UPDATE library_notes SET position_index = position_index + 1 WHERE deleted_at IS NULL AND position_index >= ?',
          [positionIndex],
        );
      } else {
        await _repositionVisibleNote(
          txn,
          currentPosition: previousPosition,
          nextPosition: positionIndex,
        );
      }
      await txn.update(
        'library_notes',
        _encodeLibraryNoteRow(
          <String, Object?>{
            ...note,
            'syncStatus': SyncStatus.synced.name,
          },
          positionIndex: positionIndex,
          createdAtOverride: existing.first['created_at']?.toString(),
          localUpdatedAtOverride: note['localUpdatedAt']?.toString() ??
              note['updatedAt']?.toString(),
        ),
        where: 'id = ?',
        whereArgs: [note['id']],
      );
    });
  }

  Future<void> markLibraryNoteSynced({
    required String id,
    required String remoteId,
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
    required DateTime lastSyncedAt,
    DateTime? deletedAt,
  }) async {
    final db = await _database.open();
    await db.update(
      'library_notes',
      <String, Object?>{
        'remote_id': remoteId,
        'updated_at': localUpdatedAt.toIso8601String(),
        'sync_status': SyncStatus.synced.name,
        'remote_updated_at': remoteUpdatedAt.toIso8601String(),
        'last_synced_at': lastSyncedAt.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markAllLibraryNotesSyncFailed() async {
    final db = await _database.open();
    await db.update(
      'library_notes',
      <String, Object?>{
        'sync_status': SyncStatus.failed.name,
      },
      where: 'sync_status != ?',
      whereArgs: [SyncStatus.synced.name],
    );
  }

  Future<List<Map<String, Object?>>> loadLibraryFolders({
    bool includeDeleted = false,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      'library_folders',
      where: includeDeleted ? null : 'deleted_at IS NULL',
      orderBy: 'created_at ASC',
    );
    return rows.map(_decodeLibraryFolderRow).toList();
  }

  Future<void> replaceLibraryFolders(
    List<Map<String, Object?>> folders, {
    bool markPending = true,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final existing = await txn.query('library_folders');
      final existingById = <String, Map<String, Object?>>{
        for (final row in existing)
          if ((row['id']?.toString() ?? '').isNotEmpty)
            row['id']!.toString(): row,
      };
      final nextIds = <String>{};

      for (final folder in folders) {
        final id = folder['id']?.toString().trim() ?? '';
        if (id.isEmpty) continue;
        nextIds.add(id);
        final current = existingById[id];
        if (current == null) {
          await txn.insert(
            'library_folders',
            _encodeLibraryFolderRow(
              <String, Object?>{
                ...folder,
                'syncStatus': markPending
                    ? SyncStatus.pending.name
                    : SyncStatus.synced.name,
                if (!markPending && folder['lastSyncedAt'] == null)
                  'lastSyncedAt': folder['updatedAt'],
              },
              localUpdatedAtOverride: folder['localUpdatedAt']?.toString() ??
                  DateTime.now().toIso8601String(),
            ),
          );
          continue;
        }
        await txn.update(
          'library_folders',
          _encodeLibraryFolderRow(
            <String, Object?>{
              ...folder,
              'remoteId': folder['remoteId'] ?? current['remote_id'],
              'remoteUpdatedAt':
                  folder['remoteUpdatedAt'] ?? current['remote_updated_at'],
              'lastSyncedAt':
                  folder['lastSyncedAt'] ?? current['last_synced_at'],
              'syncStatus': markPending
                  ? SyncStatus.pending.name
                  : SyncStatus.synced.name,
              'deletedAt': folder['deletedAt'],
            },
            createdAtOverride: current['created_at']?.toString(),
            localUpdatedAtOverride: folder['localUpdatedAt']?.toString() ??
                (markPending
                    ? DateTime.now().toIso8601String()
                    : folder['updatedAt']?.toString()),
          ),
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      if (markPending) {
        final now = DateTime.now().toIso8601String();
        for (final row in existing) {
          final id = row['id']?.toString() ?? '';
          if (id.isEmpty || nextIds.contains(id)) continue;
          if (row['deleted_at'] != null &&
              row['deleted_at'].toString().isNotEmpty) {
            continue;
          }
          await txn.update(
            'library_folders',
            <String, Object?>{
              'deleted_at': now,
              'updated_at': now,
              'sync_status': SyncStatus.pending.name,
            },
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      }
    });
  }

  Future<void> softDeleteLibraryFolder(String id) async {
    final folderId = id.trim();
    if (folderId.isEmpty) return;
    final db = await _database.open();
    final now = DateTime.now().toIso8601String();
    await db.update(
      'library_folders',
      <String, Object?>{
        'deleted_at': now,
        'updated_at': now,
        'sync_status': SyncStatus.pending.name,
      },
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [folderId],
    );
  }

  Future<void> upsertLibraryFolderFromSync(
    Map<String, Object?> folder,
  ) async {
    await replaceLibraryFolders(
      <Map<String, Object?>>[
        <String, Object?>{
          ...folder,
          'syncStatus': SyncStatus.synced.name,
        },
      ],
      markPending: false,
    );
  }

  Future<void> markLibraryFolderSynced({
    required String id,
    required String remoteId,
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
    required DateTime lastSyncedAt,
    DateTime? deletedAt,
  }) async {
    final db = await _database.open();
    await db.update(
      'library_folders',
      <String, Object?>{
        'remote_id': remoteId,
        'updated_at': localUpdatedAt.toIso8601String(),
        'sync_status': SyncStatus.synced.name,
        'remote_updated_at': remoteUpdatedAt.toIso8601String(),
        'last_synced_at': lastSyncedAt.toIso8601String(),
        'deleted_at': deletedAt?.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markAllLibraryFoldersSyncFailed() async {
    final db = await _database.open();
    await db.update(
      'library_folders',
      <String, Object?>{
        'sync_status': SyncStatus.failed.name,
      },
      where: 'sync_status != ?',
      whereArgs: [SyncStatus.synced.name],
    );
  }

  Future<String?> loadLibraryStateValue(String key) async {
    final db = await _database.open();
    final rows = await db.query(
      'library_state',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value']?.toString();
  }

  Future<void> saveLibraryStateValue(String key, String value) async {
    final db = await _database.open();
    final now = DateTime.now().toIso8601String();
    await db.insert(
      'library_state',
      <String, Object?>{
        'key': key,
        'value': value,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<StoredFlashcardRecord>> loadFlashcardsForNote(
      String noteId) async {
    final db = await _database.open();
    final rows = await db.query(
      'flashcards',
      where: 'note_id = ?',
      whereArgs: [noteId],
      orderBy: 'sort_index ASC',
    );
    return rows
        .map(
          (row) => StoredFlashcardRecord(
            id: row['id']!.toString(),
            noteId: row['note_id']!.toString(),
            prompt: row['prompt']!.toString(),
            answer: row['answer']!.toString(),
            hint: row['hint']!.toString(),
            sourceLabel: row['source_label']!.toString(),
            sourceSnippet: row['source_snippet']!.toString(),
            sortIndex: (row['sort_index'] as int?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  Future<void> replaceFlashcardsForNote({
    required String noteId,
    required List<Map<String, Object?>> flashcards,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final now = DateTime.now().toIso8601String();
      await txn.delete(
        'flashcards',
        where: 'note_id = ?',
        whereArgs: [noteId],
      );
      for (int index = 0; index < flashcards.length; index++) {
        final card = flashcards[index];
        await txn.insert(
          'flashcards',
          <String, Object?>{
            'id': card['id'],
            'note_id': noteId,
            'prompt': card['prompt'],
            'answer': card['answer'],
            'hint': card['hint'],
            'source_label': card['sourceLabel'],
            'source_snippet': card['sourceSnippet'],
            'sort_index': index,
            'created_at': card['createdAt']?.toString() ?? now,
            'updated_at': now,
          },
        );
        await txn.insert(
          'flashcard_review_state',
          <String, Object?>{
            'flashcard_id': card['id'],
            'note_id': noteId,
            'due_at': now,
            'interval_days': 0,
            'ease_factor': 2.5,
            'repetitions': 0,
            'last_reviewed_at': null,
            'last_rating': null,
            'created_at': now,
            'updated_at': now,
          },
        );
      }
    });
  }

  Future<List<StoredQuizQuestionRecord>> loadQuizQuestionsForNote(
    String noteId,
  ) async {
    final db = await _database.open();
    final rows = await db.query(
      'quiz_questions',
      where: 'note_id = ?',
      whereArgs: [noteId],
      orderBy: 'sort_index ASC',
    );
    return rows
        .map(
          (row) => StoredQuizQuestionRecord(
            id: row['id']!.toString(),
            noteId: row['note_id']!.toString(),
            prompt: row['prompt']!.toString(),
            options: _decodeStringList(row['options_json']),
            correctIndex: (row['correct_index'] as int?)?.toInt() ?? 0,
            explanation: row['explanation']!.toString(),
            sourceLabel: row['source_label']!.toString(),
            sourceSnippet: row['source_snippet']!.toString(),
            sortIndex: (row['sort_index'] as int?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  Future<void> replaceQuizQuestionsForNote({
    required String noteId,
    required List<Map<String, Object?>> questions,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      await txn.delete(
        'quiz_questions',
        where: 'note_id = ?',
        whereArgs: [noteId],
      );
      for (int index = 0; index < questions.length; index++) {
        final question = questions[index];
        await txn.insert(
          'quiz_questions',
          <String, Object?>{
            'id': question['id'],
            'note_id': noteId,
            'prompt': question['prompt'],
            'options_json': jsonEncode(question['options'] ?? const <String>[]),
            'correct_index': question['correctIndex'] ?? 0,
            'explanation': question['explanation'] ?? '',
            'source_label': question['sourceLabel'] ?? '',
            'source_snippet': question['sourceSnippet'] ?? '',
            'sort_index': index,
            'created_at': question['createdAt']?.toString() ??
                DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          },
        );
      }
    });
  }

  Future<void> syncMissingFlashcardReviewStates() async {
    final db = await _database.open();
    final rows = await db.rawQuery('''
      SELECT f.id AS flashcard_id, f.note_id AS note_id
      FROM flashcards f
      LEFT JOIN flashcard_review_state s ON s.flashcard_id = f.id
      WHERE s.flashcard_id IS NULL
    ''');
    if (rows.isEmpty) return;

    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      for (final row in rows) {
        await txn.insert(
          'flashcard_review_state',
          <String, Object?>{
            'flashcard_id': row['flashcard_id'],
            'note_id': row['note_id'],
            'due_at': now,
            'interval_days': 0,
            'ease_factor': 2.5,
            'repetitions': 0,
            'last_reviewed_at': null,
            'last_rating': null,
            'created_at': now,
            'updated_at': now,
          },
        );
      }
    });
  }

  Future<List<StoredFlashcardReviewRecord>> loadDueFlashcardReviews({
    required DateTime dueBefore,
    int limit = 20,
  }) async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      '''
        SELECT
          f.id AS flashcard_id,
          f.note_id AS note_id,
          COALESCE(n.title, 'Untitled note') AS note_title,
          f.prompt AS prompt,
          f.answer AS answer,
          f.source_label AS source_label,
          f.source_snippet AS source_snippet,
          s.due_at AS due_at,
          s.interval_days AS interval_days,
          s.ease_factor AS ease_factor,
          s.repetitions AS repetitions,
          s.last_reviewed_at AS last_reviewed_at,
          s.last_rating AS last_rating
        FROM flashcards f
        INNER JOIN flashcard_review_state s ON s.flashcard_id = f.id
        LEFT JOIN library_notes n ON n.id = f.note_id
        WHERE s.due_at <= ? AND n.deleted_at IS NULL
        ORDER BY s.due_at ASC
        LIMIT ?
      ''',
      [dueBefore.toIso8601String(), limit],
    );

    return rows
        .map(
          (row) => StoredFlashcardReviewRecord(
            flashcardId: row['flashcard_id']!.toString(),
            noteId: row['note_id']!.toString(),
            noteTitle: row['note_title']!.toString(),
            prompt: row['prompt']!.toString(),
            answer: row['answer']!.toString(),
            sourceLabel: row['source_label']!.toString(),
            sourceSnippet: row['source_snippet']!.toString(),
            dueAt: DateTime.tryParse(row['due_at']?.toString() ?? '') ??
                DateTime.now(),
            intervalDays: (row['interval_days'] as int?)?.toInt() ?? 0,
            easeFactor: (row['ease_factor'] as num?)?.toDouble() ?? 2.5,
            repetitions: (row['repetitions'] as int?)?.toInt() ?? 0,
            lastReviewedAt:
                DateTime.tryParse(row['last_reviewed_at']?.toString() ?? ''),
            lastRating: row['last_rating']?.toString(),
          ),
        )
        .toList();
  }

  Future<StoredFlashcardReviewRecord?> loadFlashcardReview(
    String flashcardId,
  ) async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      '''
        SELECT
          f.id AS flashcard_id,
          f.note_id AS note_id,
          COALESCE(n.title, 'Untitled note') AS note_title,
          f.prompt AS prompt,
          f.answer AS answer,
          f.source_label AS source_label,
          f.source_snippet AS source_snippet,
          s.due_at AS due_at,
          s.interval_days AS interval_days,
          s.ease_factor AS ease_factor,
          s.repetitions AS repetitions,
          s.last_reviewed_at AS last_reviewed_at,
          s.last_rating AS last_rating
        FROM flashcards f
        INNER JOIN flashcard_review_state s ON s.flashcard_id = f.id
        LEFT JOIN library_notes n ON n.id = f.note_id
        WHERE f.id = ? AND n.deleted_at IS NULL
        LIMIT 1
      ''',
      [flashcardId],
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return StoredFlashcardReviewRecord(
      flashcardId: row['flashcard_id']!.toString(),
      noteId: row['note_id']!.toString(),
      noteTitle: row['note_title']!.toString(),
      prompt: row['prompt']!.toString(),
      answer: row['answer']!.toString(),
      sourceLabel: row['source_label']!.toString(),
      sourceSnippet: row['source_snippet']!.toString(),
      dueAt:
          DateTime.tryParse(row['due_at']?.toString() ?? '') ?? DateTime.now(),
      intervalDays: (row['interval_days'] as int?)?.toInt() ?? 0,
      easeFactor: (row['ease_factor'] as num?)?.toDouble() ?? 2.5,
      repetitions: (row['repetitions'] as int?)?.toInt() ?? 0,
      lastReviewedAt:
          DateTime.tryParse(row['last_reviewed_at']?.toString() ?? ''),
      lastRating: row['last_rating']?.toString(),
    );
  }

  Future<void> updateFlashcardReviewState({
    required String flashcardId,
    required String noteId,
    required DateTime dueAt,
    required int intervalDays,
    required double easeFactor,
    required int repetitions,
    DateTime? lastReviewedAt,
    String? lastRating,
  }) async {
    final db = await _database.open();
    final existing = await db.query(
      'flashcard_review_state',
      columns: ['created_at'],
      where: 'flashcard_id = ?',
      whereArgs: [flashcardId],
      limit: 1,
    );
    final now = DateTime.now().toIso8601String();
    final row = <String, Object?>{
      'flashcard_id': flashcardId,
      'note_id': noteId,
      'due_at': dueAt.toIso8601String(),
      'interval_days': intervalDays,
      'ease_factor': easeFactor,
      'repetitions': repetitions,
      'last_reviewed_at': lastReviewedAt?.toIso8601String(),
      'last_rating': lastRating,
      'created_at': existing.isEmpty
          ? now
          : existing.first['created_at']?.toString() ?? now,
      'updated_at': now,
    };

    if (existing.isEmpty) {
      await db.insert('flashcard_review_state', row);
    } else {
      await db.update(
        'flashcard_review_state',
        row,
        where: 'flashcard_id = ?',
        whereArgs: [flashcardId],
      );
    }
  }

  Map<String, Object?> _decodeLibraryNoteRow(Map<String, Object?> row) {
    return <String, Object?>{
      'id': row['id'],
      'sourceArtifactId': row['artifact_id'],
      'generationRecordId': row['generation_result_id'],
      'remoteId': row['remote_id'],
      'title': row['title'],
      'dateTime': row['date_time'],
      'thumbnailType': row['thumbnail_type'],
      'playable': (row['playable'] as int? ?? 1) == 1,
      'folderId': row['folder_id'],
      'source': row['source'],
      'transcript': row['transcript'],
      'editableBody': row['editable_body'],
      'summary': row['summary'],
      'keyPoints': _decodeStringList(row['key_points_json']),
      'sourceMetadata': _decodeStringMap(row['source_metadata_json']),
      'citations': _decodeMapList(row['citations_json']),
      'positionIndex': row['position_index'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
      'localUpdatedAt': row['updated_at'],
      'syncStatus': row['sync_status'],
      'remoteUpdatedAt': row['remote_updated_at'],
      'lastSyncedAt': row['last_synced_at'],
      'deletedAt': row['deleted_at'],
    };
  }

  Map<String, Object?> _encodeLibraryNoteRow(
    Map<String, Object?> note, {
    required int positionIndex,
    String? createdAtOverride,
    String? localUpdatedAtOverride,
  }) {
    final now = DateTime.now().toIso8601String();
    final dateTime = note['dateTime']?.toString() ?? now;
    final localUpdatedAt = localUpdatedAtOverride ??
        note['localUpdatedAt']?.toString() ??
        note['updatedAt']?.toString() ??
        now;
    return <String, Object?>{
      'id': note['id'],
      'artifact_id': note['sourceArtifactId'],
      'generation_result_id': note['generationRecordId'],
      'remote_id': note['remoteId']?.toString() ?? note['id']?.toString(),
      'title': note['title']?.toString() ?? 'Untitled note',
      'date_time': dateTime,
      'thumbnail_type': note['thumbnailType']?.toString() ?? 'book',
      'playable': (note['playable'] as bool? ?? true) ? 1 : 0,
      'folder_id': note['folderId']?.toString() ?? 'all_notes',
      'source': note['source']?.toString() ?? 'Generated',
      'transcript': note['transcript']?.toString() ?? '',
      'editable_body': note['editableBody']?.toString() ?? '',
      'summary': note['summary']?.toString() ?? '',
      'key_points_json': jsonEncode(note['keyPoints'] ?? const <String>[]),
      'source_metadata_json':
          jsonEncode(note['sourceMetadata'] ?? const <String, String>{}),
      'citations_json': jsonEncode(note['citations'] ?? const <Object>[]),
      'position_index': positionIndex,
      'created_at': createdAtOverride ?? dateTime,
      'updated_at': localUpdatedAt,
      'sync_status': _normalizeSyncStatus(note['syncStatus']),
      'remote_updated_at': note['remoteUpdatedAt']?.toString(),
      'last_synced_at': note['lastSyncedAt']?.toString(),
      'deleted_at': note['deletedAt']?.toString(),
    };
  }

  Map<String, Object?> _decodeLibraryFolderRow(Map<String, Object?> row) {
    return <String, Object?>{
      'id': row['id'],
      'remoteId': row['remote_id'],
      'name': row['name'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
      'localUpdatedAt': row['updated_at'],
      'syncStatus': row['sync_status'],
      'remoteUpdatedAt': row['remote_updated_at'],
      'lastSyncedAt': row['last_synced_at'],
      'deletedAt': row['deleted_at'],
    };
  }

  Map<String, Object?> _encodeLibraryFolderRow(
    Map<String, Object?> folder, {
    String? createdAtOverride,
    String? localUpdatedAtOverride,
  }) {
    final now = DateTime.now().toIso8601String();
    final createdAt =
        createdAtOverride ?? folder['createdAt']?.toString() ?? now;
    final localUpdatedAt = localUpdatedAtOverride ??
        folder['localUpdatedAt']?.toString() ??
        folder['updatedAt']?.toString() ??
        now;
    return <String, Object?>{
      'id': folder['id'],
      'remote_id': folder['remoteId']?.toString() ?? folder['id']?.toString(),
      'name': folder['name']?.toString() ?? '',
      'created_at': createdAt,
      'updated_at': localUpdatedAt,
      'sync_status': _normalizeSyncStatus(folder['syncStatus']),
      'remote_updated_at': folder['remoteUpdatedAt']?.toString(),
      'last_synced_at': folder['lastSyncedAt']?.toString(),
      'deleted_at': folder['deletedAt']?.toString(),
    };
  }

  Future<void> _repositionVisibleNote(
    Transaction txn, {
    required int currentPosition,
    required int nextPosition,
  }) async {
    if (currentPosition == nextPosition) return;
    if (currentPosition < nextPosition) {
      await txn.rawUpdate(
        'UPDATE library_notes SET position_index = position_index - 1 WHERE deleted_at IS NULL AND position_index > ? AND position_index <= ?',
        [currentPosition, nextPosition],
      );
      return;
    }
    await txn.rawUpdate(
      'UPDATE library_notes SET position_index = position_index + 1 WHERE deleted_at IS NULL AND position_index >= ? AND position_index < ?',
      [nextPosition, currentPosition],
    );
  }

  String _normalizeSyncStatus(Object? raw) {
    return syncStatusFromRaw(raw).name;
  }

  List<String> _decodeStringList(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return const <String>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const <String>[];
    return decoded
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  Map<String, String> _decodeStringMap(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) return const <String, String>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const <String, String>{};
    return decoded.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }

  List<Map<String, Object?>> _decodeMapList(Object? raw) {
    if (raw is! String || raw.trim().isEmpty) {
      return const <Map<String, Object?>>[];
    }
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const <Map<String, Object?>>[];
    return decoded
        .whereType<Map>()
        .map((item) => item.map(
              (key, value) => MapEntry(key.toString(), value),
            ))
        .toList();
  }

  Map<String, Object?> _requestSnapshot(GenerationRequest request) {
    return <String, Object?>{
      'inputType': request.inputType.name,
      'sourceLabel': request.sourceLabel,
      'outputLanguage': request.outputLanguage,
      'text': request.text,
      'fileName': request.fileName,
      'filePath': request.filePath,
      'fileSizeBytes': request.fileSizeBytes,
      'pageCount': request.pageCount,
      'url': request.url,
      'videoId': request.videoId,
      'audioDurationMs': request.audioDuration?.inMilliseconds,
      'hasCapturedImage': request.hasCapturedImage,
      'backendPreference': request.backendPreference.name,
    };
  }

  String _id({required String prefix}) {
    final micros = DateTime.now().microsecondsSinceEpoch;
    return '${prefix}_$micros';
  }

  int? _firstIntValue(List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return null;
    final values = rows.first.values;
    if (values.isEmpty) return null;
    final first = values.first;
    if (first is int) return first;
    return int.tryParse(first?.toString() ?? '');
  }

  int? _decodeNullableInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }
}
