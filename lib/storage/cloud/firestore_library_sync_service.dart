import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:ogrenme_ui_clone/features/auth/application/auth_service.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_paths.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_sync_bus.dart';
import 'package:ogrenme_ui_clone/storage/cloud/firestore_user_profile_service.dart';
import 'package:ogrenme_ui_clone/storage/local_persistence_migrator.dart';
import 'package:ogrenme_ui_clone/storage/storage_scope.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';
import 'package:ogrenme_ui_clone/storage/cloud/sync_metadata.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';

class FirestoreLibrarySyncService {
  FirestoreLibrarySyncService({
    FirebaseFirestore? firestore,
    StudyRepository? repository,
    FirestoreUserProfileService? userProfileService,
    AuthService? authService,
    Stream<StorageUserSnapshot> Function()? snapshotStreamFactory,
    FirestoreUserProfile? Function()? currentUserProfileResolver,
    Duration debounceDuration = const Duration(milliseconds: 1200),
    DateTime Function()? now,
    Future<void> Function()? libraryRefresh,
    VoidCallback? folderRefresh,
    FirestoreSyncBus? syncBus,
    Future<FirestoreRemoteCollections> Function(String uid)?
        remoteCollectionsLoader,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _repositoryOverride = repository,
        _userProfileService =
            userProfileService ?? FirestoreUserProfileService.instance,
        _authService = authService ?? AuthService.instance,
        _snapshotStreamFactory = snapshotStreamFactory ??
            StorageUserSession.instance.storageStateChanges,
        _currentUserProfileResolver = currentUserProfileResolver,
        _debounceDuration = debounceDuration,
        _now = now ?? DateTime.now,
        _libraryRefresh =
            libraryRefresh ?? LibraryStore.instance.refreshFromRepository,
        _folderRefresh =
            folderRefresh ?? LibraryFolderService.notifyFoldersChanged,
        _syncBus = syncBus ?? FirestoreSyncBus.instance,
        _remoteCollectionsLoader = remoteCollectionsLoader;

  static final FirestoreLibrarySyncService instance =
      FirestoreLibrarySyncService();

  final FirebaseFirestore _firestore;
  final StudyRepository? _repositoryOverride;
  final FirestoreUserProfileService _userProfileService;
  final AuthService _authService;
  final Stream<StorageUserSnapshot> Function() _snapshotStreamFactory;
  final FirestoreUserProfile? Function()? _currentUserProfileResolver;
  final Duration _debounceDuration;
  final DateTime Function() _now;
  final Future<void> Function() _libraryRefresh;
  final VoidCallback _folderRefresh;
  final FirestoreSyncBus _syncBus;
  final Future<FirestoreRemoteCollections> Function(String uid)?
      _remoteCollectionsLoader;

  StreamSubscription<StorageUserSnapshot>? _snapshotSubscription;
  StreamSubscription<void>? _localMutationSubscription;
  Timer? _debounceTimer;
  Future<void> _syncQueue = Future<void>.value();
  StorageUserSnapshot? _latestSnapshot;

  void start() {
    if (_snapshotSubscription != null) return;
    _snapshotSubscription = _snapshotStreamFactory().listen(
      (snapshot) {
        unawaited(handleStorageSnapshot(snapshot));
      },
    );
    _localMutationSubscription = _syncBus.localMutations.listen((_) {
      scheduleSync();
    });
  }

  @visibleForTesting
  Future<void> dispose() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    await _snapshotSubscription?.cancel();
    await _localMutationSubscription?.cancel();
    _snapshotSubscription = null;
    _localMutationSubscription = null;
    _latestSnapshot = null;
    _syncQueue = Future<void>.value();
  }

  @visibleForTesting
  Future<void> waitForIdle() => _syncQueue;

  @visibleForTesting
  Future<void> handleStorageSnapshot(StorageUserSnapshot snapshot) async {
    _latestSnapshot = snapshot;
    await _upsertProfileIfAvailable(snapshot);
    if (!snapshot.isSignedIn) {
      _debounceTimer?.cancel();
      _debounceTimer = null;
      return;
    }
    scheduleSync(delay: Duration.zero);
  }

  void scheduleSync({Duration? delay}) {
    final snapshot = _latestSnapshot;
    if (snapshot == null || !snapshot.isSignedIn) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay ?? _debounceDuration, () {
      final queuedSnapshot = _latestSnapshot;
      if (queuedSnapshot == null || !queuedSnapshot.isSignedIn) return;
      _syncQueue = _syncQueue.then((_) => _performSync(queuedSnapshot));
    });
  }

