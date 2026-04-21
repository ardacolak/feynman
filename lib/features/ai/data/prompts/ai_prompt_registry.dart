import 'package:ogrenme_ui_clone/features/ai/data/prompts/explain_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/feynman_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/flashcard_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/generation_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/quiz_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/data/prompts/summarize_prompts.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class AiPromptTemplate {
  const AiPromptTemplate({
    required this.systemInstruction,
    required this.prompt,
    this.responseJsonSchema,
  });

  final String systemInstruction;
  final String prompt;
  final Map<String, Object?>? responseJsonSchema;
}

class AiPromptRegistry {
  const AiPromptRegistry();

  AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    switch (request.action) {
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
        return SummarizePrompts.templateFor(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.explainText:
      case AiAction.askAboutNote:
        return ExplainPrompts.templateFor(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.generateQuiz:
        return QuizPrompts.templateFor(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.generateFlashcards:
        return FlashcardPrompts.templateFor(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.generateFeynmanExplanation:
        return FeynmanPrompts.generateExplanation(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.evaluateExplanation:
        return FeynmanPrompts.evaluateExplanation(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.coachFollowUp:
        return FeynmanPrompts.coachFollowUp(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.generateReviewPlan:
        return FeynmanPrompts.generateReviewPlan(
          request: request,
          promptVersion: promptVersion,
        );
      case AiAction.generateNoteFromSource:
        return GenerationPrompts.noteFromSource(
          request: request,
          promptVersion: promptVersion,
        );
    }
  }
}
