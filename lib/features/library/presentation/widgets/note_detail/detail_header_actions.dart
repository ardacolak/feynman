part of '../../screens/note_detail_screen.dart';

class _DetailHeaderArea extends StatelessWidget {
  final LibraryWork note;
  final String dateText;
  final String folderName;
  final VoidCallback onBack;
  final VoidCallback onMore;
  final VoidCallback onAddTo;

  const _DetailHeaderArea({
    required this.note,
    required this.dateText,
    required this.folderName,
    required this.onBack,
    required this.onMore,
    required this.onAddTo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const Spacer(),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFECEEF7),
                borderRadius: BorderRadius.circular(17),
              ),
              alignment: Alignment.center,
              child: const Text('\u{1F9E0}', style: TextStyle(fontSize: 18)),
            ),
            const Spacer(),
            IconButton(
              onPressed: onMore,
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          ],
        ),
        Text(
          note.title,
          key: const Key('noteDetailTitle'),
          style: const TextStyle(
            fontSize: 24,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                dateText,
                style: const TextStyle(
                  color: Color(0xFF7D8495),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: InkWell(
                  key: const Key('noteDetailAddToButton'),
                  onTap: onAddTo,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 190),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_rounded,
                          size: 16,
                          color: Color(0xFF8A90EA),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            context.l10n.addToFolderLabel(folderName),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetailActionSections extends StatelessWidget {
  final bool showPremiumAiActions;
  final VoidCallback onFlashcards;
  final VoidCallback onQuiz;
  final VoidCallback onMindMap;
  final VoidCallback onTranscript;
  final VoidCallback? onTranslate;
  final VoidCallback? onExplain;
  final VoidCallback onEdit;

  const _DetailActionSections({
    required this.showPremiumAiActions,
    required this.onFlashcards,
    required this.onQuiz,
    required this.onMindMap,
    required this.onTranscript,
    required this.onTranslate,
    required this.onExplain,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SectionActions(
          title: context.l10n.memoryPracticeSection,
          children: [
            _ActionCard(
              key: const Key('noteActionFlashcards'),
              title: context.l10n.flashcardsFeature,
              palette: _ActionCardPalette.flashcards,
              artwork: const _FlashcardsActionArtwork(),
              onTap: onFlashcards,
            ),
            _ActionCard(
              key: const Key('noteActionQuiz'),
              title: context.l10n.quizFeature,
              palette: _ActionCardPalette.quiz,
              artwork: const _QuizActionArtwork(),
              onTap: onQuiz,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SectionActions(
          title: context.l10n.visualSection,
          children: [
            _ActionCard(
              key: const Key('noteActionMindMap'),
              title: context.l10n.mindMapFeature,
              palette: _ActionCardPalette.visual,
              artwork: const _MindMapActionArtwork(),
              onTap: onMindMap,
            ),
            _ActionCard(
              key: const Key('noteActionTranscript'),
              title: context.l10n.transcriptFeature,
              palette: _ActionCardPalette.visual,
              artwork: const _TranscriptActionArtwork(),
              onTap: onTranscript,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SectionActions(
          title: context.l10n.actionsSection,
          children: [
            if (showPremiumAiActions)
              _ActionCard(
                key: const Key('noteActionExplain'),
                title: 'Explain with Feynman',
                palette: _ActionCardPalette.actions,
                artwork: const _ExplainActionArtwork(),
                onTap: onExplain ?? () {},
              ),
            if (showPremiumAiActions)
              _ActionCard(
                key: const Key('noteActionTranslate'),
                title: context.l10n.translateFeatureLabel,
                palette: _ActionCardPalette.actions,
                artwork: const _TranslateActionArtwork(),
                onTap: onTranslate ?? () {},
              ),
            _ActionCard(
              key: const Key('noteActionEdit'),
              title: context.l10n.editNotesAction,
              palette: _ActionCardPalette.actions,
              artwork: const _EditActionArtwork(),
              onTap: onEdit,
            ),
          ],
        ),
      ],
    );
  }
}
