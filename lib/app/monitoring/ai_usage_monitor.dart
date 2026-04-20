import 'package:flutter/foundation.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

class AiUsageMonitor {
  const AiUsageMonitor();

  void requestStarted(AiAction action) {
    if (!kDebugMode) return;
    debugPrint('[ai] ${action.cacheKey} started');
  }

  void requestCompleted({
    required AiAction action,
    required Duration duration,
    int? totalTokens,
    bool fromCache = false,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '[ai] ${action.cacheKey} completed in ${duration.inMilliseconds}ms'
      '${fromCache ? ' from_cache' : ''}'
      '${totalTokens == null ? '' : ' tokens=$totalTokens'}',
    );
  }

  void requestFailed({
    required AiAction action,
    required Duration duration,
    required Object error,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '[ai] ${action.cacheKey} failed in ${duration.inMilliseconds}ms: $error',
    );
  }

  void requestBlocked({
    required AiAction action,
    required AiFailure failure,
  }) {
    if (!kDebugMode) return;
    debugPrint('[ai] ${action.cacheKey} blocked: ${failure.message}');
  }
}
