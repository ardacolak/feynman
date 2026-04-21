import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class FlashcardPrompts {
  FlashcardPrompts._();

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    return AiPromptTemplate(
      systemInstruction: _systemInstruction(request.responseLanguage),
      prompt: [
        'Prompt version: $promptVersion',
        'Create a titled set of 4 to 6 flashcards from this note.',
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

  static String _systemInstruction(String? lang) {
    final parts = <String>[
      'You create concise grounded flashcards from notes.',
      'Return JSON only, no markdown, no extra text.',
    ];
    if (lang != null && lang.trim().isNotEmpty) {
      parts.add('Always respond in the language with BCP-47 code: $lang');
    }
    return parts.join('\n');
  }

  static const Map<String, Object?> _schema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'title': <String, Object?>{'type': 'string'},
      'cards': <String, Object?>{
        'type': 'array',
        'minItems': 4,
        'maxItems': 6,
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'front': <String, Object?>{'type': 'string'},
            'back': <String, Object?>{'type': 'string'},
            'hint': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'front',
            'back',
            'hint',
          ],
          'additionalProperties': false,
        },
      },
    },
    'required': <String>['title', 'cards'],
    'additionalProperties': false,
  };
}
