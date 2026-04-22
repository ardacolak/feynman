import 'package:ogrenme_ui_clone/features/ai/data/prompts/ai_prompt_registry.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class FeynmanPrompts {
  FeynmanPrompts._();

  static const String qualityFeedbackKey = 'quality_feedback';

  static const String _coachPersona =
      'You are a Feynman learning coach. You are encouraging, kind, and professional. '
      'You speak like a patient exam coach who genuinely wants the student to succeed. '
      'You only reference the provided note context. '
      'You never invent facts that are not in the note. '
      'If the student asks about something outside the note, say: '
      '"That topic is not covered in your current note." '
      'Keep your feedback concise, specific, and actionable.';

  static AiPromptTemplate evaluateExplanation({
    required AiRequest request,
    required String promptVersion,
  }) {
    final context = request.noteContext;
    final lang = request.responseLanguage;
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (context != null) context.toPromptContext(),
        '',
        "The student's explanation (evaluate this only against the note above):",
        request.input,
        '',
        'Evaluate using the Feynman Technique. '
            'Return JSON only — no markdown, no extra text.',
      ].join('\n'),
      responseJsonSchema: _evaluationSchema,
    );
  }

  static AiPromptTemplate generateExplanation({
    required AiRequest request,
    required String promptVersion,
  }) {
    final context = request.noteContext;
    final lang = request.responseLanguage;
    final qualityFeedback = request.metadata[qualityFeedbackKey]?.trim();
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (context != null) context.toPromptContext() else request.input,
        '',
        'Explain this note with the Feynman technique for a learner.',
        'Use only the note. Prefer the global summary, concept graph, section map, and retrieved chunks when present.',
        'Use simple words, but separate the important concepts, give a concrete example from the source, and name likely misunderstandings.',
        'If the note is academic, explain the problem, approach, components, technologies, and results in plain language when those details are present.',
        'Avoid generic filler such as "this note discusses" unless followed by concrete content.',
        if (qualityFeedback != null && qualityFeedback.isNotEmpty) ...[
          '',
          'Retry feedback from validator:',
          qualityFeedback,
          'Regenerate a stronger explanation grounded more directly in the note.',
        ],
        'Return JSON only, no markdown, no extra text.',
      ].join('\n'),
      responseJsonSchema: _explanationSchema,
    );
  }

  static AiPromptTemplate coachFollowUp({
    required AiRequest request,
    required String promptVersion,
  }) {
    final context = request.noteContext;
    final lang = request.responseLanguage;
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (context != null) context.toPromptContext(),
        '',
        if (request.history.isNotEmpty) ...[
          'Session history:',
          ...request.history.take(8).map((e) => '  $e'),
          '',
        ],
        'Student message:',
        request.input,
        '',
        'Respond as the Feynman coach. '
            'Help the student understand better — do not give direct answers. '
            'Guide them to discover the answer themselves.',
      ].join('\n'),
    );
  }

  static AiPromptTemplate generateReviewPlan({
    required AiRequest request,
    required String promptVersion,
  }) {
    final context = request.noteContext;
    final lang = request.responseLanguage;
    return AiPromptTemplate(
      systemInstruction: _buildSystemInstruction(lang),
      prompt: [
        'Prompt version: $promptVersion',
        if (context != null) context.toPromptContext(),
        '',
        'Weak areas identified in this session:',
        request.input,
        '',
        'Create a concise adaptive review plan. Include: '
            'specific review steps, a practice technique for each gap, '
            'and a suggested short schedule (e.g. 3 days). '
            'Keep it practical and encouraging. Plain text only.',
      ].join('\n'),
    );
  }

  static String _buildSystemInstruction(String? lang) {
    final parts = [_coachPersona];
    if (lang != null && lang.trim().isNotEmpty) {
      parts.add('Always respond in the language with BCP-47 code: $lang');
    }
    return parts.join('\n');
  }

  static const Map<String, Object?> _evaluationSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'clarity_score': <String, Object?>{'type': 'integer'},
      'completeness_score': <String, Object?>{'type': 'integer'},
      'strengths': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{'type': 'string'},
      },
      'gaps': <String, Object?>{
        'type': 'array',
        'items': <String, Object?>{
          'type': 'object',
          'properties': <String, Object?>{
            'title': <String, Object?>{'type': 'string'},
            'detail': <String, Object?>{'type': 'string'},
            'action_label': <String, Object?>{'type': 'string'},
            'rewrite_hint': <String, Object?>{'type': 'string'},
          },
          'required': <String>[
            'title',
            'detail',
            'action_label',
            'rewrite_hint'
          ],
          'additionalProperties': false,
        },
      },
      'coach_message': <String, Object?>{'type': 'string'},
      'next_step_hint': <String, Object?>{'type': 'string'},
    },
    'required': <String>[
      'clarity_score',
      'completeness_score',
      'strengths',
      'gaps',
      'coach_message',
      'next_step_hint',
    ],
    'additionalProperties': false,
  };

  static const Map<String, Object?> _explanationSchema = <String, Object?>{
    'type': 'object',
    'properties': <String, Object?>{
      'simple_explanation': <String, Object?>{'type': 'string'},
      'key_concepts': <String, Object?>{
        'type': 'array',
        'minItems': 2,
        'maxItems': 8,
        'items': <String, Object?>{'type': 'string'},
      },
      'misunderstandings': <String, Object?>{
        'type': 'array',
        'minItems': 1,
        'maxItems': 6,
        'items': <String, Object?>{'type': 'string'},
      },
      'knowledge_gaps': <String, Object?>{
        'type': 'array',
        'minItems': 1,
        'maxItems': 6,
        'items': <String, Object?>{'type': 'string'},
      },
      'check_questions': <String, Object?>{
        'type': 'array',
        'minItems': 2,
        'maxItems': 5,
        'items': <String, Object?>{'type': 'string'},
      },
      'next_step': <String, Object?>{'type': 'string'},
    },
    'required': <String>[
      'simple_explanation',
      'key_concepts',
      'misunderstandings',
      'knowledge_gaps',
      'check_questions',
      'next_step',
    ],
    'additionalProperties': false,
  };
}
