import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class GenerateQuizUsecase {
  const GenerateQuizUsecase(this.repository);

  final AiRepository repository;

  Future<AiResult> call({
    required String text,
    String? title,
  }) {
    return repository.generateQuiz(text: text, title: title);
  }
}
