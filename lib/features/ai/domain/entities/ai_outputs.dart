class NoteOutput {
  const NoteOutput({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.noteBody,
  });

  final String title;
  final String summary;
  final List<String> keyPoints;
  final String noteBody;
}

class FlashcardSetOutput {
  const FlashcardSetOutput({
    required this.title,
    required this.cards,
  });

  final String title;
  final List<FlashcardOutput> cards;
}

class FlashcardOutput {
  const FlashcardOutput({
    required this.front,
    required this.back,
    this.hint,
    this.sourceSnippet,
  });

  final String front;
  final String back;
  final String? hint;
  final String? sourceSnippet;
}

class QuizOutput {
  const QuizOutput({
    required this.title,
    required this.questions,
  });

  final String title;
  final List<QuizQuestionOutput> questions;
}

class QuizQuestionOutput {
  const QuizQuestionOutput({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.sourceSnippet,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? sourceSnippet;
}

class FeynmanOutput {
  const FeynmanOutput({
    required this.simpleExplanation,
    required this.keyConcepts,
    required this.misunderstandings,
    required this.knowledgeGaps,
    required this.checkQuestions,
    required this.nextStep,
  });

  final String simpleExplanation;
  final List<String> keyConcepts;
  final List<String> misunderstandings;
  final List<String> knowledgeGaps;
  final List<String> checkQuestions;
  final String nextStep;
}
