part of '../../screens/note_detail_screen.dart';

class _DetailBody extends StatelessWidget {
  final LibraryWork note;
  final String dateText;
  final String folderName;
  final bool feynmanMode;
  final String? feynmanExplanation;
  final bool feynmanLoading;
  final String? feynmanError;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onAddTo;
  final VoidCallback onFlashcards;
  final VoidCallback onQuiz;
  final VoidCallback onMindMap;
  final VoidCallback onTranscript;
  final VoidCallback? onTranslate;
  final VoidCallback? onExplain;
  final VoidCallback onEdit;
  final bool showPremiumAiActions;

  const _DetailBody({
    required this.note,
    required this.dateText,
    required this.folderName,
    required this.feynmanMode,
    required this.feynmanExplanation,
    required this.feynmanLoading,
    required this.feynmanError,
    required this.onBack,
    required this.onMore,
    required this.onAddTo,
    required this.onFlashcards,
    required this.onQuiz,
    required this.onMindMap,
    required this.onTranscript,
    required this.onTranslate,
    required this.onExplain,
    required this.onEdit,
    required this.showPremiumAiActions,
  });

  @override
  Widget build(BuildContext context) {
    final summary = _resolvedSummary(context, note);
    final keyPoints = _resolvedKeyPoints(note);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailHeaderArea(
          note: note,
          dateText: dateText,
          folderName: folderName,
          onBack: onBack,
          onMore: onMore,
          onAddTo: onAddTo,
        ),
        const SizedBox(height: 14),
        _DetailActionSections(
          showPremiumAiActions: showPremiumAiActions,
          onFlashcards: onFlashcards,
          onQuiz: onQuiz,
          onMindMap: onMindMap,
          onTranscript: onTranscript,
          onTranslate: onTranslate,
          onExplain: onExplain,
          onEdit: onEdit,
        ),
        const SizedBox(height: 14),
        _SmartNotesSection(
          note: note,
          summary: summary,
          dateText: dateText,
          folderName: folderName,
          feynmanMode: feynmanMode,
          feynmanExplanation: feynmanExplanation,
          feynmanLoading: feynmanLoading,
          feynmanError: feynmanError,
        ),
        const SizedBox(height: 12),
        _KeyPointsInfoSection(keyPoints: keyPoints),
        const SizedBox(height: 12),
        _NoteBodyInfoSection(note: note),
        if (note.sourceMetadata.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SourceMetadataInfoSection(note: note),
        ],
        if (note.citations.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SourceReferencesInfoSection(note: note),
        ],
        if (note.transcript.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          _TranscriptPreviewInfoSection(transcript: note.transcript),
        ],
        const SizedBox(height: 100),
      ],
    );
  }
}
