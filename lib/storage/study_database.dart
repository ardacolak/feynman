import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ogrenme_ui_clone/storage/local_persistence_migrator.dart';
import 'package:ogrenme_ui_clone/storage/storage_scope.dart';

class StudyDatabase {
  StudyDatabase({
    String? databasePath,
    DatabaseFactory? databaseFactory,
    LocalPersistenceMigrator? persistenceMigrator,
  })  : _databasePath = databasePath,
        _databaseFactory = databaseFactory,
        _persistenceMigrator =
            persistenceMigrator ?? LocalPersistenceMigrator.instance;

  static final StudyDatabase instance = StudyDatabase();

  final String? _databasePath;
  final DatabaseFactory? _databaseFactory;
  final LocalPersistenceMigrator _persistenceMigrator;

  Database? _database;
  Future<Database>? _opening;
  String? _activeDatabasePath;

  Future<Database> open() async {
    final targetPath = _databasePath ?? await _resolveDatabasePath();
    final existing = _database;
    if (existing != null && _activeDatabasePath == targetPath) {
      return existing;
    }

    final pending = _opening;
    if (pending != null) {
      final opened = await pending;
      if (_activeDatabasePath == targetPath) {
        return opened;
      }
    }

    _opening = _openInternal(targetPath);
    return _opening!;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    _opening = null;
    _activeDatabasePath = null;
    if (db != null) {
      await db.close();
    }
  }

  Future<void> deleteDatabaseFile() async {
    final path =
        _databasePath ?? _activeDatabasePath ?? await _resolveDatabasePath();
    await close();
    final factory = _databaseFactory ?? _resolveFactory();
    await factory.deleteDatabase(path);
  }

