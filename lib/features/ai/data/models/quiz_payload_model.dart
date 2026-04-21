import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';

class QuizPayloadModel {
  const QuizPayloadModel({
    required this.title,
    required this.questions,
  });

  final String title;
  final List<AiQuizQuestion> questions;

  factory QuizPayloadModel.fromJson(Map<String, dynamic> json) {
    final raw = json['questions'];
    final questions = raw is List
        ? raw
            .whereType<Map>()
            .map((item) => _questionFromJson(item.cast<String, dynamic>()))
            .where((question) =>
                question.prompt.isNotEmpty &&
                question.options.length >= 2 &&
                question.correctIndex >= 0 &&
                question.correctIndex < question.options.length)
            .toList(growable: false)
        : const <AiQuizQuestion>[];
    return QuizPayloadModel(
      title: json['title']?.toString().trim() ?? '',
      questions: questions,
    );
  }

  static AiQuizQuestion _questionFromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .take(4)
            .toList(growable: false)
        : const <String>[];
    final rawIndex = json['correctIndex'];
    final correctIndex = rawIndex is int
        ? rawIndex
        : int.tryParse(rawIndex?.toString() ?? '') ?? 0;
    return AiQuizQuestion(
      type: json['type']?.toString().trim() ?? '',
      prompt: json['prompt']?.toString().trim() ?? '',
      options: options,
      correctIndex: correctIndex,
      explanation: json['explanation']?.toString().trim() ?? '',
      sourceSnippet: json['sourceSnippet']?.toString().trim() ?? '',
    );
  }
}
