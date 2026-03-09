import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenme_ui_clone/create/generation_models.dart';
import 'package:ogrenme_ui_clone/subscription/generation_access_service.dart';
import 'package:ogrenme_ui_clone/subscription/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GenerationAccessService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SubscriptionService.instance.resetForTesting();
      await GenerationAccessService.instance.resetForTesting();
    });

    test('free plan allows two text generations then blocks', () async {
      final service = GenerationAccessService.instance;

      await service.ensureInitialized();
      expect(service.snapshot.remainingFreeGenerations, 2);

      final first = await service.evaluateGeneration(GenerationInputType.text);
      expect(first.allowed, isTrue);

      await service.recordSuccessfulGeneration(GenerationInputType.text);
      expect(service.snapshot.remainingFreeGenerations, 1);

      await service.recordSuccessfulGeneration(
        GenerationInputType.capturedTextImage,
      );
      expect(service.snapshot.remainingFreeGenerations, 0);

      final blocked =
          await service.evaluateGeneration(GenerationInputType.text);
      expect(blocked.allowed, isFalse);
      expect(blocked.shouldShowPaywall, isTrue);
      expect(blocked.title, contains('Daily free limit'));
    });

    test('free plan blocks premium-only generation modes', () async {
      final decision = await GenerationAccessService.instance
          .evaluateGeneration(GenerationInputType.pdf);

      expect(decision.allowed, isFalse);
      expect(decision.shouldShowPaywall, isTrue);
      expect(decision.title, contains('Premium'));
    });

    test('premium plan unlocks advanced generation modes', () async {
      await SubscriptionService.instance.seedCurrentPlanForTesting(
        SubscriptionPlan.yearly,
      );

      final decision = await GenerationAccessService.instance
          .evaluateGeneration(GenerationInputType.youtube);

      expect(decision.allowed, isTrue);
      expect(GenerationAccessService.instance.snapshot.hasPremium, isTrue);
    });
  });
}
