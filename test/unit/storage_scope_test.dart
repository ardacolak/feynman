import 'package:flutter_test/flutter_test.dart';

import 'package:ogrenme_ui_clone/storage/storage_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('changes db namespace and prefs prefix when storage user changes',
      () async {
    final first = await StorageScope.resolve(storageUserId: 'user_a');
    final second = await StorageScope.resolve(storageUserId: 'user_b');

    expect(first.databasePath, isNot(second.databasePath));
    expect(first.prefsPrefix, 'user.user_a.');
    expect(second.prefsPrefix, 'user.user_b.');
  });
}
