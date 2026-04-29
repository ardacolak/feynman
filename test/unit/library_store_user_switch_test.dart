import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_scope_coordinator.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/storage/local_persistence_migrator.dart';
import 'package:ogrenme_ui_clone/storage/study_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'storage_user.fallback_local_id': 'local_a',
      'user.local_a.library_seed_bootstrap_completed_v1': true,
      'user.local_b.library_seed_bootstrap_completed_v1': true,
    });
    await StorageUserScopeCoordinator.instance.dispose();
    await StudyDatabase.instance.close();
    await StorageUserSession.instance.resetForTesting();
    await LocalPersistenceMigrator.instance.resetForTesting();
    await LibraryStore.instance.resetScopedSession();
    final prefs = await SharedPreferences.getInstance();

    Future<void> resetScopedLibrary(String storageUserId) async {
      await prefs.setString('storage_user.fallback_local_id', storageUserId);
      await StorageUserSession.instance.resetForTesting();
      await LibraryStore.instance.resetScopedSession();
      await StudyDatabase.instance.deleteDatabaseFile();
    }

    await resetScopedLibrary('local_a');
    await resetScopedLibrary('local_b');
    await prefs.setString('storage_user.fallback_local_id', 'local_a');
    await StorageUserSession.instance.resetForTesting();
    await LocalPersistenceMigrator.instance.resetForTesting();
    await StudyDatabase.instance.close();
    await LibraryStore.instance.resetScopedSession();
  });

  test('keeps prior user notes and isolates runtime state after user switch',
      () async {
    final prefs = await SharedPreferences.getInstance();

    await LibraryStore.instance.ensureInitialized();
    expect(LibraryStore.instance.works, isEmpty);

    final userANote = await LibraryStore.instance.addGeneratedWork(
      title: 'User A note',
      source: 'Custom text',
      seedText: 'A body',
    );
    expect(
      LibraryStore.instance.works.map((work) => work.title),
      contains('User A note'),
    );

    await prefs.setString('storage_user.fallback_local_id', 'local_b');
    await StorageUserSession.instance.resetForTesting();
    await StorageUserScopeCoordinator.instance.waitForIdle();
    await LibraryStore.instance.resetScopedSession();
    await LibraryStore.instance.ensureInitialized();

    expect(
      LibraryStore.instance.works.map((work) => work.title),
      isNot(contains('User A note')),
    );

    final userBNote = await LibraryStore.instance.addGeneratedWork(
      title: 'User B note',
      source: 'Custom text',
      seedText: 'B body',
    );
    expect(
      LibraryStore.instance.works.map((work) => work.title),
      contains('User B note'),
    );
    expect(userBNote.id, isNot(userANote.id));

    await prefs.setString('storage_user.fallback_local_id', 'local_a');
    await StorageUserSession.instance.resetForTesting();
    await StorageUserScopeCoordinator.instance.waitForIdle();
    await LibraryStore.instance.resetScopedSession();
    await LibraryStore.instance.ensureInitialized();

    final titles =
        LibraryStore.instance.works.map((work) => work.title).toList();
    expect(titles, contains('User A note'));
    expect(titles, isNot(contains('User B note')));
  });
}
