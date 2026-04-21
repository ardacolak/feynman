import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';
import 'package:ogrenme_ui_clone/features/ai/presentation/providers/ai_action_controller.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('AiActionController exposes loading and success through provider',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AiActionController(repository: _FakeAiRepository()),
          child: Builder(
            builder: (context) {
              final controller = context.watch<AiActionController>();
              return Column(
                children: [
                  Text(controller.status.name),
                  if (controller.result != null) Text(controller.result!.text),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<AiActionController>()
                          .summarizeText('Some useful study text.');
                    },
                    child: const Text('Run'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('idle'), findsOneWidget);
    await tester.tap(find.text('Run'));
    await tester.pump();
    expect(find.text('loading'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('success'), findsOneWidget);
    expect(find.text('Short summary'), findsOneWidget);
  });
}

class _FakeAiRepository implements AiRepository {
  @override
  Future<AiResult> summarizeText({required String text, String? title}) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return const AiResult(
      action: AiAction.summarizeText,
      text: 'Short summary',
      summary: 'Short summary',
    );
  }

  @override
  Future<AiResult> askAboutNote({
    required String note,
    required String question,
    List<String> history = const <String>[],
    NoteContext? context,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> coachFollowUp({
    required NoteContext context,
    required String userMessage,
    List<String> history = const <String>[],
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> evaluateExplanation({
    required NoteContext context,
    required String userExplanation,
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> explainText({required String text, String? title}) =>
      throw UnimplementedError();

  @override
  Future<AiResult> generateFlashcards({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? outputLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> generateQuiz({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> generateReviewPlan({
    required NoteContext context,
    required String gapSummary,
    String? responseLanguage,
  }) =>
      throw UnimplementedError();

  @override
  Future<AiResult> simplifyText({required String text}) =>
      throw UnimplementedError();

  @override
  Future<AiResult> suggestTitle({required String text}) =>
      throw UnimplementedError();
}
