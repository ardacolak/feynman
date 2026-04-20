import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class QuizPrompts {
  QuizPrompts._();

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    return AiPromptTemplate(
      systemInstruction:
          'You create grounded multiple-choice study questions from notes.',
      prompt: [
        'Prompt version: $promptVersion',
        'Create 3 to 5 multiple-choice questions from the note.',
        'Each question must have exactly 4 options and one correct answer.',
        'Use only the note. Keep explanations short.',
        if ((request.title ?? '').trim().isNotEmpty)
          'Title: ${request.title!.trim()}',
        '',
        'Note',
        request.input,
      ].join('\n'),
      responseJsonSchema: _schema,
    );
  }

  static const Map<String, Object?> _schema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'questions': <String, Object?>{
        'type': 'array',
        'minItems': 3,
        'maxItems': 5,
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'prompt': <String, Object?>{'type': 'string'},
            'options': <String, Object?>{
              'type': 'array',
              'minItems': 4,
              'maxItems': 4,
              'items': <String, Object?>{'type': 'string'},
            },
            'correctIndex': <String, Object?>{'type': 'integer'},
            'explanation': <String, Object?>{'type': 'string'},
            'sourceSnippet': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'prompt',
            'options',
            'correctIndex',
            'explanation',
            'sourceSnippet',
          ],
          'additionalProperties': false,
        },
      },
    },
    'required': <String>['questions'],
    'additionalProperties': false,
  };
}
