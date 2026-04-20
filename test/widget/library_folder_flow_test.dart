import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';

import '../support/test_utils.dart';

LibraryWork _folderNote({
  required String id,
  required String title,
  required String folderId,
}) {
  return LibraryWork(
    id: id,
    title: title,
    dateTime: DateTime.utc(2026, 3, 9, 12),
    thumbnailType: WorkThumbnailType.book,
    playable: false,
    folderId: folderId,
    source: 'Widget Test',
    transcript: '$title transcript',
    editableBody: '$title body',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  installOverflowErrorFilter();

  setUp(() async {
    await prepareTestPrefs();
    await LibraryStore.instance.ensureInitialized();
  });

  testWidgets('renaming a selected folder keeps its notes visible in library', (
    tester,
  ) async {
    const folderId = 'folder_math';
    await LibraryFolderService.saveCustomFolders(<PersistedLibraryFolder>[
      PersistedLibraryFolder(
        id: folderId,
        name: 'Math',
        createdAt: DateTime.utc(2026, 3, 9),
      ),
    ]);
    await FolderPickerScreen.saveSelectedFolderId(folderId);
    libraryWorksNotifier.value = <LibraryWork>[
      _folderNote(
        id: 'note_vectors',
        title: 'Vectors',
        folderId: folderId,
      ),
      ...libraryWorksNotifier.value,
    ];

    final renamed = await LibraryFolderService.renameFolder(
      id: folderId,
      toName: 'Physics',
    );

    await pumpRoute(tester, const LibraryScreen());
    await advance(tester, 450);

    expect(renamed, isTrue);
    expect(
      find.descendant(
        of: find.byKey(const Key('libraryFolderFilterButton')),
        matching: find.text('Physics'),
      ),
      findsOneWidget,
    );
    expect(find.text('Vectors'), findsWidgets);
    expect(drainWidgetExceptions(tester), isEmpty);
  });

  testWidgets('deleting a folder moves its notes back to all notes', (
    tester,
  ) async {
    const folderId = 'folder_biology';
    await LibraryFolderService.saveCustomFolders(<PersistedLibraryFolder>[
      PersistedLibraryFolder(
        id: folderId,
        name: 'Biology',
        createdAt: DateTime.utc(2026, 3, 9),
      ),
    ]);
    libraryWorksNotifier.value = <LibraryWork>[
      _folderNote(
        id: 'note_cells',
        title: 'Cells',
        folderId: folderId,
      ),
      ...libraryWorksNotifier.value,
    ];

    libraryWorksNotifier.value = libraryWorksNotifier.value
        .map(
          (work) => work.id == 'note_cells'
              ? work.copyWith(folderId: LibraryStore.allNotesId)
              : work,
        )
        .toList(growable: false);
    final deleted = await LibraryFolderService.deleteFolder(folderId);
    await FolderPickerScreen.saveSelectedFolderId(LibraryStore.allNotesId);

    await pumpRoute(tester, const LibraryScreen());
    await advance(tester, 450);

    final moved = libraryWorksNotifier.value
        .firstWhere((work) => work.id == 'note_cells');
    final remainingFolders = await LibraryFolderService.loadCustomFolders();

    expect(deleted, isTrue);
    expect(moved.folderId, LibraryStore.allNotesId);
    expect(find.text('Cells'), findsWidgets);
    expect(remainingFolders.where((folder) => folder.id == folderId), isEmpty);
    expect(drainWidgetExceptions(tester), isEmpty);
  });
}
