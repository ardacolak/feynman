import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_library_sync_service.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_user_profile_service.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late StudyDatabase database;
  late StudyRepository repository;
  late FakeFirebaseFirestore firestore;
  late FirestoreLibrarySyncService service;

  setUp(() async {
    sqfliteFfiInit();
    tempDir =
        await Directory.systemTemp.createTemp('firestore_library_sync_service');
    database = StudyDatabase(
      databasePath: p.join(tempDir.path, 'study.sqlite'),
      databaseFactory: databaseFactoryFfi,
    );
    repository = StudyRepository(database: database);
    firestore = FakeFirebaseFirestore();
    service = FirestoreLibrarySyncService(
      firestore: firestore,
      repository: repository,
      userProfileService: FirestoreUserProfileService(firestore: firestore),
      debounceDuration: Duration.zero,
      libraryRefresh: () async {},
      folderRefresh: () {},
    );
  });

  tearDown(() async {
    await service.dispose();
    await database.deleteDatabaseFile();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('enables sync only for signed-in non-anonymous users', () async {
    await repository
        .insertLibraryNote(_localNote(id: 'note_1', title: 'Local'));

    await service.handleStorageSnapshot(_anonymousSnapshot('anon_1'));
    await _drainSync(service);

    final anonymousNotes = await firestore
        .collection('users')
        .doc('anon_1')
        .collection('notes')
        .get();
    expect(anonymousNotes.docs, isEmpty);

    await service.handleStorageSnapshot(_signedInSnapshot('user_1'));
    await _drainSync(service);

    final syncedNotes = await firestore
        .collection('users')
        .doc('user_1')
        .collection('notes')
        .get();
    expect(syncedNotes.docs, hasLength(1));
    expect(syncedNotes.docs.single.data()['title'], 'Local');
  });

  test('pushes a local note to Firestore', () async {
    await repository.insertLibraryNote(
      _localNote(id: 'note_push', title: 'Push me'),
    );

    await service.handleStorageSnapshot(_signedInSnapshot('user_push'));
    await _drainSync(service);

    final snapshot = await firestore
        .collection('users')
        .doc('user_push')
        .collection('notes')
        .doc('note_push')
        .get();
    expect(snapshot.exists, isTrue);
    expect(snapshot.data()?['title'], 'Push me');

    final local = await repository.loadLibraryNotesForSync();
    expect(local.single['syncStatus'], 'synced');
  });

  test('pushes a local folder to Firestore', () async {
    final timestamp = DateTime.utc(2026, 1, 1).toIso8601String();
    await repository.replaceLibraryFolders(
      <Map<String, Object?>>[
        <String, Object?>{
          'id': 'folder_math',
          'name': 'Math',
          'createdAt': timestamp,
          'updatedAt': timestamp,
        },
      ],
    );

    await service.handleStorageSnapshot(_signedInSnapshot('user_folder'));
    await _drainSync(service);

    final snapshot = await firestore
        .collection('users')
        .doc('user_folder')
        .collection('folders')
        .doc('folder_math')
        .get();
    expect(snapshot.exists, isTrue);
    expect(snapshot.data()?['name'], 'Math');
  });

  test('pulls a remote note into the local repository', () async {
    await firestore
        .collection('users')
        .doc('user_pull')
        .collection('notes')
        .doc('note_remote')
        .set(
          _remoteNote(title: 'Remote note'),
        );

    await service.handleStorageSnapshot(_signedInSnapshot('user_pull'));
    await _drainSync(service);

    final notes = await repository.loadLibraryNotes();
    expect(notes, hasLength(1));
    expect(notes.single['title'], 'Remote note');
    expect(notes.single['syncStatus'], 'synced');
  });

  test('prefers the local note when local and remote versions conflict',
      () async {
    await repository.insertLibraryNote(
      _localNote(id: 'note_conflict', title: 'Initial local'),
    );

    await service.handleStorageSnapshot(_signedInSnapshot('user_conflict'));
    await _drainSync(service);

    await firestore
        .collection('users')
        .doc('user_conflict')
        .collection('notes')
        .doc('note_conflict')
        .set(
          _remoteNote(
            id: 'note_conflict',
            title: 'Remote edit',
            updatedAt: DateTime.utc(2026, 1, 1, 0, 5),
          ),
          SetOptions(merge: true),
        );

    await repository.updateLibraryNote(
      _localNote(id: 'note_conflict', title: 'Local wins'),
    );

    await service.handleStorageSnapshot(_signedInSnapshot('user_conflict'));
    await _drainSync(service);

    final remote = await firestore
        .collection('users')
        .doc('user_conflict')
        .collection('notes')
        .doc('note_conflict')
        .get();
    expect(remote.data()?['title'], 'Local wins');

    final local = await repository.loadLibraryNotesForSync();
    expect(local.single['title'], 'Local wins');
    expect(local.single['syncStatus'], 'synced');
  });

  test('keeps user A data invisible to user B sync', () async {
    await firestore
        .collection('users')
        .doc('user_a')
        .collection('notes')
        .doc('note_a')
        .set(_remoteNote(id: 'note_a', title: 'User A note'));

    await service.handleStorageSnapshot(_signedInSnapshot('user_b'));
    await _drainSync(service);

    final localNotes = await repository.loadLibraryNotes();
    expect(localNotes, isEmpty);

    final userBNotes = await firestore
        .collection('users')
        .doc('user_b')
        .collection('notes')
        .get();
    expect(userBNotes.docs, isEmpty);
  });

  test(
      'marks sync as failed and preserves local data when Firestore load fails',
      () async {
    await repository.insertLibraryNote(
      _localNote(id: 'note_failed', title: 'Offline safe'),
    );

    service = FirestoreLibrarySyncService(
      firestore: firestore,
      repository: repository,
      userProfileService: FirestoreUserProfileService(firestore: firestore),
      debounceDuration: Duration.zero,
      libraryRefresh: () async {},
      folderRefresh: () {},
      remoteCollectionsLoader: (_) async {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          message: 'offline',
        );
      },
    );

    await service.handleStorageSnapshot(_signedInSnapshot('user_failed'));
    await _drainSync(service);

    final localNotes = await repository.loadLibraryNotes();
    final syncRows = await repository.loadLibraryNotesForSync();
    expect(localNotes, hasLength(1));
    expect(localNotes.single['title'], 'Offline safe');
    expect(syncRows.single['syncStatus'], 'failed');
  });
}

