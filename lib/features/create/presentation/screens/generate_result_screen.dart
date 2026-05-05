import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/ai/application/ai_orchestration_service.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';
import 'package:ogrenme_ui_clone/features/create/application/generate_result_actions.dart';
import 'package:ogrenme_ui_clone/features/create/domain/generation_models.dart';
import 'package:ogrenme_ui_clone/features/library/application/long_document_note_context_builder.dart';
import 'package:ogrenme_ui_clone/features/library/data/library_store.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/flashcard_demo_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/folder_picker_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/library_screen.dart';
import 'package:ogrenme_ui_clone/features/library/presentation/screens/quiz_practice_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/application/progress_tracker.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';

class GenerateResultScreen extends StatefulWidget {
  final GenerationResult result;

  const GenerateResultScreen({
    super.key,
    required this.result,
  });

  @override
  State<GenerateResultScreen> createState() => _GenerateResultScreenState();
}

class _GenerateResultScreenState extends State<GenerateResultScreen> {
  LibraryWork? _persistedNote;
  bool _isSaving = false;
  bool _isFeynmanLoading = false;

  Future<LibraryWork> _ensurePersistedNote() async {
    final existing = _persistedNote;
    if (existing != null) return existing;

    setState(() => _isSaving = true);
    try {
      final note = await persistGeneratedResultAsNote(widget.result);
      if (mounted) {
        setState(() => _persistedNote = note);
      } else {
        _persistedNote = note;
      }
      return note;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openLibrary() async {
    await ProgressTracker.addStudyMinutes(
      1,
      source: 'result_create_notes',
    );
    await _ensurePersistedNote();
    await FolderPickerScreen.saveSelectedFolderId(LibraryFolderOption.allNotesId);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      _buildRoute(const LibraryScreen()),
      (route) => false,
    );
  }

  Future<void> _openFlashcards() async {
    await ProgressTracker.addStudyMinutes(
      1,
      source: 'result_generate_flashcards',
    );
    await _ensurePersistedNote();
    if (!mounted) return;
    await Navigator.of(context).push(
      _buildRoute(const FlashcardDemoScreen()),
    );
  }

  Future<void> _openQuiz() async {
    await ProgressTracker.addStudyMinutes(
      1,
      source: 'result_create_quiz',
    );
    await _ensurePersistedNote();
    if (!mounted) return;
    await Navigator.of(context).push(
      _buildRoute(const QuizPracticeScreen()),
    );
  }

  Future<void> _showFeynmanExplanation() async {
    if (_isFeynmanLoading) return;
    setState(() => _isFeynmanLoading = true);

    try {
      final note = await _ensurePersistedNote();
      final noteContext = await LongDocumentNoteContextBuilder.build(
        note: note,
        targetChunks: 8,
        debugFlow: 'feynman.generate_result',
      );
      final output = await AiOrchestrationService.instance
          .generateFeynmanExplanationFromNote(
        context: noteContext,
      );
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => _FeynmanOutputSheet(output: output),
      );
    } on AiFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.userMessage)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _isFeynmanLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final busy = _isSaving || _isFeynmanLoading;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.generatedTopic)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F7FF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFDCE6FF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.source,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF5F6A8A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            result.title,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      result.summary,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: Color(0xFF2E3447),
                      ),
                    ),
                    if (result.keyPoints.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        context.l10n.keyPoints,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F6A8A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final point in result.keyPoints)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '- $point',
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: Color(0xFF2E3447),
                            ),
                          ),
                        ),
                    ],
                    if (result.sourceMetadata.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        context.l10n.sourceMetadata,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F6A8A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: result.sourceMetadata.entries
                            .map(
                              (entry) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F8FC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFFDCE2F0),
                                  ),
                                ),
                                child: Text(
                                  '${entry.key}: ${entry.value}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF47506A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (result.citations.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        context.l10n.sourceReferences,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F6A8A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final citation in result.citations)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFFDCE2F0),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                citation.label,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF39425C),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                citation.snippet,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.35,
                                  color: Color(0xFF2E3447),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('resultCreateNotesButton'),
                onPressed: busy ? null : _openLibrary,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.note_add_outlined),
                label: Text(context.l10n.createNotes),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('resultGenerateFlashcardsButton'),
                onPressed: busy ? null : _openFlashcards,
                icon: const Icon(Icons.style_outlined),
                label: const Text('Generate Flashcards'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('resultCreateQuizButton'),
                onPressed: busy ? null : _openQuiz,
                icon: const Icon(Icons.quiz_outlined),
                label: Text(context.l10n.createQuiz),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('resultExplainFeynmanButton'),
                onPressed: busy ? null : _showFeynmanExplanation,
                icon: _isFeynmanLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.psychology_alt_outlined),
                label: const Text('Explain with Feynman'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                key: const Key('resultBackHomeButton'),
                onPressed: busy
                    ? null
                    : () => Navigator.of(context).popUntil(
                          (route) => route.isFirst,
                        ),
                child: Text(context.l10n.backToHome),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Route<dynamic> _buildRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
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
    );
  }
}

class _FeynmanOutputSheet extends StatelessWidget {
  const _FeynmanOutputSheet({required this.output});

  final FeynmanOutput output;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.76,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_alt_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Explain with Feynman',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              output.simpleExplanation,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Color(0xFF242A38),
              ),
            ),
            _OutputList(
              title: 'Key concepts',
              items: output.keyConcepts,
            ),
            _OutputList(
              title: 'Likely misunderstandings',
              items: output.misunderstandings,
            ),
            _OutputList(
              title: 'Knowledge gaps',
              items: output.knowledgeGaps,
            ),
            _OutputList(
              title: 'Check questions',
              items: output.checkQuestions,
            ),
            if (output.nextStep.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Next step',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(output.nextStep),
            ],
          ],
        );
      },
    );
  }
}

class _OutputList extends StatelessWidget {
  const _OutputList({
    required this.title,
    required this.items,
  });

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 6),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('- $item'),
            ),
        ],
      ),
    );
  }
}
