import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class ExplainTextUsecase {
  const ExplainTextUsecase(this.repository);

  final AiRepository repository;

  Future<AiResult> call({
    required String text,
    String? title,
  }) {
    return repository.explainText(text: text, title: title);
  }
}
