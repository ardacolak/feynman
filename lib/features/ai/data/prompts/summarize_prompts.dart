import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class SummarizePrompts {
  SummarizePrompts._();

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    switch (request.action) {
      case AiAction.summarizeText:
        return AiPromptTemplate(
          systemInstruction: _systemInstruction,
          prompt: _withInput(
            promptVersion: promptVersion,
            task:
                'Summarize the text into a concise study note. Keep only supported facts.',
            input: request.input,
          ),
          responseJsonSchema: _summarySchema,
        );
      case AiAction.simplifyText:
        return AiPromptTemplate(
          systemInstruction: _systemInstruction,
          prompt: _withInput(
            promptVersion: promptVersion,
            task:
                'Rewrite the text in simpler language for a student. Preserve the meaning.',
            input: request.input,
          ),
        );
      case AiAction.suggestTitle:
        return AiPromptTemplate(
          systemInstruction: _systemInstruction,
          prompt: _withInput(
            promptVersion: promptVersion,
            task:
                'Suggest one short, specific title for this study note. Return only the title.',
            input: request.input,
          ),
        );
      case AiAction.explainText:
      case AiAction.generateQuiz:
      case AiAction.generateFlashcards:
      case AiAction.askAboutNote:
      case AiAction.generateFeynmanExplanation:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
      case AiAction.generateNoteFromSource:
        throw ArgumentError('Unsupported summarize prompt action.');
    }
  }

  static String _withInput({
    required String promptVersion,
    required String task,
    required String input,
  }) {
    return [
      'Prompt version: $promptVersion',
      task,
      'Do not add facts that are not in the text.',
      '',
      'Text',
      input,
    ].join('\n');
  }

  static const String _systemInstruction =
      'You are a careful study assistant. Produce compact, grounded outputs.';

  static const Map<String, Object?> _summarySchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'title': <String, Object?>{'type': 'string'},
      'summary': <String, Object?>{'type': 'string'},
    },
    'required': <String>['title', 'summary'],
    'additionalProperties': false,
  };
}
