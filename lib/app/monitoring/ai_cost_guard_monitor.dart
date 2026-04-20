import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';

class AiCostGuardMonitor {
  const AiCostGuardMonitor();

  void plannedRequest({
    required AiAction action,
    required AiConfig config,
    required int inputChars,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '[ai-cost] ${action.cacheKey} input_chars=$inputChars '
      'max_output_tokens=${config.maxOutputTokens} model=${config.modelName}',
    );
  }
}
