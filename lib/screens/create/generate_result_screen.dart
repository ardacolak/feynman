import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/library/library_store.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';

class GenerateResultScreen extends StatelessWidget {
  final GenerationResult result;
  const GenerateResultScreen({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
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
                        borderRadius: BorderRadius.circular(16),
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
                                  borderRadius: BorderRadius.circular(12),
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
                            borderRadius: BorderRadius.circular(12),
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
              child: ElevatedButton(
                key: const Key('resultCreateNotesButton'),
                onPressed: () async {
                  await ProgressTracker.addStudyMinutes(
                    1,
                    source: 'result_create_notes',
                  );
                  await addGeneratedLibraryWork(
                    title: result.title,
                    source: result.source,
                    seedText: result.summary,
                    transcript: result.transcript,
                    editableBody: result.noteBody,
                    summary: result.summary,
                    keyPoints: result.keyPoints,
                    sourceMetadata: result.sourceMetadata,
                    citations: result.citations,
                    sourceArtifactId: result.sourceArtifactId,
                    generationRecordId: result.generationRecordId,
                  );
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    _buildRoute(const LibraryScreen()),
                    (route) => false,
                  );
                },
                child: Text(context.l10n.createNotes),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('resultCreateQuizButton'),
                onPressed: () async {
                  await ProgressTracker.addStudyMinutes(
                    1,
                    source: 'result_create_quiz',
                  );
                  if (!context.mounted) return;
                  _showSnack(context, context.l10n.createQuizStarted);
                },
                child: Text(context.l10n.createQuiz),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                key: const Key('resultBackHomeButton'),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: Text(context.l10n.backToHome),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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
