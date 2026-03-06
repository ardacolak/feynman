import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/widgets/bottom_nav.dart';
import 'package:ogrenme_ui_clone/localization/app_strings.dart';
import 'package:ogrenme_ui_clone/profile_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/progress_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/screens/library/note_detail_screen.dart';
import 'package:ogrenme_ui_clone/sheets/create_sheet.dart';

enum WorkThumbnailType { book, emoji }

class LibraryWork {
  final String title;
  final DateTime dateTime;
  final WorkThumbnailType thumbnailType;
  final bool playable;
  final String folderId;

  const LibraryWork({
    required this.title,
    required this.dateTime,
    required this.thumbnailType,
    required this.playable,
    this.folderId = LibraryFolderOption.allNotesId,
  });
}

final List<LibraryWork> _defaultLibraryWorks = [
  LibraryWork(
    title: 'HyperBoard Gelistirici Rehberi',
    dateTime: DateTime.utc(2026, 3, 5, 1, 55),
    thumbnailType: WorkThumbnailType.book,
    playable: true,
  ),
  LibraryWork(
    title: 'Welcome to Feynman AI: Your S...',
    dateTime: DateTime.utc(2024, 11, 9, 21, 8),
    thumbnailType: WorkThumbnailType.emoji,
    playable: true,
  ),
];

final ValueNotifier<List<LibraryWork>> libraryWorksNotifier =
    ValueNotifier<List<LibraryWork>>(
        List<LibraryWork>.from(_defaultLibraryWorks));

