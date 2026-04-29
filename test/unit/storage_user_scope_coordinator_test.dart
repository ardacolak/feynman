import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_scope_coordinator.dart';
import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resets scoped caches only when the storage user id changes', () async {
    final controller = StreamController<StorageUserSnapshot>();
    var resetCalls = 0;
    final coordinator = StorageUserScopeCoordinator(
      snapshotStreamFactory: () => controller.stream,
      onStorageUserChanged: () async {
        resetCalls += 1;
      },
    );

    coordinator.start();

    controller.add(
      const StorageUserSnapshot(
        currentStorageUserId: 'user_a',
        firebaseUid: null,
        isAnonymous: false,
        isSignedIn: false,
        migrationRequired: false,
        guestLocalFallbackId: 'user_a',
      ),
    );
    controller.add(
      const StorageUserSnapshot(
        currentStorageUserId: 'user_a',
        firebaseUid: null,
        isAnonymous: false,
        isSignedIn: false,
        migrationRequired: false,
        guestLocalFallbackId: 'user_a',
      ),
    );
    controller.add(
      const StorageUserSnapshot(
        currentStorageUserId: 'user_b',
        firebaseUid: 'user_b',
        isAnonymous: false,
        isSignedIn: true,
        migrationRequired: true,
        guestLocalFallbackId: 'user_a',
      ),
    );
    controller.add(
      const StorageUserSnapshot(
        currentStorageUserId: 'user_b',
        firebaseUid: 'user_b',
        isAnonymous: false,
        isSignedIn: true,
        migrationRequired: false,
        guestLocalFallbackId: 'user_a',
      ),
    );
    controller.add(
      const StorageUserSnapshot(
        currentStorageUserId: 'user_c',
        firebaseUid: 'user_c',
        isAnonymous: false,
        isSignedIn: true,
        migrationRequired: true,
        guestLocalFallbackId: 'user_a',
      ),
    );

    await Future<void>.delayed(Duration.zero);
    await coordinator.waitForIdle();

    expect(resetCalls, 2);

    await controller.close();
    await coordinator.dispose();
  });
}
