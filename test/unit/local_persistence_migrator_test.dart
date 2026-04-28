import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ogrenme_ui_clone/storage/local_persistence_migrator.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late String legacyPath;
  late String scopedPath;

  setUp(() async {
    sqfliteFfiInit();
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tempDir = Directory.systemTemp.createTempSync(
      'local_persistence_migrator_test',
    );
    legacyPath = p.join(tempDir.path, 'feynman_ai.sqlite');
    scopedPath =
        p.join(tempDir.path, 'user_data', 'local_a', 'feynman_ai.sqlite');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('copies a legacy database into a scoped database without losing data',
      () async {
    final legacyDatabase = StudyDatabase(
      databasePath: legacyPath,
      databaseFactory: databaseFactoryFfi,
    );
    final legacyRepository = StudyRepository(database: legacyDatabase);
    await legacyRepository.insertLibraryNote(
      <String, Object?>{
        'id': 'note_1',
        'title': 'Legacy Note',
        'dateTime': DateTime.utc(2026, 3, 8, 12).toIso8601String(),
        'thumbnailType': 'book',
        'playable': true,
        'folderId': 'all_notes',
        'source': 'Custom text',
        'transcript': 'Legacy transcript',
        'editableBody': 'Legacy body',
        'summary': 'Legacy summary',
        'keyPoints': const <String>['Legacy point'],
        'sourceMetadata': const <String, String>{},
        'citations': const <Object>[],
      },
    );
    await legacyDatabase.close();

    final prefs = await SharedPreferences.getInstance();
    final migrator = LocalPersistenceMigrator(preferences: prefs);

    final migrated = await migrator.claimDatabase(
      sourceDatabasePath: legacyPath,
      targetDatabasePath: scopedPath,
      successMarkerKey: 'storage.db_migration.local_a',
    );

    final scopedDatabase = StudyDatabase(
      databasePath: scopedPath,
      databaseFactory: databaseFactoryFfi,
    );
    final scopedRepository = StudyRepository(database: scopedDatabase);
    final notes = await scopedRepository.loadLibraryNotes();
    await scopedDatabase.close();

    expect(migrated, isTrue);
    expect(notes, hasLength(1));
    expect(notes.single['title'], 'Legacy Note');
  });

  test('migration is idempotent once the scoped database exists', () async {
    final prefs = await SharedPreferences.getInstance();
    final migrator = LocalPersistenceMigrator(preferences: prefs);
    final legacyFile = File(legacyPath);
    legacyFile.createSync(recursive: true);
    legacyFile.writeAsStringSync('legacy-db');

    final first = await migrator.claimDatabase(
      sourceDatabasePath: legacyPath,
      targetDatabasePath: scopedPath,
      successMarkerKey: 'storage.db_migration.local_a',
    );
    final second = await migrator.claimDatabase(
      sourceDatabasePath: legacyPath,
      targetDatabasePath: scopedPath,
      successMarkerKey: 'storage.db_migration.local_a',
    );

    expect(first, isTrue);
    expect(second, isFalse);
    expect(File(scopedPath).existsSync(), isTrue);
  });
}
