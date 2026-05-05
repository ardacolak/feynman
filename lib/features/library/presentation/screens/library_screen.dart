import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/profile/presentation/screens/profile_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/note_detail_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen.dart';
import 'package:ogrenme_ui_clone/features/create/presentation/sheets/create_sheet.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';

part '../widgets/library_screen/library_header_search.dart';
part '../widgets/library_screen/library_work_card.dart';
part '../widgets/library_screen/library_work_card_helpers.dart';
part '../widgets/library_screen/library_empty_state.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<LibraryFolderOption> _folders = <LibraryFolderOption>[
    LibraryFolderOption.allNotes(),
  ];
  String _selectedFolderId = LibraryFolderOption.allNotesId;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearchChanged);
    libraryWorksNotifier.addListener(_onWorksChanged);
    LibraryFolderService.revisionNotifier.addListener(_handleFolderRevision);
    _loadFolderState();
    LibraryStore.instance.ensureInitialized();
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearchChanged)
      ..dispose();
    libraryWorksNotifier.removeListener(_onWorksChanged);
    LibraryFolderService.revisionNotifier.removeListener(_handleFolderRevision);
    super.dispose();
  }

  void _onWorksChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _handleSearchChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _handleFolderRevision() {
    if (!mounted) return;
    _loadFolderState();
  }

  Future<void> _loadFolderState() async {
    final loadedFolders = await FolderPickerScreen.loadFolders();
    final selectedFolderId = await FolderPickerScreen.loadSelectedFolderId();
    if (!mounted) return;

    final exists = loadedFolders.any((folder) => folder.id == selectedFolderId);
    final resolved = exists ? selectedFolderId : LibraryFolderOption.allNotesId;
    setState(() {
      _folders = loadedFolders;
      _selectedFolderId = resolved;
    });

    if (!exists) {
      await FolderPickerScreen.saveSelectedFolderId(resolved);
    }
  }

  Map<String, int> _buildNoteCounts(
    List<LibraryWork> works,
    List<LibraryFolderOption> folders,
  ) {
    final counts = <String, int>{for (final folder in folders) folder.id: 0};
    for (final work in works) {
      counts[work.folderId] = (counts[work.folderId] ?? 0) + 1;
    }
    counts[LibraryFolderOption.allNotesId] = works.length;
    return counts;
  }

  String _selectedFolderName(BuildContext context) {
    if (_selectedFolderId == LibraryFolderOption.allNotesId) {
      return context.l10n.allNotes;
    }
    for (final folder in _folders) {
      if (folder.id == _selectedFolderId) return folder.name;
    }
    return context.l10n.allNotes;
  }

  String _folderNameForId(BuildContext context, String folderId) {
    if (folderId == LibraryFolderOption.allNotesId) {
      return context.l10n.allNotes;
    }
    for (final folder in _folders) {
      if (folder.id == folderId) return folder.name;
    }
    return context.l10n.allNotes;
  }

  Future<void> _selectFolderFromMenu(String folderId) async {
    if (_selectedFolderId == folderId) return;
    setState(() => _selectedFolderId = folderId);
    await FolderPickerScreen.saveSelectedFolderId(folderId);
  }

  Future<void> _openCreateFolderWithNotes() async {
    final allWorks = libraryWorksNotifier.value;
    final selectedNoteIds = <String>{};
    final controller = TextEditingController();
    String? errorText;
    bool creating = false;

    final created = await showModalBottomSheet<_CreateFolderWithNotesResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F8FC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final maxHeight = MediaQuery.of(context).size.height * 0.82;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  MediaQuery.of(context).viewInsets.bottom + 12,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.createFolderCta,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('libraryCreateFolderNameInput'),
                        controller: controller,
                        maxLength: 25,
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText: context.l10n.folderNameLabel,
                          hintText: context.l10n.enterFolderName,
                          counterText: '',
                          errorText: errorText,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (_) {
                          if (errorText != null) {
                            setSheetState(() => errorText = null);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Not sec (opsiyonel)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4B5262),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: allWorks.isEmpty
                            ? const Center(
                                child: Text(
                                  'Henuz not yok. Klasor olusturup sonra not ekleyebilirsin.',
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : ListView.builder(
                                itemCount: allWorks.length,
                                itemBuilder: (context, index) {
                                  final work = allWorks[index];
                                  final checked =
                                      selectedNoteIds.contains(work.id);
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        key: Key('libraryCreateFolderNote_$index'),
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: creating
                                            ? null
                                            : () {
                                                setSheetState(() {
                                                  if (checked) {
                                                    selectedNoteIds.remove(work.id);
                                                  } else {
                                                    selectedNoteIds.add(work.id);
                                                  }
                                                });
                                              },
                                        child: Ink(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: checked
                                                  ? const Color(0xFF6466E9)
                                                  : const Color(0xFFDADDE8),
                                              width: checked ? 2 : 1.2,
                                            ),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Color(0x10000000),
                                                blurRadius: 14,
                                                offset: Offset(0, 4),
                                                spreadRadius: -10,
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 42,
                                                height: 42,
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFF2F4FF),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: const Icon(
                                                  Icons.article_rounded,
                                                  color: Color(0xFF6466E9),
                                                  size: 22,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  work.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF161A23),
                                                  ),
                                                ),
                                              ),
                                              Checkbox(
                                                value: checked,
                                                onChanged: creating
                                                    ? null
                                                    : (value) {
                                                        setSheetState(() {
                                                          if (value == true) {
                                                            selectedNoteIds.add(work.id);
                                                          } else {
                                                            selectedNoteIds.remove(work.id);
                                                          }
                                                        });
                                                      },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('libraryCreateFolderSubmitButton'),
                          onPressed: creating
                              ? null
                              : () {
                                  final folderName = controller.text.trim();
                                  final lower = folderName.toLowerCase();
                                  if (folderName.isEmpty) {
                                    setSheetState(() {
                                      errorText = context.l10n.folderNameRequired;
                                    });
                                    return;
                                  }
                                  if (folderName.length > 25) {
                                    setSheetState(() {
                                      errorText = context.l10n.folderNameTooLong;
                                    });
                                    return;
                                  }
                                  if (lower == 'all notes') {
                                    setSheetState(() {
                                      errorText = context.l10n.folderNameReserved;
                                    });
                                    return;
                                  }
                                  final duplicate = _folders.any(
                                    (folder) =>
                                        !folder.isDefault &&
                                        folder.name.toLowerCase() == lower,
                                  );
                                  if (duplicate) {
                                    setSheetState(() {
                                      errorText = context.l10n.folderNameExists;
                                    });
                                    return;
                                  }
                                  Navigator.of(sheetContext).pop(
                                    _CreateFolderWithNotesResult(
                                      folderName: folderName,
                                      noteIds: selectedNoteIds.toList(growable: false),
                                    ),
                                  );
                                },
                          child: Text(context.l10n.createFolderCta),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (created == null) return;

    final wasCreated = await LibraryFolderService.createFolder(created.folderName);
    if (!wasCreated) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.folderNameExists)),
      );
      return;
    }

    final refreshedFolders = await FolderPickerScreen.loadFolders();
    final createdFolder = refreshedFolders.firstWhere(
      (folder) =>
          !folder.isDefault &&
          folder.name.toLowerCase() == created.folderName.toLowerCase(),
      orElse: LibraryFolderOption.allNotes,
    );
    if (createdFolder.isDefault) return;

    final worksById = <String, LibraryWork>{
      for (final work in libraryWorksNotifier.value) work.id: work,
    };
    for (final noteId in created.noteIds) {
      final work = worksById[noteId];
      if (work == null) continue;
      await LibraryStore.instance
          .updateWork(work.copyWith(folderId: createdFolder.id));
    }

    await FolderPickerScreen.saveSelectedFolderId(createdFolder.id);
    if (!mounted) return;
    setState(() {
      _folders = refreshedFolders;
      _selectedFolderId = createdFolder.id;
    });
  }

  void _openWork(LibraryWork work) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => NoteDetailScreen(note: work),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteWork(LibraryWork work) async {
    if (_selectedFolderId != LibraryFolderOption.allNotesId) {
      final moved = work.copyWith(folderId: LibraryFolderOption.allNotesId);
      await LibraryStore.instance.updateWork(moved);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${work.title}" klasorden cikarildi.'),
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: () async {
              if (!mounted) return;
              await LibraryStore.instance
                  .updateWork(work.copyWith(folderId: _selectedFolderId));
            },
          ),
        ),
      );
      return;
    }

    final current = List<LibraryWork>.from(libraryWorksNotifier.value);
    final index = current.indexWhere((item) => item.id == work.id);
    if (index < 0 || index >= current.length) return;
    final removed = current[index];
    await LibraryStore.instance.deleteWork(removed.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.deletedNoteSnackbar(removed.title)),
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () async {
            if (!mounted) return;
            await LibraryStore.instance.insertWorkAt(index, removed);
          },
        ),
      ),
    );
  }

  Future<void> _openAddNotesToCurrentFolder() async {
    if (_selectedFolderId == LibraryFolderOption.allNotesId) return;
    final allWorks = libraryWorksNotifier.value;
    final candidates =
        allWorks.where((work) => work.folderId != _selectedFolderId).toList();
    if (candidates.isEmpty) return;
    final selectedNoteIds = <String>{};

    final pickedIds = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F8FC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    const Text(
                      'Note Ekle',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: candidates.length,
                        itemBuilder: (context, index) {
                          final work = candidates[index];
                          final checked = selectedNoteIds.contains(work.id);
                          return CheckboxListTile(
                            value: checked,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              work.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onChanged: (value) {
                              setSheetState(() {
                                if (value == true) {
                                  selectedNoteIds.add(work.id);
                                } else {
                                  selectedNoteIds.remove(work.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(sheetContext)
                            .pop(selectedNoteIds.toList(growable: false)),
                        child: const Text('Secilen Notlari Ekle'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (pickedIds == null || pickedIds.isEmpty) return;
    final worksById = <String, LibraryWork>{
      for (final work in libraryWorksNotifier.value) work.id: work,
    };
    for (final id in pickedIds) {
      final work = worksById[id];
      if (work == null) continue;
      await LibraryStore.instance
          .updateWork(work.copyWith(folderId: _selectedFolderId));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${pickedIds.length} not klasore eklendi.')),
    );
  }

  bool _matchesSearch(LibraryWork work, String query) {
    final haystack = <String>[
      work.title,
      work.source,
      work.summary,
      work.editableBody,
      work.transcript,
      ...work.keyPoints,
      ...work.sourceMetadata.entries.map(
        (entry) => '${entry.key} ${entry.value}',
      ),
    ].join(' ').toLowerCase();

    return haystack.contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final allWorks = libraryWorksNotifier.value;
    final folderWorks = _selectedFolderId == LibraryFolderOption.allNotesId
        ? allWorks
        : allWorks.where((work) => work.folderId == _selectedFolderId).toList();
    final searchQuery = _searchController.text.trim().toLowerCase();
    final works = searchQuery.isEmpty
        ? folderWorks
        : folderWorks
            .where((work) => _matchesSearch(work, searchQuery))
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),
              _HeaderBlock(
                selectedFolderName: _selectedFolderName(context),
                folders: _folders,
                onFolderSelected: _selectFolderFromMenu,
                onCreateFolderTap: _openCreateFolderWithNotes,
              ),
              if (_selectedFolderId != LibraryFolderOption.allNotesId) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: OutlinedButton.icon(
                    key: const Key('libraryAddNoteToFolderButton'),
                    onPressed: _openAddNotesToCurrentFolder,
                    icon: const Icon(Icons.note_add_rounded, size: 18),
                    label: const Text('Note Ekle'),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _SearchBar(controller: _searchController),
              const SizedBox(height: 18),
              Expanded(
                child: works.isEmpty
                    ? _EmptyLibraryState(
                        isSearchActive: searchQuery.isNotEmpty,
                        query: _searchController.text.trim(),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 18),
                        itemCount: works.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final work = works[index];
                          return _WorkCard(
                            work: work,
                            folderName:
                                _folderNameForId(context, work.folderId),
                            itemKey: Key('libraryNoteItem_$index'),
                            tapKey: Key('libraryOpen$index'),
                            deleteKey: Key('libraryDelete$index'),
                            onTap: () => _openWork(work),
                            onDelete: () => _deleteWork(work),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ThemedBottomDockNav(
        safeBottom: mq.padding.bottom,
        introT: 1,
        initialIndex: 1,
        onPlusTap: () => showCreateSheet(context),
        onTabSelected: (index) {
          if (index == 0) {
            Navigator.of(context).pop();
          } else if (index == 3) {
            Navigator.of(context).pushReplacement(
              _buildFadeRoute(const ProgressScreen()),
            );
          } else if (index == 4) {
            Navigator.of(context).pushReplacement(
              _buildFadeRoute(const ProfileScreen()),
            );
          }
        },
      ),
    );
  }

  PageRouteBuilder<void> _buildFadeRoute(Widget child) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (_, animation, __, routedChild) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.022),
              end: Offset.zero,
            ).animate(curved),
            child: routedChild,
          ),
        );
      },
    );
  }
}

class _CreateFolderWithNotesResult {
  final String folderName;
  final List<String> noteIds;

  const _CreateFolderWithNotesResult({
    required this.folderName,
    required this.noteIds,
  });
}
