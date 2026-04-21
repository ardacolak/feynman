import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class ExplainPrompts {
  ExplainPrompts._();

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    switch (request.action) {
      case AiAction.explainText:
        return AiPromptTemplate(
          systemInstruction: _systemInstruction,
          prompt: [
            'Prompt version: $promptVersion',
            'Explain this note clearly using only the provided text.',
            if ((request.title ?? '').trim().isNotEmpty)
              'Title: ${request.title!.trim()}',
            '',
            'Note',
            request.input,
          ].join('\n'),
        );
      case AiAction.askAboutNote:
        return AiPromptTemplate(
          systemInstruction: _systemInstruction,
          prompt: [
            'Prompt version: $promptVersion',
            'Answer the user question using only the note.',
            'If the note does not support the answer, say that clearly.',
            '',
            if (request.history.isNotEmpty) ...[
              'Recent history',
              ...request.history.take(8).map((entry) => '- $entry'),
              '',
            ],
            'Question',
            request.question?.trim() ?? '',
            '',
            'Note',
            request.input,
          ].join('\n'),
        );
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
      case AiAction.generateQuiz:
      case AiAction.generateFlashcards:
      case AiAction.generateFeynmanExplanation:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
      case AiAction.generateNoteFromSource:
        throw ArgumentError('Unsupported explain prompt action.');
    }
  }

  static const String _systemInstruction =
      'You are a grounded tutor for saved study notes. Do not guess.';
}
