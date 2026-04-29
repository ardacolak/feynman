import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_cache_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/features/progress/data/study_room_progress_store.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/generation_access_service.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';

class StorageUserScopeCoordinator {
  StorageUserScopeCoordinator({
    Stream<StorageUserSnapshot> Function()? snapshotStreamFactory,
    Future<void> Function()? onStorageUserChanged,
  })  : _snapshotStreamFactory = snapshotStreamFactory ??
            StorageUserSession.instance.storageStateChanges,
        _onStorageUserChanged =
            onStorageUserChanged ?? _defaultOnStorageUserChanged;

  static final StorageUserScopeCoordinator instance =
      StorageUserScopeCoordinator();

  final Stream<StorageUserSnapshot> Function() _snapshotStreamFactory;
  final Future<void> Function() _onStorageUserChanged;

  StreamSubscription<StorageUserSnapshot>? _subscription;
  Future<void> _pendingWork = Future<void>.value();
  String? _lastStorageUserId;

  void start() {
    if (_subscription != null) return;
    _subscription = _snapshotStreamFactory().listen(_handleSnapshot);
  }

  void _handleSnapshot(StorageUserSnapshot snapshot) {
    final previousStorageUserId = _lastStorageUserId;
    _lastStorageUserId = snapshot.currentStorageUserId;
    if (previousStorageUserId == null ||
        previousStorageUserId == snapshot.currentStorageUserId) {
      return;
    }

    _pendingWork = _pendingWork.then((_) async {
      try {
        await _onStorageUserChanged();
      } catch (error, stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'storage scope coordinator',
            context: ErrorDescription(
              'while resetting scoped caches after a storage user change',
            ),
          ),
        );
      }
    });
  }

  static Future<void> _defaultOnStorageUserChanged() async {
    await FocusSessionController.instance.resetScopedSession();
    ProgressTracker.instance.resetScopedSession();
    await StudyRoomProgressStore.instance.resetScopedSession();
    await GenerationAccessService.instance.resetScopedSession();
    AiQuotaLocalDatasource.instance.resetScopedSession();
    AiCacheDatasource.instance.clear();
    await StudyDatabase.instance.close();
    await LibraryStore.instance.resetScopedSession();
  }

  @visibleForTesting
  Future<void> waitForIdle() => _pendingWork;

  @visibleForTesting
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    _lastStorageUserId = null;
    _pendingWork = Future<void>.value();
  }
}
