part of '../../screens/note_detail_screen.dart';

class _SourceMetadataInfoSection extends StatelessWidget {
  final LibraryWork note;

  const _SourceMetadataInfoSection({required this.note});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: context.l10n.sourceMetadataSectionTitle,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: note.sourceMetadata.entries
            .map(
              (entry) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE1E5EF)),
                ),
                child: Text(
                  '${entry.key}: ${entry.value}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF4B5263),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SourceReferencesInfoSection extends StatelessWidget {
  final LibraryWork note;

  const _SourceReferencesInfoSection({required this.note});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: context.l10n.sourceReferencesSectionTitle,
      child: Column(
        children: note.citations
            .map(
              (citation) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDDE3EE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      citation.label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3D4558),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      citation.snippet,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: Color(0xFF4C5468),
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

class _TranscriptPreviewInfoSection extends StatelessWidget {
  final String transcript;

  const _TranscriptPreviewInfoSection({required this.transcript});

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      title: context.l10n.transcriptPreviewSectionTitle,
      child: Text(
        _previewTranscript(transcript),
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: Color(0xFF50586C),
        ),
      ),
    );
  }
}
