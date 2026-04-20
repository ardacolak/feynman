import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';

class AiRequest {
  const AiRequest({
    required this.action,
    required this.input,
    this.noteContext,
    this.responseLanguage,
    this.title,
    this.question,
    this.history = const <String>[],
    this.metadata = const <String, String>{},
  });

  final AiAction action;

  /// Primary text input (raw source text, user explanation, or question body).
  final String input;

  /// When set, the prompt builder grounds the AI response in this note.
  /// Required for all note-scoped actions (evaluateExplanation, coachFollowUp,
  /// generateReviewPlan, generateQuiz, generateFlashcards, askAboutNote).
  final NoteContext? noteContext;

  /// BCP-47 language code (e.g. 'en', 'tr', 'de').
  /// When set, prompts instruct the model to respond in this language.
  final String? responseLanguage;

  final String? title;
  final String? question;
  final List<String> history;
  final Map<String, String> metadata;
}
