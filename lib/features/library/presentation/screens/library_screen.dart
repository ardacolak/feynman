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

  Future<void> _openFolderPicker() async {
    final allWorks = libraryWorksNotifier.value;
    final noteCounts = _buildNoteCounts(allWorks, _folders);
    final result = await Navigator.of(context).push<FolderPickerResult>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => FolderPickerScreen(
          initialFolders: _folders,
          selectedFolderId: _selectedFolderId,
          noteCounts: noteCounts,
        ),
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

    if (result == null || !mounted) return;
    setState(() {
      _folders = result.folders;
      _selectedFolderId = result.selectedFolderId;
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
                onFolderTap: _openFolderPicker,
              ),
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
