import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/repositories/ai_repository.dart';

class AskAboutNoteUsecase {
  const AskAboutNoteUsecase(this.repository);

  final AiRepository repository;

  Future<AiResult> call({
    required String note,
    required String question,
    List<String> history = const <String>[],
  }) {
    return repository.askAboutNote(
      note: note,
      question: question,
      history: history,
    );
  }
}
