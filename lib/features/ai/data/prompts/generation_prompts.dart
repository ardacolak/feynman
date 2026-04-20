import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class GenerationPrompts {
  GenerationPrompts._();

  static AiPromptTemplate noteFromSource({
    required AiRequest request,
    required String promptVersion,
  }) {
    final sourceLabel = request.metadata['source_label'];
    final lang = request.responseLanguage;
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (sourceLabel != null && sourceLabel.trim().isNotEmpty)
          'Source type: ${sourceLabel.trim()}',
        '',
        'Source material:',
        request.input,
        '',
        'Create a structured study note from this source material. '
            'Use only facts present in the source. '
            'Return JSON only — no markdown, no extra text.',
      ].join('\n'),
      responseJsonSchema: _noteSchema,
    );
  }

  static String _buildSystemInstruction(String? lang) {
    final parts = <String>[
      'You are a precise study note generator.',
      'Create structured notes from source material.',
      'Only use information present in the source — never add external knowledge.',
      'Be concise but thorough. Write in full sentences.',
    ];
    if (lang != null && lang.trim().isNotEmpty) {
      parts.add('Always respond in the language with BCP-47 code: $lang');
    }
    return parts.join('\n');
  }

  static const Map<String, Object?> _noteSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'title': <String, Object?>{'type': 'string'},
      'summary': <String, Object?>{'type': 'string'},
      'key_points': <String, Object?>{
        'type': 'array',
        'minItems': 2,
        'maxItems': 8,
        'items': <String, Object?>{'type': 'string'},
      },
      'note_body': <String, Object?>{'type': 'string'},
    },
    'required': <String>['title', 'summary', 'key_points', 'note_body'],
    'additionalProperties': false,
  };
}
