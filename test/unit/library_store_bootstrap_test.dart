import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('seed bootstrap runs once and does not reseed an empty library later',
      () async {
    await prepareTestPrefs();

    await LibraryStore.instance.ensureInitialized();
    expect(libraryWorksNotifier.value, isNotEmpty);

    final seededIds = libraryWorksNotifier.value
        .map((work) => work.id)
        .toList(growable: false);
    for (final id in seededIds) {
      await LibraryStore.instance.deleteWork(id);
    }

    expect(libraryWorksNotifier.value, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    final scoped = await UserScopedPreferences.forCurrentUser(
      preferences: prefs,
    );
    expect(
      await scoped.getBool('library_seed_bootstrap_completed_v1'),
      isTrue,
    );

    await LibraryStore.instance.resetForTesting();
    await scoped.setBool('library_seed_bootstrap_completed_v1', true);

    await LibraryStore.instance.ensureInitialized();
    expect(libraryWorksNotifier.value, isEmpty);
  });
}
