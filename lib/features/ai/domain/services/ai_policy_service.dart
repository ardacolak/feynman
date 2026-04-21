import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/app/premium_access_policy.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_quota_decision.dart';
import 'package:ogrenme_ui_clone/features/subscription/application/subscription_service.dart';

typedef AiPremiumResolver = Future<bool> Function();

class AiPolicyService {
  AiPolicyService({
    AiQuotaLocalDatasource? quotaDatasource,
    AiPremiumResolver? premiumResolver,
    DateTime Function()? clock,
  })  : _quotaDatasource = quotaDatasource ?? AiQuotaLocalDatasource.instance,
        _premiumResolver = premiumResolver ?? _defaultPremiumResolver,
        _clock = clock ?? DateTime.now;

  final AiQuotaLocalDatasource _quotaDatasource;
  final AiPremiumResolver _premiumResolver;
  final DateTime Function() _clock;

  Future<AiQuotaDecision> evaluate({
    required AiAction action,
    required AiConfig config,
  }) async {
    if (!config.enabled || config.modelName.trim().isEmpty) {
      return AiQuotaDecision.blocked(
        failure: const AiDisabledFailure(
          'AI is disabled for this build.',
        ),
      );
    }
    if (!_featureEnabled(action, config)) {
      return AiQuotaDecision.blocked(
        failure: const AiDisabledFailure(
          'This AI feature is not enabled right now.',
        ),
      );
    }

    final quota = await _quotaDatasource.snapshot(action);
    final lastRequestAt = quota.lastRequestAt;
    if (lastRequestAt != null &&
        _clock().difference(lastRequestAt) < config.minRequestInterval) {
      return AiQuotaDecision.blocked(
        failure: const AiQuotaExceededFailure(
          'Please wait a moment before using AI again.',
        ),
      );
    }

    final premium = await _premiumResolver();
    if (!premium && _premiumRequired(action)) {
      return AiQuotaDecision.blocked(
        failure: const AiQuotaExceededFailure(
          'This AI action requires Premium.',
        ),
      );
    }

    if (!premium && quota.requestsToday >= config.dailyFreeLimit) {
      return AiQuotaDecision.blocked(
        failure: const AiQuotaExceededFailure(
          'You have used today\'s free AI actions.',
        ),
      );
    }

    final remaining = premium
        ? config.dailyFreeLimit
        : (config.dailyFreeLimit - quota.requestsToday)
            .clamp(0, 999999)
            .toInt();
    return AiQuotaDecision.allowed(
      remainingToday: remaining,
      shouldUseProtectedPath: _shouldUseProtectedPath(config),
    );
  }

  Future<void> recordAllowedRequest(AiAction action) {
    return _quotaDatasource.record(action);
  }

  bool _featureEnabled(AiAction action, AiConfig config) {
    switch (action) {
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
      case AiAction.generateNoteFromSource:
        return config.summarizeEnabled;
      case AiAction.generateQuiz:
      case AiAction.generateReviewPlan:
        return config.quizEnabled;
      case AiAction.generateFlashcards:
        return config.flashcardsEnabled;
      case AiAction.explainText:
      case AiAction.askAboutNote:
      case AiAction.generateFeynmanExplanation:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
        return config.noteChatEnabled;
    }
  }

  bool _premiumRequired(AiAction action) {
    if (PremiumAccessPolicy.unlocksAllFeatures) return false;
    switch (action) {
      case AiAction.summarizeText:
      case AiAction.simplifyText:
      case AiAction.suggestTitle:
      case AiAction.generateNoteFromSource:
        return false;
      case AiAction.explainText:
      case AiAction.generateQuiz:
      case AiAction.generateFlashcards:
      case AiAction.askAboutNote:
      case AiAction.generateFeynmanExplanation:
      case AiAction.evaluateExplanation:
      case AiAction.coachFollowUp:
      case AiAction.generateReviewPlan:
        return true;
    }
  }

  bool _shouldUseProtectedPath(AiConfig config) {
    final backend = config.backend.trim().toLowerCase();
    return backend == 'protected' ||
        backend == 'callable' ||
        backend == 'functions';
  }
}

Future<bool> _defaultPremiumResolver() async {
  if (PremiumAccessPolicy.unlocksAllFeatures) return true;
  await SubscriptionService.instance.ensureInitialized();
  return SubscriptionService.instance.snapshot.hasPremium;
}
