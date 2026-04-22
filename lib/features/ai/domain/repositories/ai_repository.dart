import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/note_context.dart';

abstract class AiRepository {
  // ── Free / quota-limited ────────────────────────────────────────────────

  Future<AiResult> summarizeText({
    required String text,
    String? title,
  });

  Future<AiResult> simplifyText({
    required String text,
  });

  Future<AiResult> suggestTitle({
    required String text,
  });

  /// Creates a structured note (title, summary, keyPoints, noteBody) from raw
  /// source text. Quota-limited for free users; unlimited for premium.
  Future<AiResult> generateNoteFromSource({
    required String sourceText,
    String? sourceLabel,
    String? sourceKind,
    String? outputLanguage,
  });

  // ── Premium — note actions ───────────────────────────────────────────────

  Future<AiResult> explainText({
    required String text,
    String? title,
  });

  Future<AiResult> generateQuiz({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  });

  Future<AiResult> generateFlashcards({
    required String text,
    String? title,
    NoteContext? context,
    String? responseLanguage,
  });

  Future<AiResult> askAboutNote({
    required String note,
    required String question,
    List<String> history,
    NoteContext? context,
  });

  Future<AiResult> generateFeynmanExplanationFromNote({
    required NoteContext context,
    String? responseLanguage,
  });

  // ── Premium — Feynman coach (always note-scoped) ────────────────────────

  /// Evaluates the student's explanation of the given note using the Feynman
  /// technique. Returns an [AiResult] with [AiResult.evaluation] populated.
  Future<AiResult> evaluateExplanation({
    required NoteContext context,
    required String userExplanation,
    String? responseLanguage,
  });

  /// Single-turn coaching follow-up within an active Feynman session.
  Future<AiResult> coachFollowUp({
    required NoteContext context,
    required String userMessage,
    List<String> history,
    String? responseLanguage,
  });

  /// Generates an adaptive review plan based on detected gaps from an
  /// evaluation session.
  Future<AiResult> generateReviewPlan({
    required NoteContext context,
    required String gapSummary,
    String? responseLanguage,
  });
}
