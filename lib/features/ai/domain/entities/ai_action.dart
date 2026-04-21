enum AiAction {
  // ── Free (capped by daily quota) ──
  summarizeText,
  simplifyText,
  suggestTitle,
  // ── Premium — note actions ──
  explainText,
  generateQuiz,
  generateFlashcards,
  askAboutNote,
  generateFeynmanExplanation,
  // ── Premium — Feynman coach (note-scoped) ──
  evaluateExplanation,
  coachFollowUp,
  generateReviewPlan,
  // ── Quota-limited — note creation ──
  generateNoteFromSource,
}

extension AiActionX on AiAction {
  String get cacheKey {
    switch (this) {
      case AiAction.summarizeText:
        return 'summarize_text';
      case AiAction.simplifyText:
        return 'simplify_text';
      case AiAction.suggestTitle:
        return 'suggest_title';
      case AiAction.explainText:
        return 'explain_text';
      case AiAction.generateQuiz:
        return 'generate_quiz';
      case AiAction.generateFlashcards:
        return 'generate_flashcards';
      case AiAction.askAboutNote:
        return 'ask_about_note';
      case AiAction.generateFeynmanExplanation:
        return 'generate_feynman_explanation';
      case AiAction.evaluateExplanation:
        return 'evaluate_explanation';
      case AiAction.coachFollowUp:
        return 'coach_follow_up';
      case AiAction.generateReviewPlan:
        return 'generate_review_plan';
      case AiAction.generateNoteFromSource:
        return 'generate_note_from_source';
    }
  }

  String get label {
    switch (this) {
      case AiAction.summarizeText:
        return 'Summarize';
      case AiAction.simplifyText:
        return 'Simplify';
      case AiAction.suggestTitle:
        return 'Suggest title';
      case AiAction.explainText:
        return 'Explain';
      case AiAction.generateQuiz:
        return 'Generate quiz';
      case AiAction.generateFlashcards:
        return 'Generate flashcards';
      case AiAction.askAboutNote:
        return 'Ask AI';
      case AiAction.generateFeynmanExplanation:
        return 'Explain with Feynman';
      case AiAction.evaluateExplanation:
        return 'Evaluate';
      case AiAction.coachFollowUp:
        return 'Coach';
      case AiAction.generateReviewPlan:
        return 'Review plan';
      case AiAction.generateNoteFromSource:
        return 'Generate note';
    }
  }
}
