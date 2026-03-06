import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/library_screen.dart';
import 'package:ogrenme_ui_clone/progress/progress_tracker.dart';

class GenerateResultScreen extends StatelessWidget {
  final String source;
  final String seedText;
  const GenerateResultScreen({
    super.key,
    required this.source,
    required this.seedText,
  });

  String _buildTopic() {
    final normalized = seedText.trim();
    if (normalized.isEmpty) {
      return '$source Summary Topic';
    }

    final words = normalized
        .replaceAll(RegExp(r'[^a-zA-Z0-9 ]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return '$source Learning Topic';

    final picked = words.take(3).join(' ');
    return 'Understanding $picked with Step-by-Step Notes';
  }

  @override
  Widget build(BuildContext context) {
    final topic = _buildTopic();
    return Scaffold(
      appBar: AppBar(title: const Text('Generated Topic')),
      body: Padding(
        padding: const EdgeInsets.all(20),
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
                    source,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF5F6A8A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    topic,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ],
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
                    if (!context.mounted) return;
                    addGeneratedLibraryWork(title: topic);
                    Navigator.of(context).pushAndRemoveUntil(
                      _buildRoute(const LibraryScreen()),
                      (route) => route.isFirst,
                    );
                  },
                  child: const Text('Create Notes'),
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
                  _showSnack(context, 'Create Quiz started');
                },
                child: const Text('Create Quiz'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                key: const Key('resultBackHomeButton'),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Back to Home'),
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
