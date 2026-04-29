import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';
import 'package:ogrenme_ui_clone/storage/study_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ogrenme_ui_clone/storage/user_scoped_preferences.dart';

import '../support/test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LibraryFolderService', () {
    test('migrates legacy folder prefs into SQLite without deleting prefs',
        () async {
      await prepareTestPrefs(
        values: <String, Object>{
          'library_custom_folders_v1': <String>[
            'Math',
            'Physics',
            'All Notes',
            'math',
          ],
          'library_selected_folder_v1':
              LibraryFolderService.legacyFolderId('Physics'),
        },
      );

      final folders = await LibraryFolderService.loadCustomFolders();
      final storedFolders = await StudyRepository.instance.loadLibraryFolders();
      final selectedFolderId =
          await LibraryFolderService.loadSelectedFolderId();

      expect(
          folders.map((folder) => folder.name),
          orderedEquals(<String>[
            'Math',
            'Physics',
          ]));
      expect(
          folders.map((folder) => folder.id),
          orderedEquals(<String>[
            LibraryFolderService.legacyFolderId('Math'),
            LibraryFolderService.legacyFolderId('Physics'),
          ]));
      expect(
        storedFolders.map((folder) => folder['name']),
        orderedEquals(<String>['Math', 'Physics']),
      );
      expect(
        selectedFolderId,
        LibraryFolderService.legacyFolderId('Physics'),
      );

      final prefs = await SharedPreferences.getInstance();
      final scoped = await UserScopedPreferences.forCurrentUser(
        preferences: prefs,
      );
      expect(
        await scoped.getStringList('library_custom_folders_v1'),
        isNotNull,
      );
    });

    test('rename keeps the same stable folder id', () async {
      await prepareTestPrefs();
      final createdAt = DateTime.utc(2026, 3, 1, 12);
      await LibraryFolderService.saveCustomFolders(<PersistedLibraryFolder>[
        PersistedLibraryFolder(
          id: 'folder_math',
          name: 'Math',
          createdAt: createdAt,
        ),
      ]);

      final renamed = await LibraryFolderService.renameFolder(
        id: 'folder_math',
        toName: 'Physics',
      );
      final folders = await LibraryFolderService.loadCustomFolders();

      expect(renamed, isTrue);
      expect(folders, hasLength(1));
      expect(folders.single.id, 'folder_math');
      expect(folders.single.name, 'Physics');
      expect(folders.single.createdAt, createdAt);
    });
  });
}
