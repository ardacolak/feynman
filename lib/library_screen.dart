import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/library/library_store.dart';
import 'package:ogrenme_ui_clone/localization/formatters.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/note_detail_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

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
    _loadFolderState();
    LibraryStore.instance.ensureInitialized();
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_handleSearchChanged)
      ..dispose();
    libraryWorksNotifier.removeListener(_onWorksChanged);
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

  Future<void> _loadFolderState() async {
    final loadedFolders = await FolderPickerScreen.loadFolders();
    final selectedFolderId = await FolderPickerScreen.loadSelectedFolderId();
    if (!mounted) return;

    final exists =
        loadedFolders.any((folder) => folder.id == selectedFolderId);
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
        : folderWorks.where((work) => _matchesSearch(work, searchQuery)).toList();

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
                            folderName: _folderNameForId(context, work.folderId),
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

class _HeaderBlock extends StatelessWidget {
  final String selectedFolderName;
  final VoidCallback onFolderTap;

  const _HeaderBlock({
    required this.selectedFolderName,
    required this.onFolderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.myLibrary,
          style: const TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F1116),
            height: 1.02,
          ),
        ),
        const SizedBox(height: 14),
        InkWell(
          key: const Key('libraryFolderFilterButton'),
          onTap: onFolderTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FD),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD9DDF0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.folder_rounded,
                    size: 24, color: Color(0xFF6466E9)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    selectedFolderName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF20232B),
                      height: 1.05,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 24,
                  color: Color(0xFF20232B),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;

  const _SearchBar({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('librarySearch'),
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA7ADBB), width: 2.4),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFF9CA2AF), size: 34),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('librarySearchInput'),
              controller: controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.searchNotesHint,
                hintStyle: const TextStyle(
                  color: Color(0xFF9EA4B1),
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (controller.text.trim().isNotEmpty)
            IconButton(
              key: const Key('librarySearchClear'),
              splashRadius: 20,
              onPressed: controller.clear,
              icon: const Icon(
                Icons.close_rounded,
                color: Color(0xFF8E94A1),
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatelessWidget {
  final LibraryWork work;
  final String folderName;
  final Key? itemKey;
  final Key? tapKey;
  final Key? deleteKey;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _WorkCard({
    required this.work,
    required this.folderName,
    required this.onTap,
    required this.onDelete,
    this.itemKey,
    this.tapKey,
    this.deleteKey,
  });

  bool get _isExample => work.source.toLowerCase().contains('example');

  @override
  Widget build(BuildContext context) {
    final folderChipVisible = work.folderId != LibraryStore.allNotesId;
    return Material(
      key: itemKey,
      color: Colors.transparent,
      child: InkWell(
        key: tapKey,
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF33353A), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12393C41),
                blurRadius: 18,
                offset: Offset(0, 8),
                spreadRadius: -12,
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WorkThumb(type: work.thumbnailType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      work.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0E1117),
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppFormatters.shortDateTime(context, work.dateTime),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF666D7A),
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaChip(
                          label: work.source,
                          color: _isExample
                              ? const Color(0xFFF7EED9)
                              : const Color(0xFFE9F3FF),
                          textColor: _isExample
                              ? const Color(0xFF936A19)
                              : const Color(0xFF335F9B),
                        ),
                        if (folderChipVisible)
                          _MetaChip(
                            label: folderName,
                            color: const Color(0xFFF1ECFF),
                            textColor: const Color(0xFF6B56BC),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _ActionPill(
                icon: Icons.delete_outline_rounded,
                color: const Color(0xFFD85D67),
                onTap: onDelete,
                pillKey: deleteKey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Key? pillKey;

  const _ActionPill({
    required this.icon,
    required this.color,
    required this.onTap,
    this.pillKey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: pillKey,
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Ink(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDADDE5)),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _MetaChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}

class _WorkThumb extends StatelessWidget {
  final WorkThumbnailType type;

  const _WorkThumb({
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final isEmoji = type == WorkThumbnailType.emoji;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFAAB0BD), width: 2),
      ),
      alignment: Alignment.center,
      child: isEmoji
          ? const Text('\u{1F914}', style: TextStyle(fontSize: 34))
          : Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF58C6FF), Color(0xFF3E7EFF)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
    );
  }
}

class _EmptyLibraryState extends StatelessWidget {
  final bool isSearchActive;
  final String query;

  const _EmptyLibraryState({
    this.isSearchActive = false,
    this.query = '',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 460),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFD8DDE8), width: 2),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFF5F8FF)],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSearchActive
                  ? Icons.search_off_rounded
                  : Icons.library_books_outlined,
              size: 42,
              color: const Color(0xFF6C7391),
            ),
            const SizedBox(height: 12),
            Text(
              isSearchActive ? context.l10n.noMatchesFound : context.l10n.noNotesYet,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E2333),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              isSearchActive
                  ? context.l10n.differentKeywordForQuery(query.trim())
                  : context.l10n.createNotesFromPlusHint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6D7486),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
