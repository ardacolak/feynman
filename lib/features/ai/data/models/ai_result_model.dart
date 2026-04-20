import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_result.dart';

class AiResultModel {
  const AiResultModel(this.result);

  final AiResult result;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'action': result.action.cacheKey,
      'text': result.text,
      'title': result.title,
      'summary': result.summary,
      'simplifiedText': result.simplifiedText,
      'promptTokenCount': result.promptTokenCount,
      'outputTokenCount': result.outputTokenCount,
      'totalTokenCount': result.totalTokenCount,
      'fromCache': result.fromCache,
    };
  }
}
