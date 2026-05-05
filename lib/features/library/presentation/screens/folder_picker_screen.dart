import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/create_folder_screen.dart';
import 'package:ogrenme_ui_clone/features/library/application/library_folder_service.dart';

class LibraryFolderOption {
  static const String allNotesId = 'all_notes';

  final String id;
  final String name;
  final bool isDefault;
  final DateTime? createdAt;

  const LibraryFolderOption({
    required this.id,
    required this.name,
    required this.isDefault,
    this.createdAt,
  });

  factory LibraryFolderOption.allNotes() {
    return const LibraryFolderOption(
      id: allNotesId,
      name: 'All Notes',
      isDefault: true,
    );
  }

  factory LibraryFolderOption.custom({
    required String name,
    String? id,
    DateTime? createdAt,
  }) {
    final clean = name.trim();
    return LibraryFolderOption(
      id: id ?? LibraryFolderService.newFolderId(clean),
      name: clean,
      isDefault: false,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  static String sanitizeFolderKey(String name) {
    return LibraryFolderService.sanitizeFolderKey(name);
  }

  LibraryFolderOption copyWith({
    String? id,
    String? name,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return LibraryFolderOption(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class FolderPickerResult {
  final String selectedFolderId;
  final List<LibraryFolderOption> folders;

  const FolderPickerResult({
    required this.selectedFolderId,
    required this.folders,
  });
}

class FolderPickerScreen extends StatefulWidget {
  final List<LibraryFolderOption> initialFolders;
  final String selectedFolderId;
  final Map<String, int> noteCounts;

  const FolderPickerScreen({
    super.key,
    required this.initialFolders,
    required this.selectedFolderId,
    required this.noteCounts,
  });

  static Future<List<LibraryFolderOption>> loadFolders() async {
    final stored = await LibraryFolderService.loadCustomFolders();
    return <LibraryFolderOption>[
      LibraryFolderOption.allNotes(),
      ...stored.map(
        (folder) => LibraryFolderOption.custom(
          id: folder.id,
          name: folder.name,
          createdAt: folder.createdAt,
        ),
      ),
    ];
  }

  static Future<void> saveFolders(List<LibraryFolderOption> folders) async {
    final customFolders = folders
        .where((folder) => !folder.isDefault)
        .map(
          (folder) => PersistedLibraryFolder(
            id: folder.id,
            name: folder.name,
            createdAt: folder.createdAt ?? DateTime.now(),
          ),
        )
        .toList(growable: false);
    await LibraryFolderService.saveCustomFolders(customFolders);
  }

  static Future<String> loadSelectedFolderId() async {
    return LibraryFolderService.loadSelectedFolderId();
  }

  static Future<void> saveSelectedFolderId(String folderId) async {
    await LibraryFolderService.saveSelectedFolderId(folderId);
  }

  static String sanitizeFolderKey(String name) {
    return LibraryFolderOption.sanitizeFolderKey(name);
  }

  @override
  State<FolderPickerScreen> createState() => _FolderPickerScreenState();
}

enum _FolderMenuAction { rename, delete }

class _FolderPickerScreenState extends State<FolderPickerScreen> {
  late List<LibraryFolderOption> _folders;
  late String _selectedFolderId;
  bool _isLoading = true;
  bool _hasStructuralChanges = false;

  @override
  void initState() {
    super.initState();
    _folders = _normalizeFolders(widget.initialFolders);
    _selectedFolderId = widget.selectedFolderId;
    _loadFoldersFromStorage();
  }

  List<LibraryFolderOption> _normalizeFolders(List<LibraryFolderOption> input) {
    final result = <LibraryFolderOption>[LibraryFolderOption.allNotes()];
    final seenIds = <String>{LibraryFolderOption.allNotesId};
    final seenNames = <String>{'all notes'};
    for (final folder in input) {
      if (folder.id == LibraryFolderOption.allNotesId) continue;
      final name = folder.name.trim();
      final lower = name.toLowerCase();
      if (folder.id.trim().isEmpty || name.isEmpty) continue;
      if (seenIds.contains(folder.id) || seenNames.contains(lower)) continue;
      seenIds.add(folder.id);
      seenNames.add(lower);
      result.add(folder.copyWith(name: name, isDefault: false));
    }
    return result;
  }

  Future<void> _loadFoldersFromStorage() async {
    try {
      final stored = await FolderPickerScreen.loadFolders();
      final persistedSelected = await FolderPickerScreen.loadSelectedFolderId();
      if (!mounted) return;

      final merged = _mergeFolders(
        primary: stored,
        secondary: _normalizeFolders(widget.initialFolders),
      );
      final selected = merged.any((entry) => entry.id == _selectedFolderId)
          ? _selectedFolderId
          : merged.any((entry) => entry.id == persistedSelected)
              ? persistedSelected
              : LibraryFolderOption.allNotesId;

      setState(() {
        _folders = merged;
        _selectedFolderId = selected;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _folders = _normalizeFolders(widget.initialFolders);
        _selectedFolderId =
            _folders.any((entry) => entry.id == _selectedFolderId)
                ? _selectedFolderId
                : LibraryFolderOption.allNotesId;
        _isLoading = false;
      });
    }
  }

  List<LibraryFolderOption> _mergeFolders({
    required List<LibraryFolderOption> primary,
    required List<LibraryFolderOption> secondary,
  }) {
    final result = <LibraryFolderOption>[LibraryFolderOption.allNotes()];
    final seenIds = <String>{LibraryFolderOption.allNotesId};
    final seenNames = <String>{'all notes'};

    void addList(List<LibraryFolderOption> source) {
      for (final folder in source) {
        if (folder.isDefault) continue;
        final name = folder.name.trim();
        final lower = name.toLowerCase();
        if (folder.id.trim().isEmpty || name.isEmpty) continue;
        if (seenIds.contains(folder.id) || seenNames.contains(lower)) continue;
        seenIds.add(folder.id);
        seenNames.add(lower);
        result.add(folder.copyWith(name: name, isDefault: false));
      }
    }

    addList(primary);
    addList(secondary);
    return result;
  }

  Future<void> _closeWithSelection(String folderId) async {
    _selectedFolderId = folderId;
    await FolderPickerScreen.saveFolders(_folders);
    await FolderPickerScreen.saveSelectedFolderId(folderId);
    if (!mounted) return;
    Navigator.of(context).pop(
      FolderPickerResult(
        selectedFolderId: folderId,
        folders: List<LibraryFolderOption>.from(_folders),
      ),
    );
  }

  Future<void> _closeWithoutSelection() async {
    if (!_hasStructuralChanges) {
      Navigator.of(context).pop();
      return;
    }
    await FolderPickerScreen.saveFolders(_folders);
    await FolderPickerScreen.saveSelectedFolderId(_selectedFolderId);
    if (!mounted) return;
    Navigator.of(context).pop(
      FolderPickerResult(
        selectedFolderId: _selectedFolderId,
        folders: List<LibraryFolderOption>.from(_folders),
      ),
    );
  }

  Future<void> _openCreateFolderScreen() async {
    final createdName = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => CreateFolderScreen(
          existingNames: _folders
              .where((folder) => !folder.isDefault)
              .map((folder) => folder.name)
              .toSet(),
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
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

    if (createdName == null) return;
    final normalizedCreatedName = createdName.trim().toLowerCase();
    _hasStructuralChanges = true;
    await _loadFoldersFromStorage();
    if (!mounted) return;
    final createdFolder = _folders.firstWhere(
      (folder) =>
          !folder.isDefault &&
          folder.name.trim().toLowerCase() == normalizedCreatedName,
      orElse: LibraryFolderOption.allNotes,
    );
    if (!createdFolder.isDefault) {
      setState(() => _selectedFolderId = createdFolder.id);
      await FolderPickerScreen.saveSelectedFolderId(createdFolder.id);
    }
  }

  String? _validateFolderName(String input, {String? ignoreFolderId}) {
    final clean = input.trim();
    if (clean.isEmpty) return context.l10n.folderNameRequired;
    if (clean.length > 25) return context.l10n.folderNameTooLong;
    if (clean.toLowerCase() == 'all notes') {
      return context.l10n.folderNameReserved;
    }
    final exists = _folders.any(
      (folder) =>
          folder.id != ignoreFolderId &&
          !folder.isDefault &&
          folder.name.toLowerCase() == clean.toLowerCase(),
    );
    if (exists) return context.l10n.folderNameExists;
    return null;
  }

  Future<void> _openFolderMenu(LibraryFolderOption folder) async {
    final selectedAction = await showModalBottomSheet<_FolderMenuAction>(
      context: context,
      backgroundColor: const Color(0xFFF7F8FC),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4D7E1),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.drive_file_rename_outline_rounded),
                  title: Text(
                    context.l10n.renameFolderTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop(_FolderMenuAction.rename);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFD55663),
                  ),
                  title: Text(
                    context.l10n.deleteFolderTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD55663),
                    ),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop(_FolderMenuAction.delete);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedAction == _FolderMenuAction.rename) {
      await _renameFolder(folder);
      return;
    }
    if (selectedAction == _FolderMenuAction.delete) {
      await _deleteFolder(folder);
    }
  }

  Future<void> _renameFolder(LibraryFolderOption folder) async {
    final controller = TextEditingController(text: folder.name);
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFF8F8FC),
              title: Text(
                context.l10n.renameFolderTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              content: TextField(
                controller: controller,
                maxLength: 25,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: context.l10n.enterFolderName,
                  counterText: '',
                  errorText: errorText,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    final validation = _validateFolderName(
                      controller.text,
                      ignoreFolderId: folder.id,
                    );
                    if (validation != null) {
                      setDialogState(() => errorText = validation);
                      return;
                    }
                    final updatedName = controller.text.trim();
                    if (updatedName == folder.name) {
                      Navigator.of(dialogContext).pop();
                      return;
                    }
                    final renamed = await LibraryFolderService.renameFolder(
                      id: folder.id,
                      toName: updatedName,
                    );
                    if (!renamed) {
                      setDialogState(
                        () => errorText = context.l10n.folderNameExists,
                      );
                      return;
                    }
                    _hasStructuralChanges = true;
                    await _loadFoldersFromStorage();
                    await FolderPickerScreen.saveSelectedFolderId(
                      _selectedFolderId,
                    );
                    if (!mounted || !dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop();
                  },
                  child: Text(context.l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }

  Future<void> _deleteFolder(LibraryFolderOption folder) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF8F8FC),
          title: Text(
            context.l10n.deleteFolderTitle,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: Text(
            context.l10n.deleteFolderMessage(folder.name),
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD55663),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.delete),
            ),
          ],
        );
      },
    );

    if (approved != true) return;

    await LibraryStore.instance.moveWorksFromFolder(
      fromFolderId: folder.id,
      toFolderId: LibraryFolderOption.allNotesId,
    );
    await LibraryFolderService.deleteFolder(folder.id);
    if (!mounted) return;
    setState(() {
      if (_selectedFolderId == folder.id) {
        _selectedFolderId = LibraryFolderOption.allNotesId;
      }
      _hasStructuralChanges = true;
    });
    await _loadFoldersFromStorage();
    await FolderPickerScreen.saveSelectedFolderId(_selectedFolderId);
  }

  int _notesForFolder(LibraryFolderOption folder) {
    if (folder.isDefault) {
      return widget.noteCounts[LibraryFolderOption.allNotesId] ?? 0;
    }
    return widget.noteCounts[folder.id] ?? 0;
  }

  String _folderLabel(BuildContext context, LibraryFolderOption folder) {
    if (folder.isDefault) return context.l10n.allNotes;
    return folder.name;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = (width / 390).clamp(0.92, 1.02);
    double fs(double base, {double min = 12, double max = 24}) =>
        (base * scale).clamp(min, max);
    final customCount = _folders.where((folder) => !folder.isDefault).length;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  InkWell(
                    key: const Key('folderPickerCloseButton'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: _closeWithoutSelection,
                    child: Ink(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF9598A2)),
                      ),
                      child: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.folder_rounded,
                            size: 24,
                            color: Color(0xFF7C80F0),
                          ),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              context.l10n.folderCountTitle(customCount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: fs(17, min: 16, max: 19),
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF14161C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Stack(
                  children: [
                    ListView.separated(
                      padding: const EdgeInsets.only(bottom: 120),
                      itemCount: _folders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final folder = _folders[index];
                        final count = _notesForFolder(folder);
                        final selected = folder.id == _selectedFolderId;
                        final sanitized =
                            FolderPickerScreen.sanitizeFolderKey(folder.name);
                        final itemKey = folder.isDefault
                            ? const Key('folderItem_all_notes')
                            : Key('folderItem_$sanitized');

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: itemKey,
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _closeWithSelection(folder.id),
                            child: Ink(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF777ED2)
                                      : const Color(0xFFDCE1EC),
                                  width: selected ? 2 : 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECECF7),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: const Icon(
                                      Icons.folder_rounded,
                                      size: 22,
                                      color: Color(0xFF6E73E6),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _folderLabel(context, folder),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: fs(16, min: 15, max: 17),
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF191D26),
                                            height: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          context.l10n.folderNotesCount(count),
                                          style: TextStyle(
                                            fontSize: fs(14, min: 13, max: 14),
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF717786),
                                            height: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!folder.isDefault)
                                    IconButton(
                                      key: Key('folderMenu_$sanitized'),
                                      onPressed: () => _openFolderMenu(folder),
                                      icon: const Icon(
                                        Icons.more_vert_rounded,
                                        size: 19,
                                        color: Color(0xFF4F5564),
                                      ),
                                      splashRadius: 20,
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 28,
                                      ),
                                      padding: EdgeInsets.zero,
                                    )
                                  else
                                    const SizedBox(width: 28),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (_isLoading)
                      const Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, safeBottom > 0 ? 8 : 14),
          child: Center(
            child: SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                key: const Key('folderPickerCreateButton'),
                onPressed: _openCreateFolderScreen,
                icon: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA09CFF),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Icon(
                    Icons.create_new_folder_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                label: Text(
                  context.l10n.createFolderCta,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3C3D43),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
