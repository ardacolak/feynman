part of '../../screens/note_detail_screen.dart';

class _KeyPointsInfoSection extends StatelessWidget {
  final List<String> keyPoints;

  const _KeyPointsInfoSection({required this.keyPoints});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: context.l10n.keyPointsSectionTitle,
      child: keyPoints.isEmpty
          ? _InfoEmptyState(message: context.l10n.noteKeyPointsEmptyState)
          : Column(
              children: keyPoints
                  .map(
                    (point) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F4ED),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Color(0xFF2E8D5B),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              point,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.45,
                                color: Color(0xFF242833),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _NoteBodyInfoSection extends StatelessWidget {
  final LibraryWork note;

  const _NoteBodyInfoSection({required this.note});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: context.l10n.noteBodySectionTitle,
      child: Text(
        note.editableBody.trim().isEmpty
            ? context.l10n.noteBodyEmptyState
            : note.editableBody,
        style: const TextStyle(
          fontSize: 14,
          height: 1.52,
          color: Color(0xFF242833),
        ),
      ),
    );
  }
}
