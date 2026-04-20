part of '../../screens/note_detail_screen.dart';

class _SmartNotesSection extends StatelessWidget {
  final LibraryWork note;
  final String summary;
  final String dateText;
  final String folderName;
  final bool feynmanMode;

  const _SmartNotesSection({
    required this.note,
    required this.summary,
    required this.dateText,
    required this.folderName,
    required this.feynmanMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.smartNotesSectionTitle,
          key: const Key('noteSmartNotesSection'),
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFDDE3EE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SourceChip(
                    label: note.source,
                    color: const Color(0xFFE9F6FB),
                    textColor: const Color(0xFF2783A1),
                  ),
                  _SourceChip(
                    label: folderName,
                    color: const Color(0xFFF2ECFF),
                    textColor: const Color(0xFF6B56BC),
                  ),
                  _SourceChip(
                    label: dateText,
                    color: const Color(0xFFF5F6FA),
                    textColor: const Color(0xFF586074),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                feynmanMode ? summary : note.title,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF131722),
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                feynmanMode ? summary : note.editableBody,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Color(0xFF2C3140),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
