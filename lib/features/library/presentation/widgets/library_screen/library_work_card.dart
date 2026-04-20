part of '../../screens/library_screen.dart';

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
