import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class SummarizeTextUsecase {
  const SummarizeTextUsecase(this.repository);

  final AiRepository repository;

  Future<AiResult> call(String text) {
    return repository.summarizeText(text: text);
  }
}
