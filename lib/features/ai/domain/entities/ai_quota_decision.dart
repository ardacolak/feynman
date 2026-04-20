import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';

class AiQuotaDecision {
  const AiQuotaDecision._({
    required this.allowed,
    required this.remainingToday,
    required this.shouldUseProtectedPath,
    this.failure,
  });

  final bool allowed;
  final int remainingToday;
  final bool shouldUseProtectedPath;
  final AiFailure? failure;

  factory AiQuotaDecision.allowed({
    required int remainingToday,
    bool shouldUseProtectedPath = false,
  }) {
    return AiQuotaDecision._(
      allowed: true,
      remainingToday: remainingToday,
      shouldUseProtectedPath: shouldUseProtectedPath,
    );
  }

  factory AiQuotaDecision.blocked({
    required AiFailure failure,
    int remainingToday = 0,
    bool shouldUseProtectedPath = false,
  }) {
    return AiQuotaDecision._(
      allowed: false,
      remainingToday: remainingToday,
      shouldUseProtectedPath: shouldUseProtectedPath,
      failure: failure,
    );
  }
}
