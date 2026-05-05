part of '../../screens/library_screen.dart';

class _HeaderBlock extends StatelessWidget {
  final String selectedFolderName;
  final List<LibraryFolderOption> folders;
  final ValueChanged<String> onFolderSelected;
  final VoidCallback onCreateFolderTap;

  const _HeaderBlock({
    required this.selectedFolderName,
    required this.folders,
    required this.onFolderSelected,
    required this.onCreateFolderTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.myLibrary,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F1116),
                  height: 1.02,
                ),
              ),
            ),
            TextButton.icon(
              key: const Key('libraryCreateFolderTopButton'),
              onPressed: onCreateFolderTap,
              icon: const Icon(Icons.create_new_folder_rounded, size: 18),
              label: Text(context.l10n.createFolderCta),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF4B4F5C),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        PopupMenuButton<String>(
          key: const Key('libraryFolderFilterButton'),
          onSelected: onFolderSelected,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          itemBuilder: (context) => [
            for (final folder in folders)
              PopupMenuItem<String>(
                value: folder.id,
                child: Row(
                  children: [
                    const Icon(Icons.folder_rounded,
                        size: 18, color: Color(0xFF6466E9)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        folder.isDefault ? context.l10n.allNotes : folder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          child: Container(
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
