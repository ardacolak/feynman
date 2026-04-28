import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenme_ui_clone/features/auth/application/storage_user_session.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await StorageUserSession.instance.resetForTesting();
  });

  test('lazy migrates legacy global values into the current user namespace',
      () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'storage_user.fallback_local_id': 'local_test_user',
      'ai_quota.total': 4,
    });
    await StorageUserSession.instance.resetForTesting();

    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );

    final value = await scoped.getInt('ai_quota.total');

    expect(value, 4);
    expect(prefs.getInt('ai_quota.total'), 4);
    expect(prefs.getInt('user.local_test_user.ai_quota.total'), 4);
  });

  test('isolates values across different storage user namespaces', () async {
    SharedPreferences.setMockInitialValues(const <String, Object>{
      'storage_user.fallback_local_id': 'local_a',
    });
    await StorageUserSession.instance.resetForTesting();

    final prefs = await SharedPreferences.getInstance();
    final scopedA = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    await scopedA.setString('sample.key', 'value-a');

    await prefs.setString('storage_user.fallback_local_id', 'local_b');
    await StorageUserSession.instance.resetForTesting();
    final scopedB = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );

    expect(await scopedB.getString('sample.key'), isNull);
    expect(prefs.getString('user.local_a.sample.key'), 'value-a');
  });
}
