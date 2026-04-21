import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_request.dart';

class AiRequestModel {
  const AiRequestModel(this.request);

  final AiRequest request;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'action': request.action.cacheKey,
      'input': request.input,
      'title': request.title,
      'question': request.question,
      'responseLanguage': request.responseLanguage,
      'history': request.history,
      'metadata': request.metadata,
    };
  }
}
