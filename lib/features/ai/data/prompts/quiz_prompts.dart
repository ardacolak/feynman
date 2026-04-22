import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class QuizPrompts {
  QuizPrompts._();

  static const String cacheProfile = 'diverse_v2';
  static const String retryMetadataKey = 'quiz_retry_issues';
  static const String qualityFeedbackKey = 'quality_feedback';
  static const List<String> requiredQuestionTypes = <String>[
    'definition',
    'cause_effect',
    'scenario',
    'application',
    'comparison',
  ];
  static const List<String> supportedQuestionTypes = <String>[
    ...requiredQuestionTypes,
    'true_false',
    'factual_multiple_choice',
    'misconception_check',
  ];
  static const List<String> bannedOpenings = <String>[
    'which key point is included',
    'which option best summarizes',
    'which statement belongs',
    'which source-backed detail supports',
  ];

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    final retryIssues = request.metadata[retryMetadataKey]?.trim();
    final qualityFeedback = request.metadata[qualityFeedbackKey]?.trim();
    return AiPromptTemplate(
      systemInstruction: _systemInstruction(request.responseLanguage),
      prompt: [
        'Prompt version: $promptVersion',
        'Generate a titled quiz with 5 to 8 questions grounded only in the note.',
        'When RETRIEVED SOURCE CHUNKS are present, use them as the primary evidence and treat the note summary/body as secondary scaffolding.',
        'When RETRIEVED SOURCE CHUNKS are present, draw questions from at least 3 different chunk ids and different sections/page ranges whenever possible.',
        'Do not let one page account for more than half of the questions when multiple pages are available.',
        'Use chunk mini summaries, concepts, relations, and excerpts to guarantee coverage across the long document.',
        'Ignore numeric titles, filenames, and metadata-like labels if they appear.',
        'Each question must use a different question type.',
        'Use these distinct types without repeating any type:',
        ...requiredQuestionTypes.map((type) => '- $type'),
        'If the note supports more variety, you may also use:',
        ...supportedQuestionTypes
            .where((type) => !requiredQuestionTypes.contains(type))
            .map((type) => '- $type'),
        'Rules:',
        '- No two questions may have the same structure.',
        '- Use different sentence styles for each question.',
        '- Avoid repeating phrasing patterns.',
        '- Never use openings like: ${bannedOpenings.join(', ')}.',
        '- Focus on understanding, reasoning, and application rather than simple recall.',
        '- Keep every prompt short, clear, and natural.',
        '- Each question must have exactly 4 options and exactly 1 correct answer.',
        '- Explanations should be one concise sentence.',
        '- sourceSnippet must quote or closely paraphrase the exact supporting idea from the note.',
        '- sourceSnippet must include the chunk id when available.',
        '- If the note is academic or PDF-based, cover as many of these axes as the note supports: concept, objective, approach, architecture/component, technology/tool, result/evaluation, scenario.',
        if (retryIssues != null && retryIssues.isNotEmpty) ...[
          '',
          'Retry feedback from validator:',
          retryIssues,
          'Regenerate the full quiz from scratch. Do not reuse the previous structures.',
        ],
        if (qualityFeedback != null && qualityFeedback.isNotEmpty) ...[
          '',
          'Additional quality feedback:',
          qualityFeedback,
          'Fix those issues before returning the new quiz.',
        ],
        if ((request.title ?? '').trim().isNotEmpty)
          'Topic label: ${request.title!.trim()}',
        '',
        'Note',
        request.input,
      ].join('\n'),
      responseJsonSchema: _schema,
    );
  }

  static String _systemInstruction(String? lang) {
    final parts = <String>[
      'You create grounded, varied multiple-choice study questions from notes.',
      'Base questions on the note content, not on filenames or metadata.',
      'Return JSON only with no markdown and no extra text.',
      'Every quiz must include diverse question types and varied sentence structures.',
      'Semantic duplication is not allowed even when wording changes.',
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
      'questions': <String, Object?>{
        'type': 'array',
        'minItems': 5,
        'maxItems': 8,
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'type': <String, Object?>{
              'type': 'string',
              'enum': supportedQuestionTypes,
            },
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
            'type',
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
    'required': <String>['title', 'questions'],
    'additionalProperties': false,
  };
}
