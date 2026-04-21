import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';

class FlashcardPayloadModel {
  const FlashcardPayloadModel({
    required this.title,
    required this.flashcards,
  });

  final String title;
  final List<AiFlashcard> flashcards;

  factory FlashcardPayloadModel.fromJson(Map<String, dynamic> json) {
    final raw = json['cards'] ?? json['flashcards'];
    final flashcards = raw is List
        ? raw
            .whereType<Map>()
            .map((item) => _flashcardFromJson(item.cast<String, dynamic>()))
            .where((card) => card.prompt.isNotEmpty && card.answer.isNotEmpty)
            .toList(growable: false)
        : const <AiFlashcard>[];
    return FlashcardPayloadModel(
      title: json['title']?.toString().trim() ?? '',
      flashcards: flashcards,
    );
  }

  static AiFlashcard _flashcardFromJson(Map<String, dynamic> json) {
    return AiFlashcard(
      prompt: (json['front'] ?? json['prompt'])?.toString().trim() ?? '',
      answer: (json['back'] ?? json['answer'])?.toString().trim() ?? '',
      hint: json['hint']?.toString().trim() ?? '',
      sourceSnippet: json['sourceSnippet']?.toString().trim() ?? '',
    );
  }
}
