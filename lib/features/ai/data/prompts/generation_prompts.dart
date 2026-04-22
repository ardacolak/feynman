import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class GenerationPrompts {
  GenerationPrompts._();

  static const String qualityFeedbackKey = 'quality_feedback';

  static AiPromptTemplate noteFromSource({
    required AiRequest request,
    required String promptVersion,
  }) {
    final sourceLabel = request.metadata['source_label'];
    final sourceKind = request.metadata['source_kind'];
    final qualityFeedback = request.metadata[qualityFeedbackKey]?.trim();
    final lang = request.responseLanguage;
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (sourceLabel != null && sourceLabel.trim().isNotEmpty)
          'Source type: ${sourceLabel.trim()}',
        if (sourceKind == 'pdf')
          'PDF mode: infer the real topic from the extracted body text, not from filenames or upload metadata.',
        '',
        'Source material:',
        request.input,
        '',
        'Create a structured study note from this source material. '
            'Use only facts present in the source. '
            'If the source looks like a PDF, prioritize the title candidate, abstract, and opening sections. '
            'When the source is academic, explicitly capture the problem, goal, proposed approach, architecture/components, technologies/tools, results/evaluation, and conclusion when those details are present. '
            'Ignore filenames, page counts, extraction labels, journal headers, dates, emails, and citation boilerplate unless they are central to the topic. '
            'Never use a numeric or metadata-like label as the study title. '
            'Return JSON only with no markdown and no extra text.',
        if (qualityFeedback != null && qualityFeedback.isNotEmpty) ...[
          '',
          'Retry feedback from validator:',
          qualityFeedback,
          'Regenerate the note from scratch and fix those issues.',
        ],
      ].join('\n'),
      responseJsonSchema: _noteSchema,
    );
  }

  static String _buildSystemInstruction(String? lang) {
    final parts = <String>[
      'You are a precise study note generator.',
      'Create structured notes from source material.',
      'Only use information present in the source and never add external knowledge.',
      'Be concise but thorough. Write in full sentences.',
      'Prefer semantic topic extraction over metadata or filenames.',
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
