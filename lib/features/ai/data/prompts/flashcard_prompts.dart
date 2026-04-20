import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class FlashcardPrompts {
  FlashcardPrompts._();

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    return AiPromptTemplate(
      systemInstruction: 'You create concise grounded flashcards from notes.',
      prompt: [
        'Prompt version: $promptVersion',
        'Create 4 to 6 flashcards from this note.',
        'Use only the note. Keep prompts and answers useful for active recall.',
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
      'flashcards': <String, Object?>{
        'type': 'array',
        'minItems': 4,
        'maxItems': 6,
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'prompt': <String, Object?>{'type': 'string'},
            'answer': <String, Object?>{'type': 'string'},
            'hint': <String, Object?>{'type': 'string'},
            'sourceSnippet': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'prompt',
            'answer',
            'hint',
            'sourceSnippet',
          ],
          'additionalProperties': false,
        },
      },
    },
    'required': <String>['flashcards'],
    'additionalProperties': false,
  };
}
