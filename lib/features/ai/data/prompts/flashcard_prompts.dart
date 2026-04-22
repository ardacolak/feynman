import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class FlashcardPrompts {
  FlashcardPrompts._();

  static const String qualityFeedbackKey = 'quality_feedback';
  static const List<String> bannedFrontPatterns = <String>[
    'what is a key idea',
    'how would you summarize',
    'what should you remember',
    'which source detail supports',
  ];

  static AiPromptTemplate templateFor({
    required AiRequest request,
    required String promptVersion,
  }) {
    final qualityFeedback = request.metadata[qualityFeedbackKey]?.trim();
    return AiPromptTemplate(
      systemInstruction: _systemInstruction(request.responseLanguage),
      prompt: [
        'Prompt version: $promptVersion',
        'Create a titled set of 4 to 6 flashcards from this note.',
        'When RETRIEVED SOURCE CHUNKS are present, use them as the primary source of truth and treat the note summary/body as secondary scaffolding.',
        'When RETRIEVED SOURCE CHUNKS are present, cover at least 3 different chunk ids before reusing one.',
        'Do not let one page account for more than half of the cards when multiple pages are available.',
        'Prefer chunk mini summaries, concepts, relations, and excerpts over the note title.',
        'Treat the topic label as a weak hint only.',
        'Ignore numeric titles, filenames, and metadata-like labels if they appear.',
        'Keep prompts and answers useful for active recall.',
        'Each card must test a different concept, relation, component, technology, result, or misconception.',
        'Do not reuse the same concept with different wording.',
        'Avoid generic openings such as: ${bannedFrontPatterns.join(', ')}.',
        'If the note looks academic, prefer cards about the problem, goal, proposed approach, architecture/components, technologies/tools, results, and conclusion.',
        '- front must ask about one concrete concept from the note.',
        '- back must answer directly and specifically.',
        '- sourceSnippet must quote or closely paraphrase the supporting line from the note and include the chunk id when available.',
        '- Use a mix of definition, why, how-it-works, and comparison cards.',
        if (qualityFeedback != null && qualityFeedback.isNotEmpty) ...[
          '',
          'Retry feedback from validator:',
          qualityFeedback,
          'Regenerate the full flashcard set from scratch with different cards.',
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
      'You create concise grounded flashcards from notes.',
      'Base cards on the note content, not on filenames or metadata.',
      'Favor concept coverage and distinct evidence over generic study phrasing.',
      'Return JSON only with no markdown and no extra text.',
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
            'sourceSnippet': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'front',
            'back',
            'hint',
            'sourceSnippet',
          ],
          'additionalProperties': false,
        },
      },
    },
    'required': <String>['title', 'cards'],
    'additionalProperties': false,
  };
}
