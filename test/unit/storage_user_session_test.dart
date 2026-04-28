import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await StorageUserSession.instance.resetForTesting();
  });

  test('reuses the same local fallback id across restarts', () async {
    final prefs = await SharedPreferences.getInstance();

    final firstSession = StorageUserSession(
      preferences: prefs,
      localIdFactory: () => 'local_first_id',
    );
    final first = await firstSession.snapshot();

    final secondSession = StorageUserSession(
      preferences: prefs,
      localIdFactory: () => 'local_second_id',
    );
    final second = await secondSession.snapshot();

    expect(first.currentStorageUserId, 'local_first_id');
    expect(first.guestLocalFallbackId, 'local_first_id');
    expect(second.currentStorageUserId, 'local_first_id');
    expect(second.guestLocalFallbackId, 'local_first_id');
    expect(second.isSignedIn, isFalse);
  });

  test('uses firebase uid when a firebase user exists', () async {
    final prefs = await SharedPreferences.getInstance();
    final session = StorageUserSession(
      preferences: prefs,
      firebaseUidResolver: () => 'firebase_user_123',
      anonymousResolver: () => false,
    );

    final snapshot = await session.snapshot();

    expect(snapshot.currentStorageUserId, 'firebase_user_123');
    expect(snapshot.firebaseUid, 'firebase_user_123');
    expect(snapshot.isSignedIn, isTrue);
    expect(snapshot.isAnonymous, isFalse);
  });

  test('tracks anonymous firebase users without exposing them as signed in',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final session = StorageUserSession(
      preferences: prefs,
      firebaseUidResolver: () => 'anon_uid_456',
      anonymousResolver: () => true,
    );

    final snapshot = await session.snapshot();

    expect(snapshot.currentStorageUserId, 'anon_uid_456');
    expect(snapshot.firebaseUid, 'anon_uid_456');
    expect(snapshot.isAnonymous, isTrue);
    expect(snapshot.isSignedIn, isFalse);
  });

  test('flags migration when the resolved storage owner changes', () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'storage_user.last_resolved_storage_user_id': 'local_old_owner',
    });
    await StorageUserSession.instance.resetForTesting();
    final prefs = await SharedPreferences.getInstance();
    final session = StorageUserSession(
      preferences: prefs,
      firebaseUidResolver: () => 'firebase_user_789',
      anonymousResolver: () => false,
    );

    final snapshot = await session.snapshot();

    expect(snapshot.migrationRequired, isTrue);
    expect(snapshot.currentStorageUserId, 'firebase_user_789');
  });
}
