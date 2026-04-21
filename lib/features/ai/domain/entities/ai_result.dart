import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_outputs.dart';

// ── Structured sub-types ────────────────────────────────────────────────────

class AiQuizQuestion {
  const AiQuizQuestion({
    this.type = '',
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.sourceSnippet,
  });

  final String type;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String sourceSnippet;
}

class AiFlashcard {
  const AiFlashcard({
    required this.prompt,
    required this.answer,
    required this.hint,
    required this.sourceSnippet,
  });

  final String prompt;
  final String answer;
  final String hint;
  final String sourceSnippet;
}

/// A single conceptual gap detected during Feynman evaluation.
class AiEvaluationGap {
  const AiEvaluationGap({
    required this.title,
    required this.detail,
    required this.actionLabel,
    required this.rewriteHint,
  });

  final String title;
  final String detail;
  final String actionLabel;
  final String rewriteHint;
}

/// Typed result for [AiAction.evaluateExplanation].
/// Stored in [AiResult.evaluation] when the action is an evaluation.
class AiEvaluation {
  const AiEvaluation({
    required this.clarityScore,
    required this.completenessScore,
    required this.strengths,
    required this.gaps,
    required this.coachMessage,
    required this.nextStepHint,
  });

  /// 0–100. How clearly the student explained the concept.
  final int clarityScore;

  /// 0–100. How completely the student covered the key points.
  final int completenessScore;

  final List<String> strengths;
  final List<AiEvaluationGap> gaps;

  /// A motivating, coach-like paragraph of feedback.
  final String coachMessage;

  /// One concrete next improvement action.
  final String nextStepHint;
}

// ── Main result type ─────────────────────────────────────────────────────────

class AiResult {
  const AiResult({
    required this.action,
    required this.text,
    this.title,
    this.summary,
    this.simplifiedText,
    this.quizQuestions = const <AiQuizQuestion>[],
    this.flashcards = const <AiFlashcard>[],
    this.keyPoints = const <String>[],
    this.evaluation,
    this.feynmanOutput,
    this.promptTokenCount,
    this.outputTokenCount,
    this.totalTokenCount,
    this.fromCache = false,
  });

  final AiAction action;

  /// Primary text payload. For structured actions this is the raw JSON string.
  /// For chat/coach actions this is the plain-text reply.
  /// For [AiAction.generateNoteFromSource] this is the full note body.
  final String text;

  final String? title;
  final String? summary;
  final String? simplifiedText;
  final List<AiQuizQuestion> quizQuestions;
  final List<AiFlashcard> flashcards;

  /// Populated for [AiAction.generateNoteFromSource].
  final List<String> keyPoints;

  /// Populated for [AiAction.evaluateExplanation].
  final AiEvaluation? evaluation;

  /// Populated for a generated Feynman-style explanation of a note.
  final FeynmanOutput? feynmanOutput;

  final int? promptTokenCount;
  final int? outputTokenCount;
  final int? totalTokenCount;
  final bool fromCache;

  AiResult copyWith({
    String? text,
    String? title,
    String? summary,
    String? simplifiedText,
    List<AiQuizQuestion>? quizQuestions,
    List<AiFlashcard>? flashcards,
    List<String>? keyPoints,
    AiEvaluation? evaluation,
    FeynmanOutput? feynmanOutput,
    int? promptTokenCount,
    int? outputTokenCount,
    int? totalTokenCount,
    bool? fromCache,
  }) {
    return AiResult(
      action: action,
      text: text ?? this.text,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      simplifiedText: simplifiedText ?? this.simplifiedText,
      quizQuestions: quizQuestions ?? this.quizQuestions,
      flashcards: flashcards ?? this.flashcards,
      keyPoints: keyPoints ?? this.keyPoints,
      evaluation: evaluation ?? this.evaluation,
      feynmanOutput: feynmanOutput ?? this.feynmanOutput,
      promptTokenCount: promptTokenCount ?? this.promptTokenCount,
      outputTokenCount: outputTokenCount ?? this.outputTokenCount,
      totalTokenCount: totalTokenCount ?? this.totalTokenCount,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}
