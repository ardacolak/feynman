import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/app/config/ai/ai_defaults.dart';
import 'package:ogrenme_ui_clone/features/ai/data/datasources/ai_quota_local_datasource.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_action.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/entities/ai_failure.dart';
import 'package:ogrenme_ui_clone/features/ai/domain/services/ai_policy_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiPolicyService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('blocks when AI is globally disabled', () async {
      final service = AiPolicyService(
        premiumResolver: () async => false,
      );
      final decision = await service.evaluate(
        action: AiAction.summarizeText,
        config: AiDefaults.config().copyWith(enabled: false),
      );

      expect(decision.allowed, isFalse);
      expect(decision.failure, isA<AiDisabledFailure>());
    });

    test('blocks free users after the daily limit', () async {
      final quota = AiQuotaLocalDatasource();
      final service = AiPolicyService(
        quotaDatasource: quota,
        premiumResolver: () async => false,
      );
      final config = AiDefaults.config().copyWith(
        enabled: true,
        dailyFreeLimit: 1,
        minRequestIntervalMs: 0,
      );

      final first = await service.evaluate(
        action: AiAction.summarizeText,
        config: config,
      );
      expect(first.allowed, isTrue);
      await service.recordAllowedRequest(AiAction.summarizeText);

      final second = await service.evaluate(
        action: AiAction.summarizeText,
        config: config,
      );
      expect(second.allowed, isFalse);
      expect(second.failure, isA<AiQuotaExceededFailure>());
    });

    test('blocks feature-specific disabled flags', () async {
      final service = AiPolicyService(
        premiumResolver: () async => true,
      );
      final decision = await service.evaluate(
        action: AiAction.generateQuiz,
        config: AiDefaults.config().copyWith(
          enabled: true,
          quizEnabled: false,
        ),
      );

      expect(decision.allowed, isFalse);
      expect(decision.failure, isA<AiDisabledFailure>());
    });

    test('marks protected backend requests for future server path', () async {
      final service = AiPolicyService(
        premiumResolver: () async => true,
      );
      final decision = await service.evaluate(
        action: AiAction.generateFlashcards,
        config: AiDefaults.config().copyWith(
          enabled: true,
          backend: 'protected',
          minRequestIntervalMs: 0,
        ),
      );

      expect(decision.allowed, isTrue);
      expect(decision.shouldUseProtectedPath, isTrue);
    });
  });
}