  Future<void> _upsertProfileIfAvailable(StorageUserSnapshot snapshot) async {
    final uid = snapshot.firebaseUid;
    if (uid == null || uid.isEmpty) return;

    final profile = _currentUserProfileResolver?.call() ??
        _resolveProfileFromAuth() ??
        FirestoreUserProfile(
          uid: uid,
          isAnonymous: snapshot.isAnonymous,
        );
    try {
      await _userProfileService.upsertProfile(profile);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'firestore profile sync',
          context: ErrorDescription(
            'while upserting the authenticated user profile',
          ),
        ),
      );
    }
  }

  FirestoreUserProfile? _resolveProfileFromAuth() {
    final user = _authService.currentFirebaseUser;
    if (user == null) return null;
    return FirestoreUserProfile.fromFirebaseUser(user);
  }

  Future<void> _performSync(StorageUserSnapshot snapshot) async {
    final uid = snapshot.firebaseUid;
    if (uid == null || uid.isEmpty || !snapshot.isSignedIn) return;

    final scopedRepositoryHandle = await _repositoryForSnapshot(snapshot);
    try {
      final repository = scopedRepositoryHandle.repository;
      final remoteCollections = await (_remoteCollectionsLoader?.call(uid) ??
          _loadRemoteCollections(uid));
      final remoteFolderDocs = remoteCollections.folders;
      final foldersChanged = await _syncFolders(
        repository,
        uid,
        remoteFolderDocs.docs,
      );

      final remoteNoteDocs = remoteCollections.notes;
      final notesChanged = await _syncNotes(
        repository,
        uid,
        remoteNoteDocs.docs,
      );

      if (foldersChanged) {
        _folderRefresh();
      }
      if (notesChanged) {
        await _libraryRefresh();
      }
    } catch (error, stackTrace) {
      await scopedRepositoryHandle.repository.markAllLibraryNotesSyncFailed();
      await scopedRepositoryHandle.repository.markAllLibraryFoldersSyncFailed();
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'firestore library sync',
          context: ErrorDescription(
            'while synchronizing note and folder data with Firestore',
          ),
        ),
      );
      scheduleSync(delay: const Duration(seconds: 20));
    } finally {
      await scopedRepositoryHandle.close();
    }
  }

  Future<bool> _syncFolders(
    StudyRepository repository,
    String uid,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> remoteDocs,
  ) async {
    final localFolders =
        await repository.loadLibraryFolders(includeDeleted: true);
    final localById = <String, Map<String, Object?>>{
      for (final folder in localFolders)
        if ((folder['id']?.toString() ?? '').isNotEmpty)
          folder['id']!.toString(): folder,
    };
    final remoteById = <String, Map<String, Object?>>{
      for (final doc in remoteDocs) doc.id: _folderFromRemoteDoc(doc),
    };

    var remoteApplied = false;

    for (final entry in remoteById.entries) {
      final local = localById[entry.key];
      final remote = entry.value;
      if (local == null) {
        if (_isDeleted(remote)) continue;
        await repository.upsertLibraryFolderFromSync(
          <String, Object?>{
            ...remote,
            'lastSyncedAt': _now().toIso8601String(),
          },
        );
        remoteApplied = true;
        continue;
      }

      final localPending = _hasLocalChanges(local);
      final remoteChanged = _hasRemoteChanges(local, remote);
      if (localPending) {
        await _pushFolder(repository, uid, local);
        continue;
      }
      if (remoteChanged) {
        await repository.upsertLibraryFolderFromSync(
          <String, Object?>{
            ...remote,
            'lastSyncedAt': _now().toIso8601String(),
          },
        );
        remoteApplied = true;
      }
    }

    for (final local in localFolders) {
      final id = local['id']?.toString() ?? '';
      if (id.isEmpty || remoteById.containsKey(id)) continue;
      await _pushFolder(repository, uid, local);
    }

    return remoteApplied;
  }

  Future<bool> _syncNotes(
    StudyRepository repository,
    String uid,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> remoteDocs,
  ) async {
    final localNotes = await repository.loadLibraryNotesForSync();
    final localById = <String, Map<String, Object?>>{
      for (final note in localNotes)
        if ((note['id']?.toString() ?? '').isNotEmpty)
          note['id']!.toString(): note,
    };
    final sortedRemoteNotes = remoteDocs
        .map(_noteFromRemoteDoc)
        .toList(growable: false)
      ..sort(_compareNotesForPlacement);
    final remoteById = <String, Map<String, Object?>>{
      for (final note in sortedRemoteNotes)
        if ((note['id']?.toString() ?? '').isNotEmpty)
          note['id']!.toString(): note,
    };

    var remoteApplied = false;

    for (var index = 0; index < sortedRemoteNotes.length; index++) {
      final remote = sortedRemoteNotes[index];
      final id = remote['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final local = localById[id];
      if (local == null) {
        if (_isDeleted(remote)) continue;
        await repository.upsertLibraryNoteFromSync(
          <String, Object?>{
            ...remote,
            'lastSyncedAt': _now().toIso8601String(),
          },
          fallbackPositionIndex: index,
        );
        remoteApplied = true;
        continue;
      }

      final localPending = _hasLocalChanges(local);
      final remoteChanged = _hasRemoteChanges(local, remote);
      if (localPending) {
        await _pushNote(repository, uid, local);
        continue;
      }
      if (remoteChanged) {
        await repository.upsertLibraryNoteFromSync(
          <String, Object?>{
            ...remote,
            'lastSyncedAt': _now().toIso8601String(),
          },
          fallbackPositionIndex: index,
        );
        remoteApplied = true;
      }
    }

    for (final local in localNotes) {
      final id = local['id']?.toString() ?? '';
      if (id.isEmpty || remoteById.containsKey(id)) continue;
      await _pushNote(repository, uid, local);
    }

    return remoteApplied;
  }

  Future<void> _pushFolder(
    StudyRepository repository,
    String uid,
    Map<String, Object?> local,
  ) async {
    final localUpdatedAt =
        _parseDate(local['localUpdatedAt'] ?? local['updatedAt']) ?? _now();
    final deletedAt = _parseDate(local['deletedAt']);
    final remoteId =
        local['remoteId']?.toString() ?? local['id']?.toString() ?? '';
    if (remoteId.isEmpty) return;

    await FirestorePaths.folderDoc(_firestore, uid, remoteId).set(
      <String, Object?>{
        'id': local['id'],
        'name': local['name'],
        'createdAt': _timestampFor(
          _parseDate(local['createdAt']) ?? localUpdatedAt,
        ),
        'updatedAt': _timestampFor(localUpdatedAt),
        'deletedAt': deletedAt == null ? null : _timestampFor(deletedAt),
      },
      SetOptions(merge: true),
    );

    await repository.markLibraryFolderSynced(
      id: local['id']?.toString() ?? remoteId,
      remoteId: remoteId,
      localUpdatedAt: localUpdatedAt,
      remoteUpdatedAt: localUpdatedAt,
      lastSyncedAt: _now(),
      deletedAt: deletedAt,
    );
  }

  Future<void> _pushNote(
    StudyRepository repository,
    String uid,
    Map<String, Object?> local,
  ) async {
    final localUpdatedAt =
        _parseDate(local['localUpdatedAt'] ?? local['updatedAt']) ?? _now();
    final deletedAt = _parseDate(local['deletedAt']);
    final remoteId =
        local['remoteId']?.toString() ?? local['id']?.toString() ?? '';
    if (remoteId.isEmpty) return;

    await FirestorePaths.noteDoc(_firestore, uid, remoteId).set(
      <String, Object?>{
        'id': local['id'],
        'sourceArtifactId': local['sourceArtifactId'],
        'generationRecordId': local['generationRecordId'],
        'title': local['title'],
        'dateTime': local['dateTime'],
        'thumbnailType': local['thumbnailType'],
        'playable': local['playable'],
        'folderId': local['folderId'],
        'source': local['source'],
        'transcript': local['transcript'],
        'editableBody': local['editableBody'],
        'summary': local['summary'],
        'keyPoints': local['keyPoints'] ?? const <String>[],
        'sourceMetadata': local['sourceMetadata'] ?? const <String, String>{},
        'citations': local['citations'] ?? const <Object>[],
        'positionIndex': _decodeInt(local['positionIndex']) ?? 0,
        'createdAt': _timestampFor(
          _parseDate(local['createdAt']) ??
              _parseDate(local['dateTime']) ??
              localUpdatedAt,
        ),
        'updatedAt': _timestampFor(localUpdatedAt),
        'deletedAt': deletedAt == null ? null : _timestampFor(deletedAt),
      },
      SetOptions(merge: true),
    );

    await repository.markLibraryNoteSynced(
      id: local['id']?.toString() ?? remoteId,
      remoteId: remoteId,
      localUpdatedAt: localUpdatedAt,
      remoteUpdatedAt: localUpdatedAt,
      lastSyncedAt: _now(),
      deletedAt: deletedAt,
    );
  }

  Future<_ScopedRepositoryHandle> _repositoryForSnapshot(
    StorageUserSnapshot snapshot,
  ) async {
    final override = _repositoryOverride;
    if (override != null) {
      return _ScopedRepositoryHandle(repository: override);
    }

    final scope = await StorageScope.resolve(
      storageUserId: snapshot.currentStorageUserId,
    );
    await LocalPersistenceMigrator.instance.claimLegacyDatabase(scope: scope);
    final database = StudyDatabase(
      databasePath: scope.databasePath,
    );
    return _ScopedRepositoryHandle(
      repository: StudyRepository(database: database),
      database: database,
    );
  }

  Future<FirestoreRemoteCollections> _loadRemoteCollections(String uid) async {
    final folders = await FirestorePaths.foldersCollection(
      _firestore,
      uid,
    ).get();
    final notes = await FirestorePaths.notesCollection(
      _firestore,
      uid,
    ).get();
    return FirestoreRemoteCollections(
      folders: folders,
      notes: notes,
    );
  }

  Map<String, Object?> _folderFromRemoteDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return <String, Object?>{
      'id': data['id']?.toString() ?? doc.id,
      'remoteId': doc.id,
      'name': data['name']?.toString() ?? '',
      'createdAt': _parseTimestamp(data['createdAt'])?.toIso8601String(),
      'updatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'localUpdatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'remoteUpdatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'deletedAt': _parseTimestamp(data['deletedAt'])?.toIso8601String(),
    };
  }

  Map<String, Object?> _noteFromRemoteDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return <String, Object?>{
      'id': data['id']?.toString() ?? doc.id,
      'remoteId': doc.id,
      'sourceArtifactId': data['sourceArtifactId']?.toString(),
      'generationRecordId': data['generationRecordId']?.toString(),
      'title': data['title']?.toString() ?? 'Untitled note',
      'dateTime': data['dateTime']?.toString() ?? _now().toIso8601String(),
      'thumbnailType': data['thumbnailType']?.toString() ?? 'book',
      'playable': data['playable'] is bool ? data['playable'] as bool : true,
      'folderId': data['folderId']?.toString() ?? LibraryStore.allNotesId,
      'source': data['source']?.toString() ?? 'Generated',
      'transcript': data['transcript']?.toString() ?? '',
      'editableBody': data['editableBody']?.toString() ?? '',
      'summary': data['summary']?.toString() ?? '',
      'keyPoints': _stringList(data['keyPoints']),
      'sourceMetadata': _stringMap(data['sourceMetadata']),
      'citations': _mapList(data['citations']),
      'positionIndex': _decodeInt(data['positionIndex']) ?? 0,
      'createdAt': _parseTimestamp(data['createdAt'])?.toIso8601String(),
      'updatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'localUpdatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'remoteUpdatedAt': _parseTimestamp(data['updatedAt'])?.toIso8601String(),
      'deletedAt': _parseTimestamp(data['deletedAt'])?.toIso8601String(),
    };
  }

  bool _hasLocalChanges(Map<String, Object?> local) {
    final status = syncStatusFromRaw(local['syncStatus']);
    if (status == SyncStatus.pending ||
        status == SyncStatus.failed ||
        status == SyncStatus.conflict) {
      return true;
    }
    final localUpdatedAt =
        _parseDate(local['localUpdatedAt'] ?? local['updatedAt']);
    final lastSyncedAt = _parseDate(local['lastSyncedAt']);
    if (localUpdatedAt == null) return false;
    if (lastSyncedAt == null) return true;
    return localUpdatedAt.isAfter(lastSyncedAt);
  }

  bool _hasRemoteChanges(
    Map<String, Object?> local,
    Map<String, Object?> remote,
  ) {
    final remoteUpdatedAt =
        _parseDate(remote['remoteUpdatedAt'] ?? remote['updatedAt']);
    final knownRemoteUpdatedAt = _parseDate(local['remoteUpdatedAt']);
    if (remoteUpdatedAt == null) return false;
    if (knownRemoteUpdatedAt == null) return true;
    return remoteUpdatedAt.compareTo(knownRemoteUpdatedAt) != 0;
  }

  bool _isDeleted(Map<String, Object?> entity) {
    return _parseDate(entity['deletedAt']) != null;
  }

  int _compareNotesForPlacement(
    Map<String, Object?> left,
    Map<String, Object?> right,
  ) {
    final leftPosition = _decodeInt(left['positionIndex']) ?? 0;
    final rightPosition = _decodeInt(right['positionIndex']) ?? 0;
    final positionCompare = leftPosition.compareTo(rightPosition);
    if (positionCompare != 0) return positionCompare;

    final leftUpdated = _parseDate(left['remoteUpdatedAt']) ?? _now();
    final rightUpdated = _parseDate(right['remoteUpdatedAt']) ?? _now();
    return leftUpdated.compareTo(rightUpdated);
  }

  Timestamp _timestampFor(DateTime value) => Timestamp.fromDate(value.toUtc());

  DateTime? _parseTimestamp(Object? raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate().toUtc();
    if (raw is DateTime) return raw.toUtc();
    return DateTime.tryParse(raw.toString())?.toUtc();
  }

  DateTime? _parseDate(Object? raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    return DateTime.tryParse(raw.toString());
  }

  int? _decodeInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '');
  }

  List<String> _stringList(Object? raw) {
    if (raw is! List) return const <String>[];
    return raw
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  Map<String, String> _stringMap(Object? raw) {
    if (raw is! Map) return const <String, String>{};
    return raw.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }

  List<Map<String, Object?>> _mapList(Object? raw) {
    if (raw is! List) return const <Map<String, Object?>>[];
    return raw
        .whereType<Map>()
        .map(
          (entry) => entry.map(
            (key, value) => MapEntry(key.toString(), value),
          ),
        )
        .toList(growable: false);
  }
}

class _ScopedRepositoryHandle {
  const _ScopedRepositoryHandle({
    required this.repository,
    this.database,
  });

  final StudyRepository repository;
  final StudyDatabase? database;

  Future<void> close() async {
    await database?.close();
  }
}

class FirestoreRemoteCollections {
  const FirestoreRemoteCollections({
    required this.folders,
    required this.notes,
  });

  final QuerySnapshot<Map<String, dynamic>> folders;
  final QuerySnapshot<Map<String, dynamic>> notes;
}