Future<void> _drainSync(FirestoreLibrarySyncService service) async {
  await Future<void>.delayed(const Duration(milliseconds: 25));
  await service.waitForIdle();
  await Future<void>.delayed(const Duration(milliseconds: 25));
}

StorageUserSnapshot _signedInSnapshot(String uid) {
  return StorageUserSnapshot(
    currentStorageUserId: uid,
    firebaseUid: uid,
    isAnonymous: false,
    isSignedIn: true,
    migrationRequired: false,
    guestLocalFallbackId: 'local_guest',
  );
}

StorageUserSnapshot _anonymousSnapshot(String uid) {
  return StorageUserSnapshot(
    currentStorageUserId: uid,
    firebaseUid: uid,
    isAnonymous: true,
    isSignedIn: false,
    migrationRequired: false,
    guestLocalFallbackId: 'local_guest',
  );
}

Map<String, Object?> _localNote({
  required String id,
  required String title,
}) {
  final timestamp = DateTime.utc(2026, 1, 1).toIso8601String();
  return <String, Object?>{
    'id': id,
    'sourceArtifactId': null,
    'generationRecordId': null,
    'title': title,
    'dateTime': timestamp,
    'thumbnailType': 'book',
    'playable': true,
    'folderId': 'all_notes',
    'source': 'Generated',
    'transcript': 'Transcript',
    'editableBody': 'Body',
    'summary': 'Summary',
    'keyPoints': const <String>['One'],
    'sourceMetadata': const <String, String>{'kind': 'local'},
    'citations': const <Map<String, Object?>>[
      <String, Object?>{'label': 'Local', 'snippet': 'Snippet'},
    ],
    'createdAt': timestamp,
    'updatedAt': timestamp,
  };
}

Map<String, Object?> _remoteNote({
  String id = 'note_remote',
  required String title,
  DateTime? updatedAt,
}) {
  final createdAt = DateTime.utc(2026, 1, 1);
  final changedAt = updatedAt ?? createdAt;
  return <String, Object?>{
    'id': id,
    'title': title,
    'dateTime': createdAt.toIso8601String(),
    'thumbnailType': 'book',
    'playable': true,
    'folderId': 'all_notes',
    'source': 'Generated',
    'transcript': 'Transcript',
    'editableBody': 'Body',
    'summary': 'Summary',
    'keyPoints': const <String>['One'],
    'sourceMetadata': const <String, String>{'kind': 'remote'},
    'citations': const <Map<String, Object?>>[
      <String, Object?>{'label': 'Remote', 'snippet': 'Snippet'},
    ],
    'positionIndex': 0,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(changedAt),
    'deletedAt': null,
  };
}