void addGeneratedLibraryWork({
  required String title,
  WorkThumbnailType thumbnailType = WorkThumbnailType.book,
}) {
  final cleanTitle = title.trim();
  if (cleanTitle.isEmpty) return;
  final normalized = cleanTitle.length > 44
      ? '${cleanTitle.substring(0, 41).trimRight()}...'
      : cleanTitle;
  final created = LibraryWork(
    title: normalized,
    dateTime: DateTime.now(),
    thumbnailType: thumbnailType,
    playable: true,
  );
  libraryWorksNotifier.value = [created, ...libraryWorksNotifier.value];
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<LibraryFolderOption> _folders = <LibraryFolderOption>[
    LibraryFolderOption.allNotes(),
  ];
  String _selectedFolderId = LibraryFolderOption.allNotesId;

  @override
  void initState() {
    super.initState();
    libraryWorksNotifier.addListener(_onWorksChanged);
    _loadFolderState();
  }

  @override
  void dispose() {
    libraryWorksNotifier.removeListener(_onWorksChanged);
    super.dispose();
  }

  void _onWorksChanged() {
    if (!mounted) return;
    setState(() {});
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
    final counts = <String, int>{for (final f in folders) f.id: 0};
    for (final work in works) {
      counts[work.folderId] = (counts[work.folderId] ?? 0) + 1;
    }
    counts[LibraryFolderOption.allNotesId] = works.length;
    return counts;
  }

  String _selectedFolderName(BuildContext context) {
    if (_selectedFolderId == LibraryFolderOption.allNotesId) {
      return AppStrings.of(context, 'all_notes');
    }
    for (final folder in _folders) {
      if (folder.id == _selectedFolderId) return folder.name;
    }
    return AppStrings.of(context, 'all_notes');
  }

  String _folderNameById(String folderId) {
    if (folderId == LibraryFolderOption.allNotesId) {
      return AppStrings.of(context, 'all_notes');
    }
    for (final folder in _folders) {
      if (folder.id == folderId) return folder.name;
    }
    return AppStrings.of(context, 'all_notes');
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

    if (result == null) return;
    if (!mounted) return;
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
        pageBuilder: (_, __, ___) => NoteDetailScreen(
          note: NoteDetailData(
            id: '${work.dateTime.microsecondsSinceEpoch}_${work.title.hashCode}',
            title: work.title == 'Welcome to Feynman AI: Your S...'
                ? 'Welcome to Feynman AI: Your Study and Work Companion'
                : work.title,
            createdAt: work.dateTime,
            folderId: work.folderId,
            folderName: _folderNameById(work.folderId),
            transcript:
                'Welcome to Feynman AI. This transcript explains how AI converts recordings, podcasts and PDFs into concise notes, flashcards, and quizzes. The system emphasizes clear explanation and active recall using the Feynman Technique.',
            editableBody:
                'Feynman AI utilizes advanced AI technology to convert recordings, podcasts, and PDFs into clear, organized notes. By applying the Feynman Technique, users can understand and retain complex ideas through simple explanations, making learning more effective.',
          ),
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
  }

  void _deleteWork(LibraryWork work) {
    final current = List<LibraryWork>.from(libraryWorksNotifier.value);
    final index = current.indexOf(work);
    if (index < 0 || index >= current.length) return;
    final removed = current.removeAt(index);
    libraryWorksNotifier.value = current;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${removed.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted) return;
            final restored = List<LibraryWork>.from(libraryWorksNotifier.value);
            final safeIndex = index.clamp(0, restored.length);
            restored.insert(safeIndex, removed);
            libraryWorksNotifier.value = restored;
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final allWorks = libraryWorksNotifier.value;
    final works = _selectedFolderId == LibraryFolderOption.allNotesId
        ? allWorks
        : allWorks.where((work) => work.folderId == _selectedFolderId).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 14),
              _HeaderRow(
                selectedFolderName: _selectedFolderName(context),
                onFolderTap: _openFolderPicker,
              ),
              const SizedBox(height: 22),
              const _SearchBar(),
              const SizedBox(height: 18),
              if (works.isEmpty)
                const _EmptyLibraryState()
              else
                for (int i = 0; i < works.length; i++) ...[
                  (() {
                    final index = i;
                    final work = works[index];
                    return _WorkCard(
                      work: work,
                      itemKey: Key('libraryNoteItem_$index'),
                      tapKey: Key('libraryOpen$index'),
                      onTap: () => _openWork(work),
                      onDelete: () => _deleteWork(work),
                      deleteKey: Key('libraryDelete$index'),
                    );
                  })(),
                  if (i != works.length - 1) const SizedBox(height: 16),
                ],
              const Spacer(),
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
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 300),
                reverseTransitionDuration: const Duration(milliseconds: 220),
                pageBuilder: (_, __, ___) => const ProgressScreen(),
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
                        begin: const Offset(0, 0.022),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
              ),
            );
          } else if (index == 4) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 300),
                reverseTransitionDuration: const Duration(milliseconds: 220),
                pageBuilder: (_, __, ___) => const ProfileScreen(),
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
                        begin: const Offset(0, 0.022),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    ),
                  );
                },
              ),
            );
          }
        },
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final String selectedFolderName;
  final VoidCallback onFolderTap;
  const _HeaderRow({
    required this.selectedFolderName,
    required this.onFolderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            AppStrings.of(context, 'my_library'),
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F1116),
              height: 1.02,
            ),
          ),
        ),
        InkWell(
          key: const Key('libraryFolderFilterButton'),
          onTap: onFolderTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.folder, size: 30, color: Color(0xFF6466E9)),
                const SizedBox(width: 6),
                Text(
                  selectedFolderName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF20232B),
                    height: 1.05,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 28, color: Color(0xFF20232B)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('librarySearch'),
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFA7ADBB), width: 2.6),
      ),
      child: const Row(
        children: [
          Icon(Icons.search_rounded, color: Color(0xFF9CA2AF), size: 38),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Search your notes...',
              style: TextStyle(
                color: Color(0xFF9EA4B1),
                fontSize: 20,
                fontWeight: FontWeight.w500,
                height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatelessWidget {
  final LibraryWork work;
  final Key? itemKey;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Key? deleteKey;
  final Key? tapKey;
  const _WorkCard({
    required this.work,
    this.itemKey,
    this.onTap,
    this.onDelete,
    this.deleteKey,
    this.tapKey,
  });

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$month $day ${date.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: itemKey,
      height: 114,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 5,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF393C41),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
          Positioned(
            left: 4,
            right: 0,
            top: 0,
            bottom: 4,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                key: tapKey,
                borderRadius: BorderRadius.circular(22),
                onTap: onTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border:
                        Border.all(color: const Color(0xFF33353A), width: 2.2),
                  ),
                  child: Row(
                    children: [
                      _WorkThumb(type: work.thumbnailType),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              work.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0E1117),
                                height: 1.04,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              _formatDate(work.dateTime),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF666D7A),
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (work.playable)
                            _ActionPill(
                              icon: Icons.play_arrow_rounded,
                              color: const Color(0xFF2F3137),
                              onTap: onTap,
                            ),
                          if (work.playable) const SizedBox(height: 7),
                          _ActionPill(
                            icon: Icons.delete_outline_rounded,
                            color: const Color(0xFFD85D67),
                            onTap: onDelete,
                            pillKey: deleteKey,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final Key? pillKey;
  const _ActionPill({
    required this.icon,
    required this.color,
    this.onTap,
    this.pillKey,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: pillKey,
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Ink(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FB),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: const Color(0xFFDADDE5)),
        ),
        child: Icon(icon, size: 21, color: color),
      ),
    );
  }
}

class _EmptyLibraryState extends StatelessWidget {
  const _EmptyLibraryState();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8DDE8), width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF5F8FF)],
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_outlined,
              size: 42, color: Color(0xFF6C7391)),
          SizedBox(height: 12),
          Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2333),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Create notes from the + button to see them here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF6D7486),
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: unused_element
class _LibraryNoteDetailScreen extends StatelessWidget {
  final LibraryWork work;
  const _LibraryNoteDetailScreen({required this.work});

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$month $day ${date.year}, $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFEFF),
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        backgroundColor: const Color(0xFFFFFEFF),
        title: const Text(
          'Note',
          style: TextStyle(
            color: Color(0xFF11131A),
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD5DBE8), width: 2),
                color: Colors.white,
              ),
              child: Row(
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
                            color: Color(0xFF11131A),
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatDate(work.dateTime),
                          style: const TextStyle(
                            color: Color(0xFF6A7182),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E6EF)),
                color: const Color(0xFFFAFBFF),
              ),
              child: const Text(
                'This is your note preview area. You can wire this to your generated content model next.',
                style: TextStyle(
                  color: Color(0xFF2A2F3D),
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text(
                  'Back to Library',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkThumb extends StatelessWidget {
  final WorkThumbnailType type;
  const _WorkThumb({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA2A9B6), width: 1.8),
      ),
      child: Center(
        child: type == WorkThumbnailType.book
            ? Container(
                width: 28,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF5AD7FF), Color(0xFF2878FF)],
                  ),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 18,
                  color: Colors.white,
                ),
              )
            : const Text(
                '\u{1F914}',
                style: TextStyle(fontSize: 28, height: 1),
              ),
      ),
    );
  }
}