  Future<Database> _openInternal(String path) async {
    final existing = _database;
    if (existing != null) {
      await existing.close();
      _database = null;
    }
    final factory = _databaseFactory ?? _resolveFactory();
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 9,
        onConfigure: (database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (database, version) async {
          await _createSchema(database);
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _migrateToV2(database);
          }
          if (oldVersion < 3) {
            await _migrateToV3(database);
          }
          if (oldVersion < 4) {
            await _migrateToV4(database);
          }
          if (oldVersion < 5) {
            await _migrateToV5(database);
          }
          if (oldVersion < 6) {
            await _migrateToV6(database);
          }
          if (oldVersion < 7) {
            await _migrateToV7(database);
          }
          if (oldVersion < 8) {
            await _migrateToV8(database);
          }
          if (oldVersion < 9) {
            await _migrateToV9(database);
          }
        },
      ),
    );
    _database = db;
    _activeDatabasePath = path;
    return db;
  }

  Future<void> _createSchema(Database database) async {
    await database.execute('''
      CREATE TABLE source_artifacts (
        id TEXT PRIMARY KEY,
        input_type TEXT NOT NULL,
        source_label TEXT NOT NULL,
        source_name TEXT NOT NULL,
        title_hint TEXT NOT NULL,
        transcript TEXT NOT NULL,
        outline_json TEXT NOT NULL,
        metadata_json TEXT NOT NULL,
        citations_json TEXT NOT NULL,
        request_json TEXT NOT NULL,
        content_hash TEXT NOT NULL UNIQUE,
        file_name TEXT,
        file_path TEXT,
        url TEXT,
        video_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE source_chunks (
        id TEXT NOT NULL,
        artifact_id TEXT NOT NULL,
        sort_index INTEGER NOT NULL,
        label TEXT NOT NULL,
        text TEXT NOT NULL,
        page_start INTEGER,
        page_end INTEGER,
        kind TEXT NOT NULL DEFAULT 'semantic',
        summary TEXT NOT NULL DEFAULT '',
        concepts_json TEXT NOT NULL DEFAULT '[]',
        relations_json TEXT NOT NULL DEFAULT '[]',
        PRIMARY KEY (artifact_id, id),
        FOREIGN KEY (artifact_id) REFERENCES source_artifacts(id) ON DELETE CASCADE
      )
    ''');
    await database.execute('''
      CREATE TABLE generation_results (
        id TEXT PRIMARY KEY,
        artifact_id TEXT NOT NULL,
        generation_key TEXT,
        source TEXT NOT NULL,
        title TEXT NOT NULL,
        summary TEXT NOT NULL,
        key_points_json TEXT NOT NULL,
        transcript TEXT NOT NULL,
        note_body TEXT NOT NULL,
        source_metadata_json TEXT NOT NULL,
        citations_json TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (artifact_id) REFERENCES source_artifacts(id) ON DELETE CASCADE
      )
    ''');
    await database.execute('''
      CREATE TABLE library_notes (
        id TEXT PRIMARY KEY,
        artifact_id TEXT,
        generation_result_id TEXT,
        remote_id TEXT,
        title TEXT NOT NULL,
        date_time TEXT NOT NULL,
        thumbnail_type TEXT NOT NULL,
        playable INTEGER NOT NULL,
        folder_id TEXT NOT NULL,
        source TEXT NOT NULL,
        transcript TEXT NOT NULL,
        editable_body TEXT NOT NULL,
        summary TEXT NOT NULL,
        key_points_json TEXT NOT NULL,
        source_metadata_json TEXT NOT NULL,
        citations_json TEXT NOT NULL,
        position_index INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        remote_updated_at TEXT,
        last_synced_at TEXT,
        deleted_at TEXT,
        FOREIGN KEY (artifact_id) REFERENCES source_artifacts(id) ON DELETE SET NULL,
        FOREIGN KEY (generation_result_id) REFERENCES generation_results(id) ON DELETE SET NULL
      )
    ''');
    await database.execute(
      'CREATE INDEX idx_source_artifacts_content_hash ON source_artifacts(content_hash)',
    );
    await database.execute(
      'CREATE INDEX idx_source_chunks_artifact_order ON source_chunks(artifact_id, sort_index)',
    );
    await database.execute(
      'CREATE INDEX idx_generation_results_artifact ON generation_results(artifact_id, created_at DESC)',
    );
    await database.execute(
      'CREATE INDEX idx_generation_results_key ON generation_results(artifact_id, generation_key, created_at DESC)',
    );
    await database.execute(
      'CREATE INDEX idx_library_notes_position ON library_notes(position_index ASC)',
    );
    await database.execute(
      'CREATE INDEX idx_library_notes_active_position ON library_notes(deleted_at, position_index ASC)',
    );
    await _createFolderSchema(database);
    await _createFlashcardSchema(database);
    await _createQuizSchema(database);
    await _createFlashcardReviewSchema(database);
    await _createStudyEventSchema(database);
  }

  Future<void> _migrateToV2(Database database) async {
    await database
        .execute('DROP INDEX IF EXISTS idx_source_chunks_artifact_order');
    await database
        .execute('ALTER TABLE source_chunks RENAME TO source_chunks_old');
    await database.execute('''
      CREATE TABLE source_chunks (
        id TEXT NOT NULL,
        artifact_id TEXT NOT NULL,
        sort_index INTEGER NOT NULL,
        label TEXT NOT NULL,
        text TEXT NOT NULL,
        PRIMARY KEY (artifact_id, id),
        FOREIGN KEY (artifact_id) REFERENCES source_artifacts(id) ON DELETE CASCADE
      )
    ''');
    await database.execute('''
      INSERT INTO source_chunks (id, artifact_id, sort_index, label, text)
      SELECT id, artifact_id, sort_index, label, text
      FROM source_chunks_old
    ''');
    await database.execute('DROP TABLE source_chunks_old');
    await database.execute(
      'CREATE INDEX idx_source_chunks_artifact_order ON source_chunks(artifact_id, sort_index)',
    );
  }

  Future<void> _migrateToV3(Database database) async {
    await _createFlashcardSchema(database);
  }

  Future<void> _migrateToV4(Database database) async {
    await _createQuizSchema(database);
  }

  Future<void> _migrateToV5(Database database) async {
    await _createFlashcardReviewSchema(database);
  }

  Future<void> _migrateToV6(Database database) async {
    await _createStudyEventSchema(database);
  }

  Future<void> _migrateToV7(Database database) async {
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN page_start INTEGER",
    );
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN page_end INTEGER",
    );
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN kind TEXT NOT NULL DEFAULT 'semantic'",
    );
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN summary TEXT NOT NULL DEFAULT ''",
    );
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN concepts_json TEXT NOT NULL DEFAULT '[]'",
    );
    await database.execute(
      "ALTER TABLE source_chunks ADD COLUMN relations_json TEXT NOT NULL DEFAULT '[]'",
    );
  }

  Future<void> _migrateToV8(Database database) async {
    await database.execute(
      'ALTER TABLE generation_results ADD COLUMN generation_key TEXT',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_generation_results_key ON generation_results(artifact_id, generation_key, created_at DESC)',
    );
  }

  Future<void> _migrateToV9(Database database) async {
    await database.execute(
      'ALTER TABLE library_notes ADD COLUMN remote_id TEXT',
    );
    await database.execute(
      "ALTER TABLE library_notes ADD COLUMN sync_status TEXT NOT NULL DEFAULT 'pending'",
    );
    await database.execute(
      'ALTER TABLE library_notes ADD COLUMN remote_updated_at TEXT',
    );
    await database.execute(
      'ALTER TABLE library_notes ADD COLUMN last_synced_at TEXT',
    );
    await database.execute(
      'ALTER TABLE library_notes ADD COLUMN deleted_at TEXT',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_library_notes_active_position ON library_notes(deleted_at, position_index ASC)',
    );
    await _createFolderSchema(database);
  }

  Future<void> _createFolderSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS library_folders (
        id TEXT PRIMARY KEY,
        remote_id TEXT,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        remote_updated_at TEXT,
        last_synced_at TEXT,
        deleted_at TEXT
      )
    ''');
    await database.execute('''
      CREATE TABLE IF NOT EXISTS library_state (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_library_folders_active_name ON library_folders(deleted_at, name)',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_library_folders_sync_status ON library_folders(sync_status, deleted_at)',
    );
  }

  Future<void> _createFlashcardSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS flashcards (
        id TEXT PRIMARY KEY,
        note_id TEXT NOT NULL,
        prompt TEXT NOT NULL,
        answer TEXT NOT NULL,
        hint TEXT NOT NULL,
        source_label TEXT NOT NULL,
        source_snippet TEXT NOT NULL,
        sort_index INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (note_id) REFERENCES library_notes(id) ON DELETE CASCADE
      )
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_flashcards_note_order ON flashcards(note_id, sort_index ASC)',
    );
  }

  Future<void> _createQuizSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS quiz_questions (
        id TEXT PRIMARY KEY,
        note_id TEXT NOT NULL,
        prompt TEXT NOT NULL,
        options_json TEXT NOT NULL,
        correct_index INTEGER NOT NULL,
        explanation TEXT NOT NULL,
        source_label TEXT NOT NULL,
        source_snippet TEXT NOT NULL,
        sort_index INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (note_id) REFERENCES library_notes(id) ON DELETE CASCADE
      )
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_quiz_questions_note_order ON quiz_questions(note_id, sort_index ASC)',
    );
  }

  Future<void> _createFlashcardReviewSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS flashcard_review_state (
        flashcard_id TEXT PRIMARY KEY,
        note_id TEXT NOT NULL,
        due_at TEXT NOT NULL,
        interval_days INTEGER NOT NULL,
        ease_factor REAL NOT NULL,
        repetitions INTEGER NOT NULL,
        last_reviewed_at TEXT,
        last_rating TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (flashcard_id) REFERENCES flashcards(id) ON DELETE CASCADE,
        FOREIGN KEY (note_id) REFERENCES library_notes(id) ON DELETE CASCADE
      )
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_flashcard_review_due ON flashcard_review_state(due_at ASC)',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_flashcard_review_note ON flashcard_review_state(note_id)',
    );
  }

  Future<void> _createStudyEventSchema(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS study_events (
        id TEXT PRIMARY KEY,
        event_type TEXT NOT NULL,
        note_id TEXT,
        title TEXT NOT NULL,
        occurred_at TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        score INTEGER,
        total_questions INTEGER,
        rating TEXT,
        metadata_json TEXT NOT NULL
      )
    ''');
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_study_events_occurred_at ON study_events(occurred_at ASC)',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_study_events_type ON study_events(event_type, occurred_at ASC)',
    );
    await database.execute(
      'CREATE INDEX IF NOT EXISTS idx_study_events_note ON study_events(note_id, occurred_at ASC)',
    );
  }

  DatabaseFactory _resolveFactory() {
    if (kIsWeb) {
      throw UnsupportedError('StudyDatabase does not support web.');
    }
    if (Platform.isAndroid || Platform.isIOS) {
      return sqflite.databaseFactory;
    }
    sqfliteFfiInit();
    return databaseFactoryFfi;
  }

  Future<String> _resolveDatabasePath() async {
    final scope = await StorageScope.resolve();
    await _persistenceMigrator.claimLegacyDatabase(scope: scope);
    return scope.databasePath;
  }
}
