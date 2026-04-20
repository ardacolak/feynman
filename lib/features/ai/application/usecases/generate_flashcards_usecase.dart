import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class GenerateFlashcardsUsecase {
  const GenerateFlashcardsUsecase(this.repository);

  final AiRepository repository;

  Future<AiResult> call({
    required String text,
    String? title,
  }) {
    return repository.generateFlashcards(text: text, title: title);
  }
}
